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

    func fetchAggregatedCounts(scheduleId: UUID, date: Date) async -> SlotCountMap {
        // TODO: 실제 구현 연결 전까지 빈 집계 반환
        return [:]
    }
}
