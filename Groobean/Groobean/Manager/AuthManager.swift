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
    static let testerAccounts: [(email: String, password: String)] = [
        ("email_hidden_1", "pw_hidden_1"),
        ("email_hidden_2", "pw_hidden_2"),
        ("email_hidden_3", "pw_hidden_3"),
    ]
    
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
            Task {
                await loadCurrentUserData()
                // 보류된 FCM 토큰이 있다면 재등록 시도 (앱 시작 시)
                await PushNotificationService.shared.retryTokenRegistration()
                // 앱의 로그인 상태 변경
                await setLoginStatus(to: true)
            }
        } else {
            Task {
                // 앱의 로그인 상태 변경
                await setLoginStatus(to: false)
            }
        }
    }
    
    // 사용자 로그인 정보를 이용하여 현재 사용자 세부 정보 불러오기
    func loadCurrentUserData() async {
        // 현재 로그인된 사용자의 id 획득
        guard let userId = self.currentUser?.uid else { return }
        do {
            // 유저 id를 이용하여 사용자 세부 정보 불러오기
            self.currentUserData = try await Firestore.firestore().collection("users").document(userId).getDocument(as: UserData.self)
            
            // MARK: [Note] - 테스트 코드입니다(쓰로)
//            self.currentUserData?.selectedGroupId = "TeamGroobean"
        } catch {
            print("DEBUG: Failed to load user data with error \(error.localizedDescription)")
        }
    }
    
    // isLoggedIn 값을 변경하는 메서드
    // isLoggedIn 값의 변경을 MainActor에서 수행하도록 하기 위해 메서드 정의
    @MainActor
    private func setLoginStatus(to status: Bool) {
        self.isLoggedIn = status
    }
    
    // MARK: - 회원 가입 기능
    // 새로운 회원 정보 생성
    // Firebase Auth: 이메일 / 비밀번호 등록
    func createUser(email: String, password: String, name: String) async -> Int {
        do {
//            // Firebase Auth에 사용자 로그인 정보 등록
//            self.currentUser = try await Auth.auth().createUser(withEmail: email, password: password).user
//            // Firebase Firestore에 사용자 세부 정보 저장
//            guard let currentUserId = currentUser?.uid else { return }
//            let userData = UserData(id: currentUserId, email: email, name: name)
//            self.currentUserData = userData
//            await uploadUserData(userData: userData)
//            // 앱의 로그인 상태 변경
//            await setLoginStatus(to: true)
            
            // 이메일과 비밀번호를 이용하여 새로운 사용자를 생성
            let user = try await Auth.auth().createUser(withEmail: email, password: password).user
            // 인증 메일 전송
            try await user.sendEmailVerification()
            // 사용자 정보를 생성하여 업로드
            let userData = UserData(id: user.uid, email: email, name: name)
            await uploadUserData(userData: userData)
            return 0
        } catch {
            if let error = error as NSError? {
                if let errorCode = AuthErrorCode(rawValue: error.code) {
                    switch errorCode {
                    case .emailAlreadyInUse:
                        return 1
                    default:
                        print("DEBUG: Failed to create user account with error \(error.localizedDescription)")
                        return 2
                    }
                }
            }
            // Firebase Auth 로그인 정보 등록 실패 시
            print("DEBUG: Failed to create user account with error \(error.localizedDescription)")
            return 2
        }
    }
    
    // 이메일 중복 검사
    func checkEmailAvailability(email: String) async -> Bool {
        let db = Firestore.firestore()
        do {
            let snapshot = try await db.collection("users").whereField("email", isEqualTo: email).getDocuments()
            return snapshot.isEmpty
        } catch {
            return false
        }
    }
    
    // 회원 세부 정보 업로드
    // Firebase Firestore: UserId를 키 값으로 하는 사용자 세부 정보 저장
    private func uploadUserData(userData: UserData) async {
        do {
            // Firebase Firestore의 users 컬렉션에 UserId를 키 값으로 사용자 세부 정보 저장
            let encodedUserData = try Firestore.Encoder().encode(userData)
            try await Firestore.firestore().collection("users").document(userData.id).setData(encodedUserData)
        } catch {
            // Firebase Firestore 사용자 정보 업로드 실패 시
            print("DEBUG: Failed to upload user data with error \(error.localizedDescription)")
        }
    }
    
    // MARK: - 로그인 기능
    // 사용자가 입력한 이메일 / 비밀번호를 이용하여 로그인
    // 로그인 성공 시, Firebase Firestore에 저장된 사용자 세부 정보 불러오기
    func signIn(email: String, password: String) async -> Int {
        do {
            let user = try await Auth.auth().signIn(withEmail: email, password: password).user
            // 이메일 인증이 완료되지 않은 경우, 테스트 계정이 아니라면 로그아웃 및 반환
            guard user.isEmailVerified || AuthManager.testerAccounts.contains(where: { $0.email == email }) else {
                try Auth.auth().signOut()
                return 1
            }
            
            // 이메일 / 비밀번호를 이용하여 로그인 시도
            currentUser = user
            // 사용자 세부 정보 불러오기
            await loadCurrentUserData()

            // 푸시 알림 재등록 (재로그인 시 FCM 토큰 활성화)
            await PushNotificationService.shared.registerForPushNotifications()
            // 보류된 FCM 토큰이 있다면 재등록 시도
            await PushNotificationService.shared.retryTokenRegistration()

            // 앱의 로그인 상태 변경
            await setLoginStatus(to: true)
            return 0
        } catch {
            // 입력한 이메일 / 비밀번호를 이용한 로그인 시도 실패 시
            print("DEBUG: Failed to login with error \(error.localizedDescription)")
            return 2
        }
    }
    
    // MARK: - 로그아웃 기능
    // 로그아웃 시 Firebase Auth에서 토큰 해제, 로컬에 저장된 사용자 정보도 삭제
    func signOut() async {
        do {
            try Auth.auth().signOut()
            clearUserData()
            // 앱의 로그인 상태 변경
            await setLoginStatus(to: false)
        } catch {
            print("DEBUG: Failed to sign out with error \(error.localizedDescription)")
        }
    }
    
    // 로컬에 저장된 사용자 정보 삭제
    private func clearUserData() {
        self.currentUser = nil
        self.currentUserData = nil
        GroupManager.shared.currentGroupData = nil
    }
    
    // MARK: - 특정 사용자 데이터 불러오기
    func loadUserData(userId: String) async -> UserData?{
        do {
            // userId를 이용하여 사용자 세부 정보 불러오기
            let userData = try await Firestore.firestore().collection("users").document(userId).getDocument(as: UserData.self)
            return userData
        } catch {
            print("DEBUG: Failed to load user data with error \(error.localizedDescription)")
            return nil
        }
    }
}
