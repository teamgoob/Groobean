//
//  DismissButtonModifier.swift
//  Groobean
//
//  Created by 최명수 on 2025/8/7.
//

import SwiftUI

// MARK: - 커스텀 뒤로 가기 버튼을 사용하기 위한 커스텀 뷰 모디파이어
struct DismissButtonModifier: ViewModifier {
    // 이전 화면으로 돌아가기 기능
    @Environment(\.dismiss) var dismiss
    // 플로팅 탭바 depth 관리
    @Environment(\.hideFloatingTabBarDepth) var depth
    @Environment(\.hideFloatingTabBar) var hideFloatingTabBar

    func body(content: Content) -> some View {
        content
            .navigationBarBackButtonHidden()
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        // 즉시 탭바 복원
                        depth.wrappedValue = max(0, depth.wrappedValue - 1)
                        if depth.wrappedValue == 0 {
                            hideFloatingTabBar.wrappedValue = false
                        }
                        dismiss()
                    } label: {
                        Image(systemName: "chevron.left")
                            .tint(Constants.Colors.tintColor)
                    }
                }
            }
    }
}

// 원하는 뷰에서 바로 사용 가능하도록 모디파이어로 정의
extension View {
    func customBackButton() -> some View {
        self.modifier(DismissButtonModifier())
    }
}

// MARK: - 변형 버전 (플로팅 탭 바 표시 여부 결정)
struct DismissWithSettingTabBarModifier: ViewModifier {
    // 플로팅 탭 바 숨기기 플래그
    @Environment(\.hideFloatingTabBar) var hideFloatingTabBar
    // 이전 화면으로 돌아가기 기능
    @Environment(\.dismiss) var dismiss
    // 플로팅 탭바 depth 관리
    @Environment(\.hideFloatingTabBarDepth) var depth
    // 입력한 값에 따라 플로팅 탭 바 표시
    let hideTabBar: Bool

    func body(content: Content) -> some View {
        content
            .navigationBarBackButtonHidden()
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        // 즉시 탭바 복원
                        depth.wrappedValue = max(0, depth.wrappedValue - 1)
                        if depth.wrappedValue == 0 {
                            hideFloatingTabBar.wrappedValue = hideTabBar
                        }
                        dismiss()
                    } label: {
                        Image(systemName: "chevron.left")
                            .tint(Constants.Colors.tintColor)
                    }
                }
            }
    }
}

// 원하는 뷰에서 바로 사용 가능하도록 모디파이어로 정의
extension View {
    func customBackButton(hideTabBar: Bool) -> some View {
        self.modifier(DismissWithSettingTabBarModifier(hideTabBar: hideTabBar))
    }
}

// MARK: - 변형 버전 (뒤로 갈 때 수행할 클로저 전달)
struct DismissWithCompletionHandlerModifier: ViewModifier {
    // 이전 화면으로 돌아가기 기능
    @Environment(\.dismiss) var dismiss
    // 플로팅 탭바 depth 관리
    @Environment(\.hideFloatingTabBarDepth) var depth
    @Environment(\.hideFloatingTabBar) var hideFloatingTabBar
    // 뒤로 갈 때 수행할 클로저 저장
    let completionHandler: () -> Void

    func body(content: Content) -> some View {
        content
            .navigationBarBackButtonHidden()
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        // 즉시 탭바 복원
                        depth.wrappedValue = max(0, depth.wrappedValue - 1)
                        if depth.wrappedValue == 0 {
                            hideFloatingTabBar.wrappedValue = false
                        }
                        completionHandler()
                        dismiss()
                    } label: {
                        Image(systemName: "chevron.left")
                            .tint(Constants.Colors.tintColor)
                    }
                }
            }
    }
}

// 원하는 뷰에서 바로 사용 가능하도록 모디파이어로 정의
extension View {
    func customBackButton(do completion: @escaping (() -> Void)) -> some View {
        self.modifier(DismissWithCompletionHandlerModifier(completionHandler: completion))
    }
}

// MARK: - 확장 버전 (색상/텍스트 지정 가능)
struct CustomBackButtonModifier: ViewModifier {
    @Environment(\.dismiss) var dismiss
    // 플로팅 탭바 depth 관리
    @Environment(\.hideFloatingTabBarDepth) var depth
    @Environment(\.hideFloatingTabBar) var hideFloatingTabBar

    let title: String?       // 버튼 옆에 표시할 텍스트
    let color: Color         // 아이콘/텍스트 색상

    func body(content: Content) -> some View {
        content
            .navigationBarBackButtonHidden()
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        // 즉시 탭바 복원
                        depth.wrappedValue = max(0, depth.wrappedValue - 1)
                        if depth.wrappedValue == 0 {
                            hideFloatingTabBar.wrappedValue = false
                        }
                        dismiss()
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "chevron.left")
                            if let title {
                                Text(title)
                                    .font(.body)
                            }
                        }
                        .foregroundColor(color)
                    }
                }
            }
    }
}

extension View {
    /// 확장 버전: 색상과 텍스트를 지정할 수 있는 커스텀 뒤로가기 버튼
    func customBackButton(title: String? = nil, color: Color = Constants.Colors.tintColor) -> some View {
        self.modifier(CustomBackButtonModifier(title: title, color: color))
    }
}
