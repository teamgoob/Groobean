//
//  ScheduleBackgroundColor.swift
//  Groobean
//
//  Created by kaeun on 10/17/25.
//

import Foundation
import SwiftUICore

// MARK: - 내부 뷰 조각 및 유틸
// 복잡한 body를 쪼개어 컴파일러 타입체킹 부담을 줄이기 위함
var backgroundGradient: LinearGradient {
    // 배경 그라데이션을 별도 프로퍼티로 분리
    LinearGradient(
        stops: [
            .init(color: .white, location: 0.0),
            .init(color: .white, location: 0.3),
            .init(color: Constants.Colors.primaryColor, location: 0.6),
            .init(color: Constants.Colors.primaryColor, location: 1.0)
        ],
        startPoint: .top,
        endPoint: .bottom
    )
}
