//
//  File.swift
//  Groobean
//
//  Created by kaeun on 10/3/25.
//

import Foundation

// 조율일정의 투표 상태
enum ScheduleStyle: String, CaseIterable, Identifiable, Codable {
    case votePending    // 투표 안함
    case voted          // 투표함

    var id: Self { self }

    // UI 표기용 타이틀
    var title: String {
        switch self {
        case .votePending:
            return "투표 전"
        case .voted:
            return "투표 완료"
        }
    }
}
