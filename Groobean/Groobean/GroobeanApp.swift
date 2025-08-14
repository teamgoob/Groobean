//
//  GroobeanApp.swift
//  Groobean
//
//  Created by 최명수 on 7/22/25.
//

import SwiftUI
import FirebaseCore

// MARK: - 파이어베이스 설정
// 앱 델리게이트 등록
class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
        FirebaseApp.configure()
        return true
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
