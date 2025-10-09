//
//  ScheduleVotingViewModel.swift
//  Groobean
//
//  Created by kaeun on 9/5/25.
//

import SwiftUI

// MARK: - ViewModel
final class ScheduleVotingViewModel: ObservableObject {
    // 선택된 15분 단위 슬롯 집합
    @Published var selected: Set<TimeSlot> = []

    // Firestore 집계/내 투표 상태
    @Published var counts: SlotCountMap = [:]       // 슬롯별 인원 수
    @Published var mySelection: Set<TimeSlot> = []  // 내가 선택한 슬롯들

    // Firestore Repository 및 식별자
    private let repository = FirestoreScheduleVoteRepository.shared
    let scheduleId: String
    let groupId: String   // 그룹 식별자(선택된 그룹 기준)
    
    // 스케줄/그룹 식별자 주입용 초기화 메서드
    init(scheduleId: String, groupId: String) {
        self.scheduleId = scheduleId
        self.groupId = groupId
    }
    
    // 24시간, 1시간 = 2칸(30분) 기준
    let hours: [Int] = Array(0..<24)
    let quartersPerHour: Int = VoteSlotConfig.segmentsPerHour   // ← 전역 설정 사용
        
    
    // 시간 라벨 표시용 포맷 (오전/오후 h시)
    func labelForHour(_ hour: Int) -> String {
        // 오전/오후 표기 및 12시간제 변환
        let period = hour < 12 ? "오전" : "오후"
        let h12 = hour % 12 == 0 ? 12 : hour % 12
        return "\(period) \(h12)시"
    }
    
    // 셀 선택 토글
    func toggle(hour: Int, quarter: Int) {
        let slot = TimeSlot(hour: hour, quarter: quarter)
        if selected.contains(slot) {
            selected.remove(slot)
        } else {
            selected.insert(slot)
        }
    }
    
    // 선택 여부 조회
    func isSelected(hour: Int, quarter: Int) -> Bool {
        selected.contains(TimeSlot(hour: hour, quarter: quarter))
    }
    
    // 특정 슬롯의 선형 인덱스 변환
        func linearIndex(of slot: TimeSlot) -> Int {
            slot.hour * VoteSlotConfig.segmentsPerHour + slot.quarter
        }
    
    // 선형 인덱스에서 슬롯 복원
        func slot(fromLinear index: Int) -> TimeSlot {
            let h = index / VoteSlotConfig.segmentsPerHour
            let q = index % VoteSlotConfig.segmentsPerHour
            return TimeSlot(hour: h, quarter: q)
        }
    
    // 선택 상태 강제 지정 (드래그 페인팅에 활용)
    func set(_ slot: TimeSlot, isSelected: Bool) {
        if isSelected {
            selected.insert(slot)
        } else {
            selected.remove(slot)
        }
    }
    
    // 모든 선택 해제
    func clearAll() {
        selected.removeAll()
    }

    // MARK: - Firestore 연동
    /// 집계 로드: groups/{groupId}/schedules/{scheduleId}/voteAggregates/{dayKey} → [TimeSlot:Int]
    func loadAggregates(for date: Date) async {
        // 뷰에서 "n명" 배지를 표시하기 위해 집계 맵을 불러옴
        let map = await repository.fetchAggregatedCounts(groupId: groupId, scheduleId: scheduleId, date: date) // 그룹 경로 사용
        self.counts = map
    }

    /// 내 투표 로드: groups/{groupId}/schedules/{scheduleId}/votes/{dayKey}/members/{uid}
    func loadMyVotes(for date: Date) async {
        // 내 이전 선택을 복원하여 UI 하이라이트 등에 활용
        let set = await repository.fetchMyVotes(groupId: groupId, scheduleId: scheduleId, date: date) // 그룹 경로 사용
        self.mySelection = set
    }

    /// 내 투표 저장 → 저장 후 집계 재조회로 UI 갱신
    func saveMyVotes(for date: Date, slots: Set<TimeSlot>) async {
        // 같은 사람이 재투표해도 명 수가 늘어나지 않도록 Repository에서 덮어쓰기+델타 집계를 수행
        await repository.saveVotes(groupId: groupId, scheduleId: scheduleId, date: date, slots: slots) // 그룹 경로 사용
        // 저장 직후 집계 문서를 다시 읽어와 배지 숫자를 최신으로 만듦
        await loadAggregates(for: date)
    }
}
