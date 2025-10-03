//
//  FloatingButtonStyle.swift
//  Groobean
//
//  Created by kaeun on 9/26/25.
//

import SwiftUI

struct FloatingCapsuleModifier: ViewModifier {
    let foreground: Color
    let background: Color
    let cornerRadius: CGFloat
    let configuration: ButtonStyle.Configuration?

    func body(content: Content) -> some View {
        content
            .foregroundColor(foreground)
            .padding(.vertical, 14)
            .padding(.horizontal, 24)
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(background)
            )
            .cornerRadius(cornerRadius)
            .shadow(color: .black.opacity(0.2), radius: 12, x: 0, y: 6)
            .shadow(color: .black.opacity(0.08), radius: 2, x: 0, y: 1)
            .scaleEffect(configuration?.isPressed == true ? 0.97 : 1.0)
            .animation(.easeOut(duration: 0.15), value: configuration?.isPressed == true)
    }
}

extension View {
    func floatingCapsuleStyle(
        foreground: Color = Constants.Colors.primaryColor,
        background: Color = Constants.Colors.tintColor,
        cornerRadius: CGFloat = 16
    ) -> some View {
        modifier(FloatingCapsuleModifier(foreground: foreground, background: background, cornerRadius: cornerRadius, configuration: nil))
    }
}


/// 버튼 전용 스타일: 버튼의 pressed 상태를 전달받아 동일한 캡슐 비주얼을 적용
struct FloatingCapsuleButtonStyle: ButtonStyle {
    let foreground: Color
    let background: Color
    let cornerRadius: CGFloat

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .modifier(
                FloatingCapsuleModifier(
                    foreground: foreground,
                    background: background,
                    cornerRadius: cornerRadius,
                    configuration: configuration // 눌림 상태를 모디파이어로 전달
                )
            )
    }
}

extension Button {
    func floatingCapsuleStyle(
        foreground: Color = Constants.Colors.primaryColor,
        background: Color = Constants.Colors.tintColor,
        cornerRadius: CGFloat = 16
    ) -> some View {
        self.buttonStyle(
            FloatingCapsuleButtonStyle(
                foreground: foreground,
                background: background,
                cornerRadius: cornerRadius
            )
        )
    }
}
