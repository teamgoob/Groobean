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
                        /// 깊이/탭바 복원은 manageTabBarDepth()에서 onDisappear 시점에 일괄 처리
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
                        /// 깊이/탭바 복원은 manageTabBarDepth()에서 onDisappear 시점에 일괄 처리
                        /// hideTabBar 파라미터는 즉시 반영하지 않고 상위 수명주기 정책으로 처리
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
                        /// 깊이/탭바 복원은 manageTabBarDepth()에서 onDisappear 시점에 일괄 처리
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


// MARK: - 변형 버전 (플로팅 탭 바 표시 여부 + 타이틀 표시)
struct DismissWithTabBarModifier: ViewModifier {
    // 이전 화면으로 돌아가기 기능
    @Environment(\.dismiss) var dismiss
    // 플로팅 탭바 depth 관리
    @Environment(\.hideFloatingTabBarDepth) var depth
    @Environment(\.hideFloatingTabBar) var hideFloatingTabBar

    let hideTabBar: Bool          // 플로팅 탭바 표시 여부
    let title: String?            // 버튼 옆에 표시할 텍스트
    let color: Color              // 아이콘/텍스트 색상

    func body(content: Content) -> some View {
        content
            .navigationBarBackButtonHidden()
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        /// 깊이/탭바 복원은 manageTabBarDepth()에서 onDisappear 시점에 일괄 처리
                        /// 여러 단계(depth>1)에서 스와이프/버튼 뒤로가기가 섞일 때의 타이밍 문제를 방지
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
    /// 플로팅 탭바 표시 여부 + 텍스트 지정 가능
    func customBackButton(
        title: String? = nil,
        color: Color = Constants.Colors.tintColor,
        hideTabBar: Bool
    ) -> some View {
        self.modifier(
            DismissWithTabBarModifier(
                hideTabBar: hideTabBar,
                title: title,
                color: color
            )
        )
    }
}

// MARK: - 공통 모디파이어: 화면 진입/이탈 시 플로팅 탭바 depth 자동 관리
/// 왜: 각 화면에서 반복되는 onAppear/onDisappear 코드를 제거하고 재사용하기 위함
///     또한 원치 않는 화면에서 탭바가 복원되지 않도록 '복원 책임'을 뷰별로 제어
struct ManageFloatingTabBarDepthModifier: ViewModifier {
    @Environment(\.hideFloatingTabBarDepth) private var depth
    @Environment(\.hideFloatingTabBar) private var hideFloatingTabBar

    /// 화면 진입 시 탭바를 숨길지 여부 (기본값: true)
    let hideOnAppear: Bool
    /// 화면 이탈(pop) 시 루트에 도달하면 탭바를 복원할지 여부 (기본값: true)
    /// 특정 화면은 복원 책임에서 제외하여, 의도치 않은 화면에서 탭바가 올라오는 문제 방지
    let restoreOnDisappear: Bool

    func body(content: Content) -> some View {
        content
            .onAppear {
                // 화면 진입 → depth 증가 + 필요 시 탭바 숨김
                depth.wrappedValue += 1
                if hideOnAppear {
                    hideFloatingTabBar.wrappedValue = true
                }
            }
            .onDisappear {
                // 화면 이탈 → depth 감소
                depth.wrappedValue = max(0, depth.wrappedValue - 1)
                // 루트 도달 + 복원 책임이 있는 화면만 탭바 복원
                if depth.wrappedValue == 0, restoreOnDisappear {
                    hideFloatingTabBar.wrappedValue = false
                }
            }
    }
}

extension View {
    /// 공통 모디파이어 진입점
    /// - Parameters:
    ///   - hideOnAppear: 진입 시 탭바를 숨길지 여부(기본 true)
    ///   - restoreOnDisappear: 이 화면이 pop되어 루트가 되었을 때 탭바 복원을 수행할지 여부(기본 true)
    func manageTabBarDepth(hideOnAppear: Bool = true, restoreOnDisappear: Bool = true) -> some View {
        self.modifier(ManageFloatingTabBarDepthModifier(hideOnAppear: hideOnAppear, restoreOnDisappear: restoreOnDisappear))
    }
}
