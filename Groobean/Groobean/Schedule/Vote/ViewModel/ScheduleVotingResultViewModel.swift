//
//  ScheduleResultViewModel.swift
//  Groobean
//
//  Created by kaeun on 9/26/25.
//

import SwiftUI
import FirebaseFirestore

// MARK: - ViewModel (MVVM)
final class ScheduleVotingResultViewModel: ObservableObject {
    // 표시할 날짜들 (하루 단위로 정규화 + 중복 제거 + 오름차순)
    @Published var dates: [Date] = []
    
    // 슬롯별 집계 타입 (날짜별로 슬롯→인원수)
    typealias SlotCountMap = [TimeSlot: Int]
    
    // VM 안에 집계 상태 추가
    @Published var voteCountsByDate: [Date: SlotCountMap] = [:]
    
    // Firestore 접근을 뷰모델에서 직접 하지 않고 저장소(Repository)로 위임
    private let repository: ScheduleVoteRepository
    private let scheduleId: String
    private let groupId: String
    
    
    init(schedule: PendingScheduleModel, groupId: String, repository: ScheduleVoteRepository = FirestoreScheduleVoteRepository.shared) {
        self.repository = repository
        self.scheduleId = schedule.documentId
        self.groupId = groupId
        // 시/분이 다른 동일 날짜가 여러 개 들어올 수 있어 '하루' 기준으로 통합
        let cal = Calendar.current
        let normalized = schedule.expectedDates.map { cal.startOfDay(for: $0) }
        let unique = Array(Set(normalized))
        self.dates = unique.sorted()
    }
    
    // 집계 로딩 메서드(Repository 제거, Firestore 직접 접근)
    // - votes 컬렉션 스키마 가정:
    //   { scheduleId: String, date: Date(자정 정규화), slots: [String] /* TimeSlot.rawValue */ }
    func loadAggregates(for schedule: PendingScheduleModel) async {
        // 왜 바꾸나: 실제 집계 스키마는 /schedules/{scheduleId}/voteAggregates/{dayKey} 이므로,
        // 기존의 top-level "/votes" 쿼리 방식은 0명으로 나옴.
        // 무엇이 달라지나: Repository의 fetchAggregatedCounts를 날짜별로 호출해 정확한 맵을 생성.
        var result: [Date: SlotCountMap] = [:]
        for day in dates { // dates는 이미 startOfDay로 정규화됨
            let map = await repository.fetchAggregatedCounts(groupId: groupId, scheduleId: scheduleId, date: day) // 그룹 경로 사용
            result[day] = map
        }

        // 안전하게 복사본 생성
        let safeResult = result
        
        // 메인 스레드에서 UI 상태 업데이트
        await MainActor.run {
            self.voteCountsByDate = safeResult
        }
    }
    
    
    // 날짜별 나의 선택 슬롯 (하이라이트용) – 뷰가 재생성돼도 유지됨
    @Published var mySelectionsByDate: [Date: Set<TimeSlot>] = [:]
    
    
    // 사용자의 투표 저장 + 로컬 상태 반영 (Firestore 직접 접근)
    func saveMyVotes(for schedule: PendingScheduleModel, date: Date, slots: Set<TimeSlot>) async {
        let dayKey = Calendar.current.startOfDay(for: date)
        
        
        // 저장 책임을 저장소로 위임하여 경로/포맷/UID 일관성 확보
        await repository.saveVotes(groupId: groupId, scheduleId: scheduleId, date: dayKey, slots: slots) // 그룹 경로 사용
        // 로컬 하이라이트 반영 + 방금 투표한 일정만 즉시 갱신하도록 알림 전송
        await MainActor.run {
            // 선택 상태를 즉시 반영
            self.mySelectionsByDate[dayKey] = slots
            // 리스트/행이 scheduleId로 필터링하여 자기 셀만 리프레시할 수 있도록 문서 ID 포함
            NotificationCenter.default.post(
                name: .didSubmitVotes,
                object: nil,
                userInfo: ["scheduleId": schedule.documentId, "groupId": groupId]
            )
        }
    }
    
}
