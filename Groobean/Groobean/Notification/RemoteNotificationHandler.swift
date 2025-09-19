////
////  RemoteNotificationHandler.swift
////  Groobean
////
////  Created by 문주성 on 2025/9/19.
////
//
//import Foundation
//import UserNotifications
//import SwiftUI
//
//// MARK: - Navigation Coordinator
///**
// * 알림 탭 시 앱 내 네비게이션을 처리하는 코디네이터
// */
//@MainActor
//class NotificationNavigationCoordinator: ObservableObject {
//    @Published var shouldNavigateToPost: String?
//    @Published var shouldNavigateToSchedule: String?
//    @Published var shouldNavigateToProfile: String?
//    @Published var shouldNavigateToGroupInvite: String?
//    @Published var shouldSwitchToTab: Int?
//
//    static let shared = NotificationNavigationCoordinator()
//
//    private init() {}
//
//    /// 알림 페이로드에 따른 네비게이션 처리
//    func handleNavigation(from payload: NotificationPayload) {
//        print("🧭 알림 네비게이션 처리: \(payload.type)")
//
//        switch payload.action {
//        case .openPost, .openComment:
//            if let postId = payload.navigationId {
//                shouldSwitchToTab = 1 // 게시판 탭
//                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
//                    self.shouldNavigateToPost = postId
//                }
//            }
//
//        case .openSchedule:
//            if let scheduleId = payload.navigationId {
//                shouldSwitchToTab = 3 // 일정 탭
//                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
//                    self.shouldNavigateToSchedule = scheduleId
//                }
//            }
//
//        case .openProfile:
//            if let userId = payload.data.userId {
//                shouldSwitchToTab = 4 // 프로필 탭
//                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
//                    self.shouldNavigateToProfile = userId
//                }
//            }
//
//        case .openGroupInvite:
//            if let inviteId = payload.navigationId {
//                shouldNavigateToGroupInvite = inviteId
//            }
//
//        case .openHome:
//            shouldSwitchToTab = 0 // 홈 탭
//        }
//    }
//
//    /// 네비게이션 상태 초기화
//    func resetNavigation() {
//        shouldNavigateToPost = nil
//        shouldNavigateToSchedule = nil
//        shouldNavigateToProfile = nil
//        shouldNavigateToGroupInvite = nil
//        shouldSwitchToTab = nil
//    }
//}
//
//// MARK: - Remote Notification Handler
///**
// * 원격 푸시 알림 수신 및 처리를 담당하는 핸들러
// *
// * 주요 기능:
// * - 포그라운드/백그라운드 알림 수신 처리
// * - 로컬 알림 표시
// * - 알림 탭 시 앱 내 네비게이션
// * - 알림 히스토리 관리
// */
//@MainActor
//class RemoteNotificationHandler: NSObject, ObservableObject {
//
//    // MARK: - Properties
//    static let shared = RemoteNotificationHandler()
//
//    @Published var receivedNotifications: [NotificationPayload] = []
//    @Published var unreadCount: Int = 0
//
//    private let userDefaults = UserDefaults.standard
//    private let notificationHistoryKey = "groobean_notification_history"
//    private let maxHistoryCount = 50
//
//    // MARK: - Initialization
//    override init() {
//        super.init()
//        loadNotificationHistory()
//    }
//
//    // MARK: - Public Methods
//
//    /// 원격 알림 데이터 처리 (앱이 실행 중일 때)
//    func handleRemoteNotification(userInfo: [AnyHashable: Any]) {
//        guard let payload = NotificationPayload.from(userInfo: userInfo) else {
//            print("❌ 알림 페이로드 파싱 실패")
//            return
//        }
//
//        print("📱 원격 알림 수신: \(payload.type)")
//
//        // 알림 히스토리에 추가
//        addToHistory(payload)
//
//        // 사용자 설정에 따라 로컬 알림 표시
//        if shouldShowLocalNotification(for: payload.type) {
//            showLocalNotification(payload)
//        }
//    }
//
//    /// 알림 탭 처리 (앱이 백그라운드에서 실행될 때)
//    func handleNotificationTap(userInfo: [AnyHashable: Any]) {
//        guard let payload = NotificationPayload.from(userInfo: userInfo) else {
//            print("❌ 알림 탭 페이로드 파싱 실패")
//            return
//        }
//
//        print("👆 알림 탭 처리: \(payload.type)")
//
//        // 읽음 처리
//        markAsRead(payload)
//
//        // 네비게이션 처리
//        NotificationNavigationCoordinator.shared.handleNavigation(from: payload)
//    }
//
//    /// 특정 타입의 미읽음 알림 개수
//    func unreadCount(for type: AppNotificationType) -> Int {
//        return receivedNotifications.filter { notification in
//            notification.type == type && !isRead(notification)
//        }.count
//    }
//
//    /// 모든 알림을 읽음 처리
//    func markAllAsRead() {
//        let readNotificationIds = receivedNotifications.map { $0.notificationId }
//        var readNotifications = userDefaults.array(forKey: "read_notifications") as? [String] ?? []
//        readNotifications.append(contentsOf: readNotificationIds)
//
//        userDefaults.set(Array(Set(readNotifications)), forKey: "read_notifications")
//        updateUnreadCount()
//    }
//
//    /// 알림 히스토리 삭제
//    func clearNotificationHistory() {
//        receivedNotifications.removeAll()
//        userDefaults.removeObject(forKey: notificationHistoryKey)
//        userDefaults.removeObject(forKey: "read_notifications")
//        unreadCount = 0
//    }
//
//    // MARK: - Private Methods
//
//    /// 로컬 알림 표시
//    private func showLocalNotification(_ payload: NotificationPayload) {
//        let content = UNMutableNotificationContent()
//        content.title = payload.title
//        content.body = payload.body
//        content.sound = .default
//        content.badge = NSNumber(value: unreadCount + 1)
//
//        // 페이로드 데이터를 userInfo에 포함
//        if let jsonString = payload.toJSONString() {
//            content.userInfo = ["notification_payload": jsonString]
//        }
//
//        // 알림 카테고리 설정 (액션 버튼용)
//        content.categoryIdentifier = payload.type.rawValue
//
//        let request = UNNotificationRequest(
//            identifier: payload.notificationId,
//            content: content,
//            trigger: nil // 즉시 표시
//        )
//
//        UNUserNotificationCenter.current().add(request) { error in
//            if let error = error {
//                print("❌ 로컬 알림 표시 실패: \(error)")
//            } else {
//                print("✅ 로컬 알림 표시 완료")
//            }
//        }
//    }
//
//    /// 사용자 설정에 따른 알림 표시 여부 확인
//    private func shouldShowLocalNotification(for type: AppNotificationType) -> Bool {
//        // 간단한 확인 로직으로 변경
//        return true // 실제로는 UserDefaults에서 설정을 직접 확인
//    }
//
//    /// 알림 히스토리에 추가
//    private func addToHistory(_ payload: NotificationPayload) {
//        receivedNotifications.insert(payload, at: 0)
//
//        // 최대 개수 제한
//        if receivedNotifications.count > maxHistoryCount {
//            receivedNotifications = Array(receivedNotifications.prefix(maxHistoryCount))
//        }
//
//        saveNotificationHistory()
//        updateUnreadCount()
//    }
//
//    /// 읽음 처리
//    private func markAsRead(_ payload: NotificationPayload) {
//        var readNotifications = userDefaults.array(forKey: "read_notifications") as? [String] ?? []
//        readNotifications.append(payload.notificationId)
//        userDefaults.set(readNotifications, forKey: "read_notifications")
//        updateUnreadCount()
//    }
//
//    /// 읽음 상태 확인
//    private func isRead(_ payload: NotificationPayload) -> Bool {
//        let readNotifications = userDefaults.array(forKey: "read_notifications") as? [String] ?? []
//        return readNotifications.contains(payload.notificationId)
//    }
//
//    /// 미읽음 개수 업데이트
//    private func updateUnreadCount() {
//        unreadCount = receivedNotifications.filter { !isRead($0) }.count
//
//        // 앱 배지 업데이트
//        DispatchQueue.main.async {
//            UIApplication.shared.applicationIconBadgeNumber = self.unreadCount
//        }
//    }
//
//    /// 알림 히스토리 저장
//    private func saveNotificationHistory() {
//        do {
//            let encoder = JSONEncoder()
//            encoder.dateEncodingStrategy = .iso8601
//            let data = try encoder.encode(receivedNotifications)
//            userDefaults.set(data, forKey: notificationHistoryKey)
//        } catch {
//            print("❌ 알림 히스토리 저장 실패: \(error)")
//        }
//    }
//
//    /// 알림 히스토리 로드
//    private func loadNotificationHistory() {
//        guard let data = userDefaults.data(forKey: notificationHistoryKey) else { return }
//
//        do {
//            let decoder = JSONDecoder()
//            decoder.dateDecodingStrategy = .iso8601
//            receivedNotifications = try decoder.decode([NotificationPayload].self, from: data)
//            updateUnreadCount()
//        } catch {
//            print("❌ 알림 히스토리 로드 실패: \(error)")
//        }
//    }
//}
//
//// MARK: - UNUserNotificationCenterDelegate
//extension RemoteNotificationHandler: UNUserNotificationCenterDelegate {
//
//    /// 앱이 포그라운드에 있을 때 알림 수신
//    nonisolated func userNotificationCenter(
//        _ center: UNUserNotificationCenter,
//        willPresent notification: UNNotification,
//        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
//    ) {
//        print("📱 포그라운드 알림 수신")
//
//        // 알림 데이터 처리
//        Task { @MainActor in
//            self.handleRemoteNotification(userInfo: notification.request.content.userInfo)
//        }
//
//        // 포그라운드에서도 알림 표시
//        completionHandler([.banner, .sound, .badge])
//    }
//
//    /// 사용자가 알림을 탭했을 때
//    nonisolated func userNotificationCenter(
//        _ center: UNUserNotificationCenter,
//        didReceive response: UNNotificationResponse,
//        withCompletionHandler completionHandler: @escaping () -> Void
//    ) {
//        print("👆 사용자가 알림을 탭함")
//
//        // 알림 탭 처리
//        Task { @MainActor in
//            self.handleNotificationTap(userInfo: response.notification.request.content.userInfo)
//        }
//
//        completionHandler()
//    }
//}
//
//// MARK: - Notification Categories Setup
//extension RemoteNotificationHandler {
//
//    /// 알림 카테고리 및 액션 설정
//    func setupNotificationCategories() {
//        let center = UNUserNotificationCenter.current()
//
//        // 댓글 알림 카테고리
//        let commentCategory = UNNotificationCategory(
//            identifier: AppNotificationType.comments.rawValue,
//            actions: [
//                UNNotificationAction(
//                    identifier: "reply_action",
//                    title: "답글",
//                    options: [.authenticationRequired, .foreground]
//                ),
//                UNNotificationAction(
//                    identifier: "view_action",
//                    title: "보기",
//                    options: [.foreground]
//                )
//            ],
//            intentIdentifiers: [],
//            options: []
//        )
//
//        // 게시글 알림 카테고리
//        let postCategory = UNNotificationCategory(
//            identifier: AppNotificationType.newPosts.rawValue,
//            actions: [
//                UNNotificationAction(
//                    identifier: "view_action",
//                    title: "보기",
//                    options: [.foreground]
//                )
//            ],
//            intentIdentifiers: [],
//            options: []
//        )
//
//        // 그룹 초대 알림 카테고리
//        let inviteCategory = UNNotificationCategory(
//            identifier: AppNotificationType.groupInvite.rawValue,
//            actions: [
//                UNNotificationAction(
//                    identifier: "accept_action",
//                    title: "수락",
//                    options: [.authenticationRequired]
//                ),
//                UNNotificationAction(
//                    identifier: "decline_action",
//                    title: "거절",
//                    options: []
//                )
//            ],
//            intentIdentifiers: [],
//            options: []
//        )
//
//        center.setNotificationCategories([commentCategory, postCategory, inviteCategory])
//    }
//}
