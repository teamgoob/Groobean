//
//  EnvironmentKeys.swift
//  Groobean
//
//  Created by 문주성 on 2025/9/19.
//

import SwiftUI

// MARK: - 플로팅 탭바 숨김 상태 관리를 위한 Environment Key
struct HideFloatingTabBarKey: EnvironmentKey {
    static let defaultValue: Binding<Bool> = .constant(false)
}

extension EnvironmentValues {
    var hideFloatingTabBar: Binding<Bool> {
        get { self[HideFloatingTabBarKey.self] }
        set { self[HideFloatingTabBarKey.self] = newValue }
    }
}
