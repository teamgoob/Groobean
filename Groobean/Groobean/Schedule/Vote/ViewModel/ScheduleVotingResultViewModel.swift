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
    
    
    init(schedule: PendingScheduleModel, repository: ScheduleVoteRepository = FirestoreScheduleVoteRepository.shared) {
        self.repository = repository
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
        var tmp: [Date: SlotCountMap] = [:]
        let cal = Calendar.current
        let scheduleId = schedule.documentId

        for day in dates {
            let dayKey = cal.startOfDay(for: day)

            do {
                let snap = try await Firestore.firestore()
                    .collection("votes")
                    .whereField("scheduleId", isEqualTo: scheduleId)
                    .whereField("date", isEqualTo: dayKey)
                    .getDocuments()

                var counts: SlotCountMap = [:]
                for doc in snap.documents {
                    let data = doc.data()
                    if let slotDicts = data["slots"] as? [[String: Int]] {
                        for dict in slotDicts {
                            if let h = dict["hour"], let q = dict["quarter"] {
                                let slot = TimeSlot(hour: h, quarter: q)
                                counts[slot, default: 0] += 1
                            }
                        }
                    }
                }
                tmp[dayKey] = counts
            } catch {
                // 에러가 나더라도 다른 날짜 집계는 계속 진행
                print("집계 조회 오류(\(dayKey)): \(error)")
                tmp[dayKey] = [:]
            }
        }

        // Swift 6 동시성: 메인 액터에서 상태 반영
        let snapshot = tmp
        await MainActor.run {
            self.voteCountsByDate = snapshot
        }
    }
    
    
    // 날짜별 나의 선택 슬롯 (하이라이트용) – 뷰가 재생성돼도 유지됨
    @Published var mySelectionsByDate: [Date: Set<TimeSlot>] = [:]
    
    
    // 사용자의 투표 저장 + 로컬 상태 반영 (Firestore 직접 접근)
    func saveMyVotes(for schedule: PendingScheduleModel, date: Date, slots: Set<TimeSlot>) async {
        let dayKey = Calendar.current.startOfDay(for: date)
        let scheduleId = schedule.documentId
        
        
        // 저장 책임을 저장소로 위임하여 경로/포맷/UID 일관성 확보
        await repository.saveVotes(scheduleId: scheduleId, date: dayKey, slots: slots)
        // 로컬 하이라이트 반영 + 방금 투표한 일정만 즉시 갱신하도록 알림 전송
        await MainActor.run {
            // 선택 상태를 즉시 반영
            self.mySelectionsByDate[dayKey] = slots
            // 리스트/행이 scheduleId로 필터링하여 자기 셀만 리프레시할 수 있도록 문서 ID 포함
            NotificationCenter.default.post(
                name: .didSubmitVotes,
                object: nil,
                userInfo: ["scheduleId": schedule.documentId]
            )
        }
    }
    
}
