//
//  PendingSchedule.swift
//  Groobean
//
//  Created by 김가은 on 8/8/25.
//

import SwiftUI

// 조율일정에 들어갈 데이터 구조
struct PendingSchedule: Identifiable, Codable {
    var id: UUID   // Firebase(Firestore) 문서 ID는 uuidString으로 저장/조회, 앱 내부는 UUID 유지
    var icon: String
    var title: String
    var subtitle: String? = nil
    var tab: ScheduleCategory
    var style: ScheduleStyle
    
    let expectedDates: [Date]
    let voteStartDate: Date
    let voteEndDate: Date  // ← 마감일자
    
    let description: String
}

// 조율일정의 투표 상태
enum ScheduleStyle: String, CaseIterable, Identifiable, Codable {
    case votePending    // 투표 안함
    case voted          // 투표함

    var id: Self { self }

    var title: String {
        switch self {
        case .votePending:
            return "투표 전"
        case .voted:
            return "투표 완료"
        }
    }
}

// --------------------------
// ViewModel: 리스트 관리용
// --------------------------

// 리스트 전체를 관리하며, 특정 일정의 투표 상태를 갱신하면 UI에 반영되도록 함
final class PendingScheduleViewModel: ObservableObject {
    @Published var schedules: [PendingSchedule] = []
    
    // 특정 일정의 투표 상태를 완료로 갱신 (UUID 버전)
    func markVoted(scheduleID: UUID) {
        // 한국어 주석: 모델의 id가 UUID이므로 UUID로 직접 비교합니다.
        if let index = schedules.firstIndex(where: { $0.id == scheduleID }) {
            schedules[index].style = .voted  // 투표 완료 상태로 변경
        }
    }

    // 편의 오버로드: String → UUID 변환 후 동일 로직 수행
    func markVoted(scheduleID: String) {
        // 한국어 주석: 외부에서 String으로 넘어올 수 있는 경우를 대비해 안전 변환
        guard let uuid = UUID(uuidString: scheduleID) else { return }
        markVoted(scheduleID: uuid)
    }
}
