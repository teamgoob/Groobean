//
//  PendingSchedule.swift
//  Groobean
//
//  Created by 김가은 on 8/8/25.
//

import SwiftUI

// 조율일정에 들어갈 데이터 구조
struct PendingSchedule: Identifiable {
    let id = UUID()
    let icon: String
    let title: String
    let subtitle: String? = nil
    let tab: ScheduleCategory
    let style: ScheduleStyle
    let voteEndDate: Date  // ← 마감일자
}

// 조율일정의 투표 상태
enum ScheduleStyle: String, CaseIterable, Identifiable {
    case votePending    // 투표 전
    case voted          // 투표 완료

    var id: Self { self }

    var icon: String {
        switch self {
        case .votePending: return "exclamationmark.circle.fill"
        case .voted: return "checkmark.square.fill"
        }
    }

    var iconColor: Color {
        switch self {
        case .votePending: return .red
        case .voted: return .black
        }
    }
}





