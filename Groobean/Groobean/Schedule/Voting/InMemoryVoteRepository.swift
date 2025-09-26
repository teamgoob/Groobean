//
//  InMemoryVoteRepository.swift
//  Groobean
//
//  Created by kaeun on 9/15/25.
//

import Foundation

//임시 인메모리 구현(항상 빈 집계 반환)
final class InMemoryVoteRepository: ScheduleVoteRepository {
    static let shared = InMemoryVoteRepository()
    private init() {}
    
    private struct Key: Hashable {
        let scheduleId: UUID
        let day: Date
    }

    private var aggregates: [Key: [TimeSlot: Int]] = [:]
    private var myVotes: [Key: Set<TimeSlot>] = [:]


    func fetchAggregatedCounts(scheduleId: UUID, date: Date) async -> SlotCountMap {
        // 날짜를 하루 단위로 정규화하여 키를 만들고, 저장된 슬롯 집계를 반환
        let dayKey = Calendar.current.startOfDay(for: date)
        let key = Key(scheduleId: scheduleId, day: dayKey)
        return aggregates[key] ?? [:]
    }
    
    func saveVotes(scheduleId: UUID, date: Date, slots: Set<TimeSlot>) async {
            let dayKey = Calendar.current.startOfDay(for: date)
            let key = Key(scheduleId: scheduleId, day: dayKey)

            var agg = aggregates[key] ?? [:]
            let previous = myVotes[key] ?? []

            for slot in previous {
                if let current = agg[slot] {
                    let next = current - 1
                    if next <= 0 { agg.removeValue(forKey: slot) }
                    else { agg[slot] = next }
                }
            }

            for slot in slots {
                agg[slot] = (agg[slot] ?? 0) + 1
            }

            myVotes[key] = slots
            aggregates[key] = agg
        }
    
    func fetchMyVotes(scheduleId: UUID, date: Date) async -> Set<TimeSlot> {
        let dayKey = Calendar.current.startOfDay(for: date)
        let key = Key(scheduleId: scheduleId, day: dayKey)
        return myVotes[key] ?? []
    }
}
