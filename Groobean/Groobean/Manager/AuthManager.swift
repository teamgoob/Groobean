//
//  AuthManager.swift
//  Groobean
//
//  Created by 최명수 on 2025/7/29.
//

import SwiftUI
import FirebaseAuth

// MARK: - AuthManager 클래스
// 사용자 로그인 상태, 사용자 정보 등 관리
@Observable
final class AuthManager {
    // 싱글톤 구현
    static let shared = AuthManager()
    
    // 로그인 상태 저장 - nil: 확인 중 / true: 로그인 성공 / false: 로그인 실패
    var isLoggedIn: Bool?
    
    // 서버에 저장된 사용자 로그인 정보
    var currentUser: FirebaseAuth.User?
    // 사용자 ID를 통해 불러온 사용자 세부 정보
    var currentUserData: UserData?
    
    // 싱글톤 구현을 위한 private initializer
    private init() {
        checkLoginStatus()
    }
    
    // 앱 실행 시 로그인 상태 확인
    private func checkLoginStatus() {
        // 서버에 로그인 정보가 존재하는 경우, 사용자 정보 불러오기
        if let currentUser = Auth.auth().currentUser {
            self.currentUser = currentUser
            loadUserData()
            self.isLoggedIn = true
        } else {
            self.isLoggedIn = false
        }
    }
    
    // 사용자 로그인 정보를 이용하여 사용자 세부 정보 불러오기
    private func loadUserData() {
        print("사용자 정보 불러오기 실행")
    }
}
