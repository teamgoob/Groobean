//
//  LoginViewModel.swift
//  Groobean
//
//  Created by 최명수 on 2025/7/30.
//

import Foundation

// MARK: - 로그인 뷰 모델
// 로그인 정보 저장 및 로그인 기능 구현
@Observable
final class LoginViewModel {
    var email = ""
    var password = ""
    
    // MARK: - 로그인 기능
    // AuthManager의 signIn 메서드 호출
    // 메서드 호출 후, 입력된 로그인 정보 삭제
    func signIn() async {
        await AuthManager.shared.signIn(email: email, password: password)
        clearLoginInfo()
    }
    
    // 현재 LoginViewModel에 저장된 정보 삭제
    private func clearLoginInfo() {
        email = ""
        password = ""
    }
}
