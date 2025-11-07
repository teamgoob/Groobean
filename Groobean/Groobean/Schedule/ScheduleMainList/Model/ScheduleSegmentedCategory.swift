//
//  ScheduleSegmentedCategory.swift
//  Groobean
//
//  Created by 김가은 on 8/8/25.
//

import Foundation

enum ScheduleSegmentedCategory: String, CaseIterable, Identifiable, Codable {
    case pending
    case confirmed
    
    // SwiftUI ForEach에서 바로 사용 가능
    var id: Self { self }
    
    // 애니메이션/오프셋 계산용
    var index: Int {
        switch self {
        case .pending: return 0
        case .confirmed: return 1
        }
    }
    
    // UI 표시용 텍스트
    var title: String {
        switch self {
        case .pending: return "조율 중인 일정"
        case .confirmed: return "확정된 일정"
        }
    }
    
    // 내부적으로 식별값 필요하면 추가 (rawValue 대신)
    var rawValue: String {
        switch self {
        case .pending: return "조율 중인 일정"
        case .confirmed: return "확정된 일정"
        }
    }
}

// 한글 라벨/대문자도 허용
extension ScheduleSegmentedCategory{
    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        let raw = (try? container.decode(String.self))?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        switch raw {
        case "pending", "PENDING", "조율 중인 일정":
            self = .pending
        case "confirmed", "CONFIRMED", "확정 일정":
            self = .confirmed
        default:
            self = .pending
        }
    }
    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(self.rawValue) // 저장은 표준 rawValue 유지
    }
}
