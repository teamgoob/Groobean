////
////  NotificationManager.swift
////  Groobean
////
////  Created by 문주성 on 2025/9/19.
////
//
//import Foundation
//import UserNotifications
//import SwiftUI
//
//// MARK: - Simple Notification Types
//enum AppNotificationType: String, CaseIterable {
//    case groupInvite = "group_invite"
//    case comments = "comments"
//    case newPosts = "new_posts"
//    case scheduleCreation = "schedule_creation"
//    case scheduleConfirmation = "schedule_confirmation"
//
//    var displayName: String {
//        switch self {
//        case .groupInvite:
//            return "그룹 초대 알림"
//        case .comments:
//            return "댓글 알림"
//        case .newPosts:
//            return "새글 알림"
//        case .scheduleCreation:
//            return "조율일정 생성 알림"
//        case .scheduleConfirmation:
//            return "일정 확정 알림"
//        }
//    }
//}
//
//// MARK: - Settings Model
//struct NotificationSettings: Codable {
//    var isAllEnabled: Bool = false
//    var groupInvite: Bool = false
//    var comments: Bool = false
//    var newPosts: Bool = false
//    var scheduleCreation: Bool = false
//    var scheduleConfirmation: Bool = false
//}
//
//// MARK: - All-in-One Notification Manager
//@MainActor
//class NotificationManager: ObservableObject {
//
//    // MARK: - Published Properties
//    @Published var settings = NotificationSettings()
//    @Published var showPermissionAlert = false
//    @Published var permissionMessage = ""
//    @Published var isLoading = false
//
//    // MARK: - Private Properties
//    private let userDefaults = UserDefaults.standard
//    private let settingsKey = "groobean_notification_settings"
//    private let center = UNUserNotificationCenter.current()
//
//    // MARK: - Initialization
//    init() {
//        loadSettings()
//    }
//
//    // MARK: - Core Functions
//    func toggleAllNotifications() async {
//        isLoading = true
//        defer { isLoading = false }
//
//        if !settings.isAllEnabled {
//            // 알림을 켜려고 할 때 권한 확인 및 요청
//            let hasPermission = await requestPermissionIfNeeded()
//            if hasPermission {
//                settings.isAllEnabled = true
//                saveSettings()
//
//                // 서버에 설정 동기화 및 Push Notification 등록
//                await syncSettingsToServer()
//                await registerForPushNotifications()
//            } else {
//                settings.isAllEnabled = false
//                showPermissionDeniedAlert()
//            }
//        } else {
//            // 알림을 끄려고 할 때
//            settings.isAllEnabled = false
//            disableAllIndividualNotifications()
//            saveSettings()
//
//            // 서버에 설정 동기화
//            await syncSettingsToServer()
//        }
//    }
//
//    func toggleNotification(for type: AppNotificationType) {
//        guard settings.isAllEnabled else { return }
//
//        switch type {
//        case .groupInvite:
//            settings.groupInvite.toggle()
//        case .comments:
//            settings.comments.toggle()
//        case .newPosts:
//            settings.newPosts.toggle()
//        case .scheduleCreation:
//            settings.scheduleCreation.toggle()
//        case .scheduleConfirmation:
//            settings.scheduleConfirmation.toggle()
//        }
//
//        saveSettings()
//
//        // 서버에 설정 동기화
//        Task {
//            await syncSettingsToServer()
//        }
//    }
//
//    func isEnabled(for type: AppNotificationType) -> Bool {
//        guard settings.isAllEnabled else { return false }
//
//        switch type {
//        case .groupInvite:
//            return settings.groupInvite
//        case .comments:
//            return settings.comments
//        case .newPosts:
//            return settings.newPosts
//        case .scheduleCreation:
//            return settings.scheduleCreation
//        case .scheduleConfirmation:
//            return settings.scheduleConfirmation
//        }
//    }
//
//    func openSettings() {
//        guard let settingsUrl = URL(string: UIApplication.openSettingsURLString) else {
//            return
//        }
//        UIApplication.shared.open(settingsUrl)
//    }
//
//    // MARK: - Private Helper Methods
//    private func requestPermissionIfNeeded() async -> Bool {
//        let authorizationStatus = await checkAuthorizationStatus()
//
//        switch authorizationStatus {
//        case .notDetermined:
//            return await requestPermission()
//        case .denied:
//            return false
//        case .authorized, .provisional:
//            return true
//        @unknown default:
//            return false
//        }
//    }
//
//    private func checkAuthorizationStatus() async -> UNAuthorizationStatus {
//        let settings = await center.notificationSettings()
//        return settings.authorizationStatus
//    }
//
//    private func requestPermission() async -> Bool {
//        do {
//            let granted = try await center.requestAuthorization(options: [.alert, .sound, .badge])
//            return granted
//        } catch {
//            print("❌ 알림 권한 요청 실패: \(error)")
//            return false
//        }
//    }
//
//    private func disableAllIndividualNotifications() {
//        settings.groupInvite = false
//        settings.comments = false
//        settings.newPosts = false
//        settings.scheduleCreation = false
//        settings.scheduleConfirmation = false
//    }
//
//    private func showPermissionDeniedAlert() {
//        permissionMessage = "알림을 받으려면 설정에서 알림 권한을 허용해주세요."
//        showPermissionAlert = true
//    }
//
//    // MARK: - Settings Persistence
//    private func saveSettings() {
//        do {
//            let data = try JSONEncoder().encode(settings)
//            userDefaults.set(data, forKey: settingsKey)
//            print("✅ 알림 설정 저장 완료")
//        } catch {
//            print("❌ 알림 설정 저장 실패: \(error)")
//        }
//    }
//
//    private func loadSettings() {
//        guard let data = userDefaults.data(forKey: settingsKey),
//              let decodedSettings = try? JSONDecoder().decode(NotificationSettings.self, from: data) else {
//            print("📱 기본 알림 설정 사용")
//            return
//        }
//
//        settings = decodedSettings
//        print("✅ 알림 설정 로드 완료")
//    }
//
//    // MARK: - Server Sync Methods
//    private func syncSettingsToServer() async {
//        guard let userId = AuthManager.shared.currentUser?.uid else {
//            print("❌ 로그인되지 않아 설정 동기화 불가")
//            return
//        }
//
//        await PushNotificationService.shared.syncNotificationSettings(settings)
//    }
//
//    private func registerForPushNotifications() async {
//        await PushNotificationService.shared.registerForPushNotifications()
//    }
//
//    // MARK: - Utility Methods
//    func refreshPermissionStatus() async {
//        let status = await checkAuthorizationStatus()
//        if status == .denied && settings.isAllEnabled {
//            // 권한이 거부되었는데 설정이 켜져있으면 끄기
//            settings.isAllEnabled = false
//            disableAllIndividualNotifications()
//            saveSettings()
//            await syncSettingsToServer()
//        }
//    }
//
//    /// 서버에서 설정 로드 (로그인 시 호출)
//    func loadSettingsFromServer() async {
//        guard let userId = AuthManager.shared.currentUser?.uid else { return }
//
//        do {
//            let serverSettings = try await NotificationAPI.shared.fetchNotificationSettings(userId: userId)
//            settings = serverSettings
//            saveSettings()
//            print("✅ 서버에서 알림 설정 로드 완료")
//        } catch {
//            print("❌ 서버 설정 로드 실패: \(error)")
//        }
//    }
//
//    /// 로그아웃 시 푸시 토큰 해제
//    func handleLogout() async {
//        await PushNotificationService.shared.unregisterToken()
//
//        // 로컬 설정 초기화
//        settings = NotificationSettings()
//        saveSettings()
//    }
//}
