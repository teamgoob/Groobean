//
//  SignUpViewModel.swift
//  Groobean
//
//  Created by 최명수 on 2025/7/30.
//

import Foundation

// MARK: - 회원 가입 뷰 모델
// 회원 가입 정보 저장 및 회원 가입 기능 구현
@Observable
final class SignUpViewModel {
    var email = ""
    var password = ""
    var name = ""
    
    // MARK: - 회원 가입 기능
    // AuthManager의 createUser 메서드 호출
    // 메서드 호출 후, 입력된 회원 가입 정보 삭제
    func createUser() async {
        await AuthManager.shared.createUser(email: email, password: password, name: name)
        clearSignUpInfo( )
    }
    
    // 현재 SignUpViewModel에 저장된 정보 삭제
    private func clearSignUpInfo() {
        email = ""
        password = ""
        name = ""
    }
}
