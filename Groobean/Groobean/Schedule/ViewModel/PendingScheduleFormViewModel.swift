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
    
}
