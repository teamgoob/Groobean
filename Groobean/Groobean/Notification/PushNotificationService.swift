////
////  PushNotificationService.swift
////  Groobean
////
////  Created by 문주성 on 2025/9/19.
////
//
//import Foundation
//import UserNotifications
//import Firebase
//import FirebaseFirestore
//import FirebaseMessaging
//
//// MARK: - Push Notification Service
///**
// * APNs 토큰 관리 및 서버 등록을 담당하는 서비스
// *
// * 주요 기능:
// * - APNs 토큰 요청 및 관리
// * - Firebase Cloud Messaging 토큰 서버 등록
// * - 디바이스별 알림 설정 동기화
// * - 토큰 갱신 처리
// */
//@MainActor
//class PushNotificationService: NSObject, ObservableObject {
//
//    // MARK: - Singleton
//    static let shared = PushNotificationService()
//
//    // MARK: - Properties
//    @Published var isRegistered = false
//    @Published var currentToken: String?
//
//    private let db = Firestore.firestore()
//    private var fcmToken: String?
//
//    // MARK: - Initialization
//    override init() {
//        super.init()
//        setupMessaging()
//    }
//
//    // MARK: - Setup Methods
//
//    /// Firebase Cloud Messaging 초기 설정
//    private func setupMessaging() {
//        Messaging.messaging().delegate = self
//
//        // FCM 토큰 가져오기
//        Messaging.messaging().token { [weak self] token, error in
//            if let error = error {
//                print("❌ FCM 토큰 가져오기 실패: \(error)")
//            } else if let token = token {
//                Task { @MainActor in
//                    self?.fcmToken = token
//                    self?.currentToken = token
//                    print("✅ FCM 토큰 획득: \(token)")
//                }
//            }
//        }
//    }
//
//    // MARK: - Public Methods
//
//    /// APNs 등록 및 FCM 토큰 서버 저장
//    func registerForPushNotifications() async {
//        do {
//            // 1. 알림 권한 확인
//            let center = UNUserNotificationCenter.current()
//            let settings = await center.notificationSettings()
//
//            guard settings.authorizationStatus == .authorized else {
//                print("❌ 알림 권한이 없어 Push Notification 등록 불가")
//                return
//            }
//
//            // 2. APNs 등록
//            await MainActor.run {
//                UIApplication.shared.registerForRemoteNotifications()
//            }
//
//            // 3. FCM 토큰으로 서버 등록
//            if let token = fcmToken {
//                await registerTokenToServer(token)
//            }
//
//        } catch {
//            print("❌ Push Notification 등록 실패: \(error)")
//        }
//    }
//
//    /// FCM 토큰을 서버에 등록
//    private func registerTokenToServer(_ token: String) async {
//        guard let userId = AuthManager.shared.currentUser?.uid else {
//            print("❌ 로그인되지 않아 토큰 등록 불가")
//            return
//        }
//
//        let deviceData: [String: Any] = [
//            "fcmToken": token,
//            "userId": userId,
//            "platform": "ios",
//            "lastUpdated": FieldValue.serverTimestamp(),
//            "isActive": true
//        ]
//
//        do {
//            try await db.collection("deviceTokens").document(userId).setData(deviceData, merge: true)
//
//            await MainActor.run {
//                self.isRegistered = true
//                self.currentToken = token
//            }
//
//            print("✅ FCM 토큰 서버 등록 완료")
//        } catch {
//            print("❌ 토큰 서버 등록 실패: \(error)")
//        }
//    }
//
//    /// 알림 설정을 서버에 동기화
//    func syncNotificationSettings(_ settings: NotificationSettings) async {
//        guard let userId = AuthManager.shared.currentUser?.uid else {
//            print("❌ 로그인되지 않아 설정 동기화 불가")
//            return
//        }
//
//        let settingsData: [String: Any] = [
//            "isAllEnabled": settings.isAllEnabled,
//            "groupInvite": settings.groupInvite,
//            "comments": settings.comments,
//            "newPosts": settings.newPosts,
//            "scheduleCreation": settings.scheduleCreation,
//            "scheduleConfirmation": settings.scheduleConfirmation,
//            "lastUpdated": FieldValue.serverTimestamp()
//        ]
//
//        do {
//            try await db.collection("userNotificationSettings").document(userId).setData(settingsData, merge: true)
//            print("✅ 알림 설정 서버 동기화 완료")
//        } catch {
//            print("❌ 알림 설정 동기화 실패: \(error)")
//        }
//    }
//
//    /// 토큰 해제 (로그아웃 시 사용)
//    func unregisterToken() async {
//        guard let userId = AuthManager.shared.currentUser?.uid else { return }
//
//        do {
//            try await db.collection("deviceTokens").document(userId).updateData([
//                "isActive": false,
//                "lastUpdated": FieldValue.serverTimestamp()
//            ])
//
//            await MainActor.run {
//                self.isRegistered = false
//                self.currentToken = nil
//            }
//
//            print("✅ 토큰 해제 완료")
//        } catch {
//            print("❌ 토큰 해제 실패: \(error)")
//        }
//    }
//
//    /// 특정 토픽 구독 (그룹별 알림용)
//    func subscribeToTopic(_ topic: String) async {
//        await withCheckedContinuation { continuation in
//            Messaging.messaging().subscribe(toTopic: topic) { error in
//                if let error = error {
//                    print("❌ 토픽 구독 실패 \(topic): \(error)")
//                } else {
//                    print("✅ 토픽 구독 완료: \(topic)")
//                }
//                continuation.resume()
//            }
//        }
//    }
//
//    /// 토픽 구독 해제
//    func unsubscribeFromTopic(_ topic: String) async {
//        await withCheckedContinuation { continuation in
//            Messaging.messaging().unsubscribe(fromTopic: topic) { error in
//                if let error = error {
//                    print("❌ 토픽 구독 해제 실패 \(topic): \(error)")
//                } else {
//                    print("✅ 토픽 구독 해제 완료: \(topic)")
//                }
//                continuation.resume()
//            }
//        }
//    }
//}
//
//// MARK: - MessagingDelegate
//extension PushNotificationService: MessagingDelegate {
//
//    /// FCM 토큰 갱신 시 호출
//    nonisolated func messaging(_ messaging: Messaging, didReceiveRegistrationToken fcmToken: String?) {
//        guard let fcmToken = fcmToken else { return }
//
//        Task { @MainActor in
//            self.fcmToken = fcmToken
//            self.currentToken = fcmToken
//            print("🔄 FCM 토큰 갱신: \(fcmToken)")
//
//            // 토큰이 변경되면 서버에 다시 등록
//            await self.registerTokenToServer(fcmToken)
//        }
//    }
//}
//
//// MARK: - Utility Extensions
//extension PushNotificationService {
//
//    /// 그룹 토픽명 생성
//    static func groupTopic(for groupId: String) -> String {
//        return "group_\(groupId)"
//    }
//
//    /// 사용자별 토픽명 생성
//    static func userTopic(for userId: String) -> String {
//        return "user_\(userId)"
//    }
//}
