//
//  SignUpViewModel.swift
//  Groobean
//
//  Created by 최명수 on 2025/7/30.
//

import SwiftUI

// MARK: - 회원 가입 뷰 모델
// 회원 가입 정보 저장 및 회원 가입 기능 구현
@Observable
final class SignUpViewModel {
    var email = ""
    var password = ""
    var name = ""
    // 비밀번호 표시 여부
    var isSecure = true
    // 이메일 글자 수 제한
    let emailLengthLimit = 30
    // 비밀번호 글자 수 제한
    let passwordLengthLimit = 20
    // 이름 글자 수 제한
    let nameLengthLimit = 10
    // 토스트 메세지 표시 여부
    var showToast: Bool = false
    // 토스트 메세지 내용
    var toastMessageString: String = "."
    // 이메일 중복 여부
    var emailAvailable: Bool = false
    // 인증 메일 전송 얼럿 창 표시 여부
    var showVerificationSendedAlert: Bool = false
    
    // 이메일 형식 유효 여부를 반환하는 계산 속성
    var isValidEmail: Bool {
        let emailRegex = #"^[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$"#
        return NSPredicate(format: "SELF MATCHES %@", emailRegex).evaluate(with: email)
    }
    
    // MARK: - 회원 가입 기능
    // AuthManager의 createUser 메서드 호출
    // 메서드 호출 후, 입력된 회원 가입 정보 삭제
    func createUser() async {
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
        // 이름 입력 여부 확인
        guard !name.isEmpty else {
            showToastMessage(message: "이름을 입력해주세요.")
            return
        }
        // 이메일 형식 확인
        guard isValidEmail else {
            showToastMessage(message: "올바르지 않은 형식의 이메일입니다.")
            return
        }
        // 비밀번호 최소 글자 수 충족 여부 확인
        guard password.count > 7 else {
            showToastMessage(message: "비밀번호는 최소 8자리를 입력해주세요.")
            return
        }
        // 이메일 중복 검사 결과 확인
        guard emailAvailable else {
            showToastMessage(message: "이메일 중복 검사를 해주세요.")
            return
        }
        // 새로운 사용자 정보 생성 및 업로드, 인증 메일 전송
        let result = await AuthManager.shared.createUser(email: email, password: password, name: name)
        // 0: 정상 동작, 1: 중복 이메일, 2: 회원 가입 오류
        switch result {
        case 0:
            await AuthManager.shared.signOut()
            showVerificationSendedAlert = true
        case 1:
            showToastMessage(message: "이미 사용중인 이메일입니다.")
        default:
            showToastMessage(message: "회원 가입에 실패했습니다. 다시 시도해주세요.")
        }
    }
    
    // 이메일 중복 검사
    func checkEmailAvailability() async {
        guard !email.isEmpty else {
            emailAvailable = false
            showToastMessage(message: "이메일을 입력해주세요.")
            return
        }
        guard isValidEmail else {
            emailAvailable = false
            showToastMessage(message: "유효하지 않은 이메일 형식입니다.")
            return
        }
        emailAvailable = await AuthManager.shared.checkEmailAvailability(email: email)
        if emailAvailable {
            showToastMessage(message: "사용 가능한 이메일입니다.")
        } else {
            showToastMessage(message: "이미 사용 중인 이메일입니다.")
        }
    }
    
    // 현재 SignUpViewModel에 저장된 정보 삭제
    func clearSignUpInfo() {
        email = ""
        password = ""
        name = ""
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
