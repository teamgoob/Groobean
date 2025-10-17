//
//  LoginViewModel.swift
//  Groobean
//
//  Created by 최명수 on 2025/7/30.
//

import SwiftUI

// MARK: - 로그인 뷰 모델
// 로그인 정보 저장 및 로그인 기능 구현
@Observable
final class LoginViewModel {
    var email = ""
    var password = ""
    // 비밀번호 표시 여부
    var isSecure = true
    // 토스트 메세지 표시 여부
    var showToast: Bool = false
    // 토스트 메세지 내용
    var toastMessageString: String = "."
    
    // MARK: - 로그인 기능
    // AuthManager의 signIn 메서드 호출
    // 메서드 호출 후, 입력된 로그인 정보 삭제
    func signIn() async {
        // 이메일 입력 여부 확인
        guard !email.isEmpty else {
            showToastMessage(message: "이메일을 입력해주세요.")
            return
        }
        // 비밀번호 입력 여부 확인
        guard !password.isEmpty else {
            showToastMessage(message: "비밀번호를 입력해주세요.")
            return
        }
        // 입력한 이메일, 비밀번호를 이용하여 로그인 시도
        let result = await AuthManager.shared.signIn(email: email, password: password)
        // 0: 로그인 성공, 1: 이메일 인증 필요, 2: 로그인 실패
        switch result {
        case 0:
            showToastMessage(message: "로그인 성공")
        case 1:
            showToastMessage(message: "전송된 메일을 확인하여 인증을 완료해주세요.")
        default:
            showToastMessage(message: "잘못된 이메일 혹은 비밀번호입니다.")
        }
        clearLoginInfo()
    }
    
    // 현재 LoginViewModel에 저장된 정보 삭제
    private func clearLoginInfo() {
        email = ""
        password = ""
    }
    
    // MARK: - 토스트 메세지 표시
    // 토스트 메세지 띄우기
    func showToastMessage(message: String) {
        self.toastMessageString = message
        withAnimation {
            showToast = false
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                self.showToast = true
            }
        }
    }
}
