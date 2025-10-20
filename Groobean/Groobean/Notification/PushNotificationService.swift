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
        #if !ENABLE_PUSH_NOTIFICATIONS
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

    /// FCM 토큰을 서버에 등록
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

        // 디바이스 고유 ID 생성 (같은 기기는 같은 ID 유지)
        let deviceId = UIDevice.current.identifierForVendor?.uuidString ?? UUID().uuidString

        let deviceData: [String: Any] = [
            "fcmToken": token,
            "platform": "ios",
            "deviceModel": UIDevice.current.model,
            "systemVersion": UIDevice.current.systemVersion,
            "lastUpdated": FieldValue.serverTimestamp(),
            "isActive": true
        ]

        do {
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

    /// 알림 설정을 서버에 동기화
    func syncNotificationSettings(_ settings: NotificationSettings) async {
        guard let userId = AuthManager.shared.currentUser?.uid else {
            return
        }

        // 디바이스 고유 ID 생성 (같은 기기는 같은 ID 유지)
        let deviceId = UIDevice.current.identifierForVendor?.uuidString ?? UUID().uuidString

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
        guard let token = self.fcmToken else {
            print("⚠️ 등록할 FCM 토큰 없음")
            return
        }

        print("🔄 FCM 토큰 재등록 시도")
        await registerTokenToServer(token)
    }

    /// 토큰 해제 (로그아웃 시 사용)
    func unregisterToken() async {
        guard let userId = AuthManager.shared.currentUser?.uid else { return }

        // 디바이스 고유 ID 가져오기
        let deviceId = UIDevice.current.identifierForVendor?.uuidString ?? UUID().uuidString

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
