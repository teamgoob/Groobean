//
//  FloatingTabBarHidingModifier.swift
//  Groobean
//
//  Created by 최명수 on 2025/9/22.
//

import SwiftUI

// MARK: - 플로팅 탭 바 표시 여부를 설정하기 위한 커스텀 뷰 모디파이어
struct FloatingTabBarHidingModifier: ViewModifier {
    // 플로팅 탭 바 숨기기 플래그
    @Environment(\.hideFloatingTabBar) var hideFloatingTabBar
    let oldValue: Bool
    let newValue: Bool
    
    func body(content: Content) -> some View {
        content
            // 새로운 뷰의 플로팅 탭 바 표시 여부 결정
            .onAppear {
                hideFloatingTabBar.wrappedValue = self.newValue
            }
            // 기존 뷰로 돌아올 때 설정한 표시 여부에 따라 다시 변경
            .onDisappear {
                hideFloatingTabBar.wrappedValue = self.oldValue
            }
    }
}

// 원하는 뷰에서 바로 사용 가능하도록 모디파이어로 정의
extension View {
    func hideFloatingTabBar(forNow oldValue: Bool, forNext newValue: Bool) -> some View {
        self.modifier(FloatingTabBarHidingModifier(oldValue: oldValue, newValue: newValue))
    }
}

// MARK: - 뎁스있는 플로팅 탭바 표시 여부 커스텀 모디파이어

// 숨김 상태 통합 저장소(루트에서 주입, MVVM에 맞춰 단일 소스 유지)
final class TabBarVisibilityStore: ObservableObject {
    // 중첩 깊이: 0이면 표시, 1 이상이면 숨김
    @Published var depth: Int = 0 {
        didSet {
            if depth < 0 { depth = 0 } // 음수 방어
            isHidden = depth > 0
        }
    }
    @Published var isHidden: Bool = false
}

// 새 방식: 뷰가 보이는 동안 깊이 +1, 사라질 때 -1
struct FloatingTabBarHiddenScope: ViewModifier {
    let hide: Bool

    @Environment(\.hideFloatingTabBar) private var hideFloatingTabBar
    @Environment(\.hideFloatingTabBarDepth) private var depth

    func body(content: Content) -> some View {
        content
            .onAppear {
                guard hide else { return }
                depth.wrappedValue += 1
                hideFloatingTabBar.wrappedValue = true
            }
            .onDisappear {
                guard hide else { return }
                depth.wrappedValue = max(0, depth.wrappedValue - 1)
                if depth.wrappedValue == 0 { hideFloatingTabBar.wrappedValue = false }
            }
    }
}

extension View {
    func hideFloatingTabBarStacked(_ hide: Bool = true) -> some View {
        modifier(FloatingTabBarHiddenScope(hide: hide))
    }
}

// MARK: - 루트 탭 뷰 모디파이어 (메인 탭의 5개 루트 화면용)
struct RootTabViewModifier: ViewModifier {
    @Environment(\.hideFloatingTabBarDepth) private var depth
    @Environment(\.hideFloatingTabBar) private var hideFloatingTabBar

    func body(content: Content) -> some View {
        content
            .onAppear {
                // 루트 뷰로 돌아올 때마다 depth 리셋 + 탭바 표시
                depth.wrappedValue = 0
                hideFloatingTabBar.wrappedValue = false
            }
    }
}

extension View {
    /// 메인 탭의 루트 뷰임을 표시하는 모디파이어
    /// 이 뷰로 돌아올 때마다 플로팅 탭바를 자동으로 표시합니다
    func rootTabView() -> some View {
        modifier(RootTabViewModifier())
    }
}

/*

 [사용법]

    : 탭바가 필요하지 않은 뷰에 붙이는 코드입니다.

 omeDetailRootView()
     .hideFloatingTabBarStacked()    // 뷰가 보이는 동안 숨김, 사라지면 자동 복원

 저는

 //탭바 숨김
 .hideFloatingTabBarStacked()


 이렇게 작업해놨습니다.

 */
