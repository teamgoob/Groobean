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
        //style이 옵셔널이므로 기본값(.votePending)으로 보정 후 분기
        switch (schedule.style) {
        case .votePending:
            return "exclamationmark.circle.fill"
        default:
            // vote가 완료되었거나 다른 스타일(시간/날짜투표/단순 등)은 체크로 표기
            return "checkmark"
        }
    }
    
    // 아이콘 전경색
    var iconForeground: Color {
        if let didVote {
            return didVote ? Constants.Colors.primaryColor.opacity(0.5)
            : Constants.Colors.redColor.opacity(0.5)
        }
        switch (schedule.style) {
        case .votePending:
            return Color("#FF6666")
        default:
            return .white
        }
    }
    
    // 아이콘 배경색 (원한다면 사용)
    var iconBackground: Color {
        if let didVote {
            return didVote ? Constants.Colors.primaryColor.opacity(0.3)
            : Constants.Colors.redColor.opacity(0.3)
        }
        switch (schedule.style) {
        case .votePending:
            return .red.opacity(0.1)
        default:
            return .black
        }
    }
    
    // “오늘 마감” 표시 여부
    var isDueToday: Bool {
        // 한글 주석: style이 없으면 조율 상태로 간주
        (schedule.style) == .votePending
        && Calendar.current.isDateInToday(schedule.voteEndDate)
    }
    
    // 날짜 표시 텍스트
    var voteEndDateText: String {
        DateFormatter.scheduleVoteEnd.string(from: schedule.voteEndDate)
    }
    
    
    @MainActor
    func refreshDidVote() async {
        // 한글 주석: 그룹 ID 추출 (사용자 선택 그룹 우선 → GroupManager 보유값)
        let gid = (AuthManager.shared.currentUserData?.selectedGroupId
                   ?? GroupManager.shared.currentGroupData?.id
                   ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        guard !gid.isEmpty else {
            // 그룹 식별자가 없으면 조회 불가
            self.didVote = nil
            return
        }
        // 한글 주석: 문서 ID는 @DocumentID 옵셔널 → 비어 있으면 조회 생략
        guard let docId = schedule.documentId?.trimmingCharacters(in: .whitespacesAndNewlines),
              !docId.isEmpty else {
            self.didVote = nil
            return
        }
        // 한글 주석: 예정일이 비어 있으면 투표 기준 날짜가 없으므로 false
        guard !schedule.expectedDates.isEmpty else {
            self.didVote = false
            return
        }
        // 한글 주석: 예정일자들 중 하나라도 내가 투표했으면 true
        var any = false
        for day in schedule.expectedDates {
            let key = Calendar.current.startOfDay(for: day) // 날짜만 비교
            let mine = await repository.fetchMyVotes(groupId: gid, scheduleId: docId, date: key)
            if !mine.isEmpty { any = true; break }
        }
        self.didVote = any
    }
}
