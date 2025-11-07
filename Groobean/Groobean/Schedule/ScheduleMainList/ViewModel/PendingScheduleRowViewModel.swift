//
//  PendingScheduleRowViewModel.swift
//  Groobean
//
//  Created by kaeun on 9/26/25.
//


import SwiftUI


final class PendingScheduleRowViewModel: ObservableObject {
    // 뷰에서 표시할 원본 데이터
    let schedule: PendingScheduleModel
    private let repository: ScheduleVoteRepository
    @Published var didVote: Bool?
    
    init(schedule: PendingScheduleModel,
         didVote: Bool? = nil,
         repository: ScheduleVoteRepository) {
        self.schedule = schedule     // 선택된 일정 원본 보관
        self.didVote = didVote       // 초기 표시용(없으면 refreshDidVote로 갱신)
        self.repository = repository // 기본값: Firestore 구현체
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
    
    
    @MainActor
    func refreshDidVote() async {
        // 예정일자들 중 하나라도 내가 투표했다면 true
        var any = false
        for day in schedule.expectedDates {
            // 같은 날 비교를 안전하게 위해 자정 기준으로 정규화
            let key = Calendar.current.startOfDay(for: day)
            // 문서 ID는 비옵셔널이므로 옵셔널 바인딩이 불필요
            let idString = schedule.documentId ?? ""
            // 그룹 ID를 함께 전달해야 그룹별 투표 여부를 올바르게 조회할 수 있음
            let mine = await repository.fetchMyVotes(groupId: AuthManager.shared.currentUserData?.selectedGroupId ?? "", scheduleId: idString, date: key) // 그룹 경로 사용
            if mine.isEmpty == false { any = true; break }
        }
        self.didVote = any
    }
}
