//
//  PendingScheduleRowViewModel.swift
//  Groobean
//
//  Created by kaeun on 9/26/25.
//

import SwiftUI

final class PendingScheduleRowViewModel: ObservableObject {
    // 뷰에서 표시할 원본 데이터
    let schedule: PendingSchedule
    let didVote: Bool?
    
    init(schedule: PendingSchedule, didVote: Bool? = nil) {
        self.schedule = schedule
        self.didVote = didVote
    }
    
    // didVote가 있으면 우선, 없으면 스타일 기반 아이콘 심볼
    var iconSymbol: String {
        if let didVote {
            return didVote ? "checkmark.circle.fill" : "exclamationmark.circle.fill"
        }
        switch schedule.style {
        case .votePending: return "exclamationmark.circle.fill"
        case .voted:       return "checkmark"
        }
    }
    
    // 아이콘 전경색
    var iconForeground: Color {
        if let didVote {
            return didVote ? Constants.Colors.primaryColor.opacity(0.5)
                           : Constants.Colors.redColor.opacity(0.5)
        }
        switch schedule.style {
        case .votePending: return Color("#FF6666")
        case .voted:       return .white
        }
    }
    
    // 아이콘 배경색 (원한다면 사용)
    var iconBackground: Color {
        if let didVote {
            return didVote ? Constants.Colors.primaryColor.opacity(0.3)
                           : Constants.Colors.redColor.opacity(0.3)
        }
        switch schedule.style {
        case .votePending: return .red.opacity(0.1)
        case .voted:       return .black
        }
    }
    
    // “오늘 마감” 표시 여부
    var isDueToday: Bool {
        schedule.style == .votePending && Calendar.current.isDateInToday(schedule.voteEndDate)
    }
    
    // 날짜 표시 텍스트
    var voteEndDateText: String {
        DateFormatter.scheduleVoteEnd.string(from: schedule.voteEndDate)
    }
}

