//
//  PendingScheduleFormViewModel.swift
//  Groobean
//
//  Created by kaeun on 8/22/25.
//

// PendingScheduleFormViewModel.swift
import SwiftUI
import Combine

class PendingScheduleFormViewModel: ObservableObject {
    @Published var title: String = ""
    @Published var expectedDates: [Date] = []
    @Published var voteStartDate: Date = Date()
    @Published var voteEndDate: Date = Date()
    @Published var description: String = ""
    @Published var tab: ScheduleCategory = .pending
    @Published var style: ScheduleStyle = .votePending
    
    // 조율일정 리스트
    @Published var pendingSchedules: [PendingSchedule] = []
    
    // 조율일정 추가 메서드
    func addPendingSchedule() {
        let newSchedule = PendingSchedule(
            id: UUID(), // 모델이 UUID 기반 id를 요구하므로 신규 생성 시 UUID 할당
            icon: style == .votePending ? "exclamationmark.circle.fill" : "checkmark",
            title: title,
            tab: tab,
            style: style,
            
            expectedDates: expectedDates,
            voteStartDate: voteStartDate,
            voteEndDate: voteEndDate,
            
            description: description
        )
        pendingSchedules.append(newSchedule)
    }
    
    // MARK: - 예정일자 편의 메서드 (정렬/인덱스 보정 포함)
    /// 기존 인덱스 위치의 날짜를 변경하고, 정렬 후 새 인덱스를 반환합니다.
    @discardableResult
    func apply(date: Date, at index: Int) -> Int {
        guard expectedDates.indices.contains(index) else { return index }
        expectedDates[index] = date
        expectedDates.sort()
        return expectedDates.firstIndex(of: date) ?? index
    }

    /// 새 날짜를 추가하고, 정렬 후 해당 날짜의 인덱스를 반환합니다.
    @discardableResult
    func append(date: Date) -> Int {
        expectedDates.append(date)
        expectedDates.sort()
        return expectedDates.firstIndex(of: date) ?? max(0, expectedDates.count - 1)
    }
    
}
