//
//  GroobeanApp.swift
//  Groobean
//
//  Created by 최명수 on 7/22/25.
//

import SwiftUI
import FirebaseCore
//import UserNotifications

// MARK: - 파이어베이스 설정
// 앱 델리게이트 등록
//class AppDelegate: NSObject, UIApplicationDelegate {
//    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
//        FirebaseApp.configure()
//
//        // Push Notification 설정
//        setupPushNotifications(application)
//
//        return true
//    }

//    // MARK: - Push Notification Setup
//    private func setupPushNotifications(_ application: UIApplication) {
//        let center = UNUserNotificationCenter.current()
//        center.delegate = RemoteNotificationHandler.shared
//
//        // 알림 카테고리 설정
//        RemoteNotificationHandler.shared.setupNotificationCategories()
//    }
//
//    // MARK: - Push Notification Delegate Methods
//    func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
//        print("✅ APNs 토큰 등록 성공")
//
//        // FCM에 APNs 토큰 설정
//        // Messaging.messaging().apnsToken = deviceToken
//
//        // PushNotificationService에 토큰 등록
//        Task {
//            await PushNotificationService.shared.registerForPushNotifications()
//        }
//    }
//
//    func application(_ application: UIApplication, didFailToRegisterForRemoteNotificationsWithError error: Error) {
//        print("❌ APNs 토큰 등록 실패: \(error)")
//    }
//
//    func application(_ application: UIApplication, didReceiveRemoteNotification userInfo: [AnyHashable : Any], fetchCompletionHandler completionHandler: @escaping (UIBackgroundFetchResult) -> Void) {
//        print("📱 백그라운드 원격 알림 수신")
//
//        // 백그라운드에서 알림 처리
//        Task { @MainActor in
//            RemoteNotificationHandler.shared.handleRemoteNotification(userInfo: userInfo)
//            completionHandler(.newData)
//        }
//    }
//}

@main
struct GroobeanApp: App {
//    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate
    init() {
            // 전체 앱을 라이트 모드로 강제
            UIView.appearance().overrideUserInterfaceStyle = .light

        
        // 임시코드(삭제하고 나머지 주석 풀것 @david)
            // Firebase 초기화
            FirebaseApp.configure()
        
        }
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
