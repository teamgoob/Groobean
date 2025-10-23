//
//  PushNotificationService.swift
//  Groobean
//
//  Created by 문주성 on 2025/9/19.
//

import Foundation
import UserNotifications
import Firebase
import FirebaseFirestore
import FirebaseMessaging

// MARK: - Push Notification Service
/**
 * APNs 토큰 관리 및 서버 등록을 담당하는 서비스
 *
 * 주요 기능:
 * - APNs 토큰 요청 및 관리
 * - Firebase Cloud Messaging 토큰 서버 등록
 * - 디바이스별 알림 설정 동기화
 * - 토큰 갱신 처리
 */
@MainActor
class PushNotificationService: NSObject, ObservableObject {

    // MARK: - Singleton
    static let shared = PushNotificationService()

    // MARK: - Properties
    @Published var isRegistered = false
    @Published var currentToken: String?

    private let db = Firestore.firestore()
    private var fcmToken: String?

    // deviceId를 캐싱하여 앱 재실행 시에도 동일한 ID 사용
    private static let deviceIdKey = "groobean_device_id"

    /// 안정적인 디바이스 ID 가져오기 (UserDefaults에 캐싱)
    private var cachedDeviceId: String {
        // 먼저 UserDefaults에 저장된 ID 확인
        if let cached = UserDefaults.standard.string(forKey: Self.deviceIdKey) {
            return cached
        }

        // 없으면 새로 생성
        let newId = UIDevice.current.identifierForVendor?.uuidString ?? UUID().uuidString
        UserDefaults.standard.set(newId, forKey: Self.deviceIdKey)
        print("📱 새로운 디바이스 ID 생성 및 저장: \(newId)")
        return newId
    }

    // MARK: - Initialization
    override init() {
        super.init()
        setupMessaging()
    }

    // MARK: - Setup Methods

    /// Firebase Cloud Messaging 초기 설정
    private func setupMessaging() {
        Messaging.messaging().delegate = self

        // FCM 토큰은 APNs 토큰 등록 후 AppDelegate에서 요청
        // MessagingDelegate에서 토큰 갱신 시 자동으로 처리됨
    }

    // MARK: - Public Methods

    /// APNs 등록 (권한 확인 후 토큰 요청만 수행)
    func registerForPushNotifications() async {
        #if DISABLE_PUSH_NOTIFICATIONS
        print("🔕 개발 모드: 푸시 등록 건너뜀")
        return
        #endif

        // 알림 권한 확인
        let center = UNUserNotificationCenter.current()
        let settings = await center.notificationSettings()

        guard settings.authorizationStatus == .authorized else {
            return
        }

        // APNs 등록만 수행 (FCM 토큰은 MessagingDelegate에서 자동 처리)
        await MainActor.run {
            UIApplication.shared.registerForRemoteNotifications()
        }
    }

    /// FCM 토큰을 서버에 등록 (중복 토큰 자동 제거)
    private func registerTokenToServer(_ token: String) async {
        guard let userId = AuthManager.shared.currentUser?.uid else {
            print("⚠️ 사용자 로그인 전: FCM 토큰 등록 보류")
            // 토큰은 저장해두고, 로그인 완료 후 다시 시도
            await MainActor.run {
                self.fcmToken = token
                self.currentToken = token
            }
            return
        }

        // 디바이스 고유 ID 가져오기 (캐싱됨)
        let deviceId = cachedDeviceId

        do {
            // 🔥 중복 토큰 제거: 같은 fcmToken을 가진 다른 deviceId 문서를 비활성화
            await deactivateDuplicateTokens(userId: userId, currentDeviceId: deviceId, fcmToken: token)

            let deviceData: [String: Any] = [
                "fcmToken": token,
                "platform": "ios",
                "deviceModel": UIDevice.current.model,
                "systemVersion": UIDevice.current.systemVersion,
                "lastUpdated": FieldValue.serverTimestamp(),
                "isActive": true
            ]

            // 서브컬렉션에 저장: deviceTokens/{userId}/devices/{deviceId}
            try await db.collection("deviceTokens")
                .document(userId)
                .collection("devices")
                .document(deviceId)
                .setData(deviceData, merge: true)

            await MainActor.run {
                self.isRegistered = true
                self.currentToken = token
            }

            print("✅ FCM 토큰 등록 완료 - 사용자: \(userId), 기기: \(deviceId)")
        } catch {
            print("❌ 토큰 서버 등록 실패: \(error.localizedDescription)")
        }
    }

    /// 중복된 fcmToken을 가진 다른 디바이스 문서를 비활성화
    private func deactivateDuplicateTokens(userId: String, currentDeviceId: String, fcmToken: String) async {
        do {
            // 1. 현재 사용자의 모든 활성 디바이스 조회
            let devicesSnapshot = try await db.collection("deviceTokens")
                .document(userId)
                .collection("devices")
                .whereField("isActive", isEqualTo: true)
                .getDocuments()

            // 2. 같은 fcmToken을 가진 다른 deviceId 찾기
            let duplicates = devicesSnapshot.documents.filter { doc in
                let deviceData = doc.data()
                let storedToken = deviceData["fcmToken"] as? String
                return storedToken == fcmToken && doc.documentID != currentDeviceId
            }

            guard !duplicates.isEmpty else {
                print("✅ 중복 토큰 없음 - 정상 등록 진행")
                return
            }

            print("⚠️ 중복 토큰 발견: \(duplicates.count)개 - 비활성화 진행")

            // 3. 중복된 문서들을 비활성화
            for duplicate in duplicates {
                try await db.collection("deviceTokens")
                    .document(userId)
                    .collection("devices")
                    .document(duplicate.documentID)
                    .updateData([
                        "isActive": false,
                        "lastUpdated": FieldValue.serverTimestamp(),
                        "deactivatedReason": "중복 토큰 (새 디바이스: \(currentDeviceId))"
                    ])
                print("🗑️ 중복 토큰 비활성화: 기기 ID = \(duplicate.documentID)")
            }
        } catch {
            print("❌ 중복 토큰 제거 실패: \(error.localizedDescription)")
        }
    }

