//
//  ScheduleVotingViewModel.swift
//  Groobean
//
//  Created by kaeun on 9/5/25.
//

import SwiftUI

// MARK: - ViewModel
@MainActor
final class ScheduleVotingViewModel: ObservableObject {
    // 선택된 15분 단위 슬롯 집합
    @Published var selected: Set<TimeSlot> = []

    // Firestore 집계/내 투표 상태
    @Published var counts: SlotCountMap = [:]       // 슬롯별 인원 수
    @Published var mySelection: Set<TimeSlot> = []  // 내가 선택한 슬롯들

    // Firestore Repository 및 식별자
    private let repository = FirestoreScheduleVoteRepository.shared
    // 한글 주석: 투표 시트가 늦게 문서 ID를 받는 상황을 대비해 변경 가능하도록 선언
    @Published var scheduleId: String
    @Published var groupId: String   // 그룹 식별자(선택된 그룹 기준)
    
    // 스케줄/그룹 식별자 주입용 초기화 메서드
    init(scheduleId: String, groupId: String) {
        self.scheduleId = scheduleId
        self.groupId = groupId
    }

    // 한글 주석: 외부에서 문서 ID/그룹 ID를 안전하게 주입 (빈 값은 무시)
    func setScheduleIdIfNeeded(_ newId: String?) {
        let sid = newId?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard !sid.isEmpty else { return }
        // 기존 값이 비어 있거나 다른 값이면 갱신
        if self.scheduleId.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || self.scheduleId != sid {
            self.scheduleId = sid
            #if DEBUG
            print("🟢 [VoteVM] scheduleId 갱신: \(sid)")
            #endif
        }
    }

    func setGroupIdIfNeeded(_ newId: String?) {
        let gid = newId?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard !gid.isEmpty else { return }
        if self.groupId.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || self.groupId != gid {
            self.groupId = gid
            #if DEBUG
            print("🟢 [VoteVM] groupId 갱신: \(gid)")
            #endif
        }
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
    func loadAggregates(for date: Date) async {
        // 한글 주석: 필요 시 뷰에서 최신 식별자를 먼저 주입하세요 (예시)
        // self.setScheduleIdIfNeeded(externalScheduleId)
        // self.setGroupIdIfNeeded(externalGroupId)
        // 그룹/스케줄 식별자 공백 제거 후 검증
        let gid = groupId.trimmingCharacters(in: .whitespacesAndNewlines)
        let sid = scheduleId.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !gid.isEmpty, !sid.isEmpty else {
            print("⚠️ [VoteVM] loadAggregates: 빈 ID(gid:'\(gid)' sid:'\(sid)') → 조회 생략")
            return
        }
        // 집계 맵 로드
        let map = await repository.fetchAggregatedCounts(groupId: gid, scheduleId: sid, date: date)
        self.counts = map
    }

    /// 내 투표 로드: groups/{groupId}/schedules/{scheduleId}/votes/{dayKey}/members/{uid}
    func loadMyVotes(for date: Date) async {
        // 한글 주석: 필요 시 뷰에서 최신 식별자를 먼저 주입하세요 (예시)
        // self.setScheduleIdIfNeeded(externalScheduleId)
        // self.setGroupIdIfNeeded(externalGroupId)
        // 그룹/스케줄 식별자 공백 제거 후 검증
        let gid = groupId.trimmingCharacters(in: .whitespacesAndNewlines)
        let sid = scheduleId.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !gid.isEmpty, !sid.isEmpty else {
            print("⚠️ [VoteVM] loadMyVotes: 빈 ID(gid:'\(gid)' sid:'\(sid)') → 조회 생략")
            self.mySelection = []
            return
        }
        // 내 이전 선택을 복원하여 UI 하이라이트 등에 활용
        let set = await repository.fetchMyVotes(groupId: gid, scheduleId: sid, date: date)
        self.mySelection = set
    }

    /// 내 투표 저장 → 저장 후 집계 재조회로 UI 갱신
    func saveMyVotes(for date: Date, slots: Set<TimeSlot>) async {
        // 한글 주석: 필요 시 뷰에서 최신 식별자를 먼저 주입하세요 (예시)
        // self.setScheduleIdIfNeeded(externalScheduleId)
        // self.setGroupIdIfNeeded(externalGroupId)
        // 그룹/스케줄 식별자 공백 제거 후 검증
        let gid = groupId.trimmingCharacters(in: .whitespacesAndNewlines)
        let sid = scheduleId.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !gid.isEmpty, !sid.isEmpty else {
            print("⚠️ [VoteVM] saveMyVotes: 빈 ID(gid:'\(gid)' sid:'\(sid)') → 저장 생략")
            return
        }
        guard !slots.isEmpty else {
            print("⚠️ [VoteVM] saveMyVotes: 선택 슬롯 없음 → 저장 생략")
            return
        }
        // 같은 사람이 재투표해도 명 수가 늘어나지 않도록 Repository에서 덮어쓰기+델타 집계를 수행
        await repository.saveVotes(groupId: gid, scheduleId: sid, date: date, slots: slots)
        // 저장 직후 UI 동기화: 집계/내 선택 재로드
        await loadAggregates(for: date)
        await loadMyVotes(for: date)
    }
}
