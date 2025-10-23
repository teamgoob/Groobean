//
//  GroobeanApp.swift
//  Groobean
//
//  Created by 최명수 on 7/22/25.
//

import SwiftUI
import FirebaseCore
import FirebaseMessaging
import UserNotifications

// MARK: - 파이어베이스 설정
//앱 델리게이트 등록
class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
        FirebaseApp.configure()

#if DISABLE_PUSH_NOTIFICATIONS
        print("🔕 푸시 알림 비활성화 (개발 모드)")
#else
        setupPushNotifications(application)
#endif

        return true
    }
    
    // MARK: - Push Notification Setup
    private func setupPushNotifications(_ application: UIApplication) {
        let center = UNUserNotificationCenter.current()
        center.delegate = RemoteNotificationHandler.shared
        RemoteNotificationHandler.shared.setupNotificationCategories()

        // APNs 등록 (실제 기기에서만 작동)
        application.registerForRemoteNotifications()
        print("📱 APNs 등록 요청 완료")
    }
    
    // MARK: - Push Notification Delegate Methods
    func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        print("✅ APNs 토큰 등록됨")
        
        // FCM에 APNs 토큰 설정
        Messaging.messaging().apnsToken = deviceToken
        
        // APNs 토큰 설정 후 FCM 토큰 요청
        Task { @MainActor in
            await PushNotificationService.shared.requestFCMToken()
        }
    }
    
    func application(_ application: UIApplication, didFailToRegisterForRemoteNotificationsWithError error: Error) {
        print("❌ APNs 토큰 등록 실패: \(error.localizedDescription)")
    }
    
    func application(_ application: UIApplication, didReceiveRemoteNotification userInfo: [AnyHashable : Any], fetchCompletionHandler completionHandler: @escaping (UIBackgroundFetchResult) -> Void) {
        // 백그라운드에서 알림 처리
        Task { @MainActor in
            RemoteNotificationHandler.shared.handleRemoteNotification(userInfo: userInfo)
            completionHandler(.newData)
        }
    }
}

@main
struct GroobeanApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate
    init() {
        // 전체 앱을 라이트 모드로 강제
        UIView.appearance().overrideUserInterfaceStyle = .light
    }
    
    
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
