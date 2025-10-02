//
//  PendingScheduleDetailViewModel.swift
//  Groobean
//
//  Created by kaeun on 9/26/25.
//

import SwiftUI

// MARK: - ViewModel (읽기 전용)
// 이 화면은 "보기 전용"입니다. 외부에서 주입된 schedule을 화면 표시용 값으로만 가공
final class PendingScheduleDetailViewModel: ObservableObject {
    // 프로젝트 내 도메인 모델 (예: CoreData/Struct). 외부에서 주입
    let schedule: PendingScheduleModel
    
    init(schedule: PendingScheduleModel) {
        self.schedule = schedule
    }
    
    // MARK: - 읽기 전용 표시값들
    var titleText: String { schedule.title }
    
    // 예정일자들을 오름차순 정렬하여 문자열 배열로 변환
    var expectedDateStrings: [String] {
        schedule.expectedDates.sorted().map { DateFormatter.pendingSchedule.string(from: $0) }
    }
    // 투표 시작일 (모델이 Date 비옵셔널일 때 바로 포맷)
    var voteStartText: String {
        // 모델이 Optional이 아니라면 guard-let 사용 불가이므로 바로 포맷팅
        DateFormatter.pendingSchedule.string(from: schedule.voteStartDate)
    }
    // 투표 마감일 (모델이 Date 비옵셔널일 때 바로 포맷)
    var voteEndText: String {
        DateFormatter.pendingSchedule.string(from: schedule.voteEndDate)
    }
    
    var descriptionText: String { schedule.description }
}
