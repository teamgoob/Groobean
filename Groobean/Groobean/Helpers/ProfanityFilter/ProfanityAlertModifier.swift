//
//  ProfanityAlertModifier.swift
//  Groobean
//
//  비속어 검증 에러 표시를 위한 공통 Alert ViewModifier
//

import SwiftUI

/// 비속어 검증 에러를 표시하는 ViewModifier
struct ProfanityAlertModifier: ViewModifier {
    @Binding var isPresented: Bool
    let message: String?
    let title: String
    let buttonLabel: String
    let onDismiss: (() -> Void)?

    init(
        isPresented: Binding<Bool>,
        message: String?,
        title: String = "입력 오류",
        buttonLabel: String = "확인",
        onDismiss: (() -> Void)? = nil
    ) {
        self._isPresented = isPresented
        self.message = message
        self.title = title
        self.buttonLabel = buttonLabel
        self.onDismiss = onDismiss
    }

    func body(content: Content) -> some View {
        content
            .alert(title, isPresented: $isPresented) {
                Button(buttonLabel, role: .cancel) {
                    isPresented = false
                    onDismiss?()
                }
            } message: {
                Text(message ?? "알 수 없는 오류가 발생했습니다.")
            }
    }
}

extension View {
    /// 비속어 검증 에러 Alert 표시
    ///
    /// 사용 예시:
    /// ```swift
    /// .profanityAlert(
    ///     isPresented: $viewModel.showError,
    ///     message: viewModel.errorMessage
    /// )
    /// ```
    ///
    /// - Parameters:
    ///   - isPresented: Alert 표시 여부를 바인딩
    ///   - message: 표시할 에러 메시지 (nil이면 기본 메시지 표시)
    ///   - title: Alert 제목 (기본값: "입력 오류")
    ///   - buttonLabel: 버튼 레이블 (기본값: "확인")
    ///   - onDismiss: Alert가 닫힐 때 실행할 클로저 (선택사항)
    /// - Returns: Alert가 적용된 View
    func profanityAlert(
        isPresented: Binding<Bool>,
        message: String?,
        title: String = "입력 오류",
        buttonLabel: String = "확인",
        onDismiss: (() -> Void)? = nil
    ) -> some View {
        modifier(ProfanityAlertModifier(
            isPresented: isPresented,
            message: message,
            title: title,
            buttonLabel: buttonLabel,
            onDismiss: onDismiss
        ))
    }
}
