//
//  ScheduleVotingViewModel.swift
//  Groobean
//
//  Created by kaeun on 9/5/25.
//

import SwiftUI
import FirebaseFirestore

// MARK: - ViewModel
@MainActor
final class ScheduleVotingViewModel: ObservableObject {
    // 선택된 15분 단위 슬롯 집합
    @Published var selected: Set<TimeSlot> = []

    // Firestore 집계/내 투표 상태
    @Published var counts: SlotCountMap = [:]       // 슬롯별 인원 수
    @Published var mySelection: Set<TimeSlot> = []  // 내가 선택한 슬롯들

    //  : 실시간 리스너 핸들(해제/중복 구독 방지용)
    private var aggregatesListener: ListenerRegistration?
    private var myVotesListener: ListenerRegistration?

    // Firestore Repository 및 식별자
    private let repository = FirestoreScheduleVoteRepository.shared
    //  : 투표 시트가 늦게 문서 ID를 받는 상황을 대비해 변경 가능하도록 선언
    @Published var scheduleId: String
    @Published var groupId: String   // 그룹 식별자(선택된 그룹 기준)
    
    // 스케줄/그룹 식별자 주입용 초기화 메서드
    init(scheduleId: String, groupId: String) {
        self.scheduleId = scheduleId
        self.groupId = groupId
    }

    //  : 외부에서 문서 ID/그룹 ID를 안전하게 주입 (빈 값은 무시)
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
        //  : (호환용) 단발성 조회 대신, 실시간 구독을 시작합니다.
        startListening(for: date)
    }

    /// 내 투표 로드: groups/{groupId}/schedules/{scheduleId}/votes/{dayKey}/members/{uid}
    func loadMyVotes(for date: Date) async {
        //  : (호환용) 단발성 조회 대신, 실시간 구독을 시작합니다.
        startListening(for: date)
    }

    ///  : 투표 화면에서 필요한 데이터(집계/내 투표)를 실시간으로 구독
    /// - 왜: write 이후 수동 refresh(getDocument/getDocuments) 의존을 제거하고, 변경사항을 즉시 UI에 반영하기 위함
    func startListening(for date: Date) {
        //  : 그룹/스케줄 식별자 공백 제거 후 검증
        let gid = groupId.trimmingCharacters(in: .whitespacesAndNewlines)
        let sid = scheduleId.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !gid.isEmpty, !sid.isEmpty else {
            print("⚠️ [VoteVM] startListening: 빈 ID(gid:'\(gid)' sid:'\(sid)') → 구독 생략")
            stopListening()
            counts = [:]
            mySelection = []
            return
        }

        //  : 중복 구독 방지(기존 리스너 해제)
        stopListening()

        //  : 슬롯별 집계 실시간 구독
        aggregatesListener = repository.startListeningAggregatedCounts(
            groupId: gid,
            scheduleId: sid,
            date: date,
            onChange: { [weak self] map in
                Task { @MainActor in
                    self?.counts = map
                }
            },
            onError: { error in
                print("🔥 [VoteVM] aggregates listener error: \(error)")
            }
        )

        //  : 내 투표(선택 슬롯) 실시간 구독
        myVotesListener = repository.startListeningMyVotes(
            groupId: gid,
            scheduleId: sid,
            date: date,
            onChange: { [weak self] set in
                Task { @MainActor in
                    self?.mySelection = set
                    //  : 서버 기준 내 선택을 UI 선택 상태와 동기화(초기 진입/다른 기기 변경 대응)
                    self?.selected = set
                }
            },
            onError: { error in
                print("🔥 [VoteVM] myVotes listener error: \(error)")
            }
        )
    }

    ///  : 실시간 구독 중단
    /// - 왜: 화면 이탈/날짜 변경/스케줄 변경 시 중복 리스너 및 네트워크 낭비 방지
    func stopListening() {
        aggregatesListener?.remove()
        aggregatesListener = nil
        myVotesListener?.remove()
        myVotesListener = nil
    }

    /// 내 투표 저장 → 저장 후 집계 재조회로 UI 갱신
    func saveMyVotes(for date: Date, slots: Set<TimeSlot>) async {
        //  : 필요 시 뷰에서 최신 식별자를 먼저 주입하세요 (예시)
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
        //  : 저장 직후 사용자 체감 지연을 줄이기 위해 낙관적(optimistic) UI 업데이트
        self.mySelection = slots
        self.selected = slots
        //  : 집계/내 선택의 최종 동기화는 리스너가 자동으로 반영
    }
}