    /// 알림 설정을 서버에 동기화
    func syncNotificationSettings(_ settings: NotificationSettings) async {
        guard let userId = AuthManager.shared.currentUser?.uid else {
            return
        }

        // 디바이스 고유 ID 가져오기 (캐싱됨)
        let deviceId = cachedDeviceId

        let settingsData: [String: Any] = [
            "isAllEnabled": settings.isAllEnabled,
            "groupInvite": settings.groupInvite,
            "comments": settings.comments,
            "newPosts": settings.newPosts,
            "scheduleCreation": settings.scheduleCreation,
            "scheduleConfirmation": settings.scheduleConfirmation,
            "lastUpdated": FieldValue.serverTimestamp()
        ]

        do {
            // 서브컬렉션에 저장: userNotificationSettings/{userId}/devices/{deviceId}
            try await db.collection("userNotificationSettings")
                .document(userId)
                .collection("devices")
                .document(deviceId)
                .setData(settingsData, merge: true)

            print("✅ 알림 설정 동기화 완료 - 사용자: \(userId), 기기: \(deviceId)")
        } catch {
            print("❌ 알림 설정 동기화 실패: \(error.localizedDescription)")
        }
    }

    /// APNs 토큰 설정 후 FCM 토큰 요청
    func requestFCMToken() async {
        Messaging.messaging().token { [weak self] token, error in
            if let error = error {
                print("❌ FCM 토큰 가져오기 실패: \(error.localizedDescription)")
            } else if let token = token {
                Task { @MainActor in
                    self?.fcmToken = token
                    self?.currentToken = token
                    print("✅ FCM 토큰 수신: \(token.prefix(20))...")

                    // 서버에 등록 시도
                    await self?.registerTokenToServer(token)
                }
            }
        }
    }

    /// 로그인 완료 후 보류된 FCM 토큰 재등록 시도
    func retryTokenRegistration() async {
        // 1. FCM 토큰이 없으면 먼저 요청
        if self.fcmToken == nil {
            print("🔄 FCM 토큰이 없음 - 토큰 요청 시작")
            await requestFCMToken()

            // 2. 최대 5초 대기하며 토큰 확인
            for attempt in 0..<10 {
                if self.fcmToken != nil {
                    print("✅ FCM 토큰 수신 성공 (시도 \(attempt + 1)회)")
                    break
                }
                try? await Task.sleep(nanoseconds: 500_000_000) // 0.5초
            }
        }

        // 3. 토큰 등록
        guard let token = self.fcmToken else {
            print("⚠️ 등록할 FCM 토큰 없음 - 5초 대기 후에도 토큰 미발급")
            return
        }

        print("🔄 FCM 토큰 재등록 시도")
        await registerTokenToServer(token)
    }

    /// 토큰 해제 (로그아웃 시 사용)
    func unregisterToken() async {
        guard let userId = AuthManager.shared.currentUser?.uid else { return }

        // 디바이스 고유 ID 가져오기 (캐싱됨)
        let deviceId = cachedDeviceId

        do {
            // 서브컬렉션의 해당 기기만 비활성화
            try await db.collection("deviceTokens")
                .document(userId)
                .collection("devices")
                .document(deviceId)
                .updateData([
                    "isActive": false,
                    "lastUpdated": FieldValue.serverTimestamp()
                ])

            await MainActor.run {
                self.isRegistered = false
                self.currentToken = nil
            }

            print("✅ FCM 토큰 해제 완료 - 기기: \(deviceId)")
        } catch {
            print("❌ 토큰 해제 실패: \(error.localizedDescription)")
        }
    }

    /// 특정 토픽 구독 (그룹별 알림용)
    func subscribeToTopic(_ topic: String) async {
        await withCheckedContinuation { continuation in
            Messaging.messaging().subscribe(toTopic: topic) { error in
                if let error = error {
                    print("토픽 구독 실패 \(topic): \(error.localizedDescription)")
                }
                continuation.resume()
            }
        }
    }

    /// 토픽 구독 해제
    func unsubscribeFromTopic(_ topic: String) async {
        await withCheckedContinuation { continuation in
            Messaging.messaging().unsubscribe(fromTopic: topic) { error in
                if let error = error {
                    print("토픽 구독 해제 실패 \(topic): \(error.localizedDescription)")
                }
                continuation.resume()
            }
        }
    }
}

// MARK: - MessagingDelegate
extension PushNotificationService: MessagingDelegate {

    /// FCM 토큰 갱신 시 호출
    nonisolated func messaging(_ messaging: Messaging, didReceiveRegistrationToken fcmToken: String?) {
        guard let fcmToken = fcmToken else { return }

        Task { @MainActor in
            self.fcmToken = fcmToken
            self.currentToken = fcmToken

            // 토큰이 변경되면 서버에 다시 등록
            await self.registerTokenToServer(fcmToken)
        }
    }
}

// MARK: - Utility Extensions
extension PushNotificationService {

    /// 그룹 토픽명 생성
    static func groupTopic(for groupId: String) -> String {
        return "group_\(groupId)"
    }

    /// 사용자별 토픽명 생성
    static func userTopic(for userId: String) -> String {
        return "user_\(userId)"
    }
}
