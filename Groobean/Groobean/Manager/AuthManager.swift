//
//  AuthManager.swift
//  Groobean
//
//  Created by 최명수 on 2025/7/29.
//

import SwiftUI
import FirebaseAuth
import FirebaseFirestore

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
    
    // MARK: - 앱 실행 시, 생성자 내 실행
    // 앱 실행 시 로그인 상태 확인
    private func checkLoginStatus() {
        // 서버에 로그인 정보가 존재하는 경우, 사용자 정보 불러오기
        if let currentUser = Auth.auth().currentUser {
            self.currentUser = currentUser
            loadCurrentUserData()
            self.isLoggedIn = true
        } else {
            self.isLoggedIn = false
        }
    }
    
    // 사용자 로그인 정보를 이용하여 현재 사용자 세부 정보 불러오기
    private func loadCurrentUserData() {
        print("사용자 정보 불러오기 실행")
    }
    
    // MARK: - 회원 가입 기능
    // 새로운 회원 정보 생성
    // Firebase Auth: 이메일 / 비밀번호 등록
    func createUser(email: String, password: String, name: String) async {
        do {
            // Firebase Auth에 유저 로그인 정보 등록
            self.currentUser = try await Auth.auth().createUser(withEmail: email, password: password).user
            // Firebase Firestore에 유저 세부 정보 저장
            guard let currentUserId = currentUser?.uid else { return }
            let userData = UserData(id: currentUserId, email: email, name: name)
            self.currentUserData = userData
            await uploadUserData(userData: userData)
        } catch {
            // Firebase Auth 로그인 정보 등록 실패 시
            print("DEBUG: Failed to create user account with error \(error.localizedDescription)")
        }
    }
    
    // 회원 세부 정보 업로드
    // Firebase Firestore: UserId를 키 값으로 하는 유저 세부 정보 저장
    private func uploadUserData(userData: UserData) async {
        do {
            // Firebase Firestore의 users 컬렉션에 UserId를 키 값으로 유저 세부 정보 저장
            let encodedUserData = try Firestore.Encoder().encode(userData)
            try await Firestore.firestore().collection("users").document(userData.id).setData(encodedUserData)
        } catch {
            // Firebase Firestore 유저 정보 업로드 실패 시
            print("DEBUG: Failed to upload user data with error \(error.localizedDescription)")
        }
    }
}
