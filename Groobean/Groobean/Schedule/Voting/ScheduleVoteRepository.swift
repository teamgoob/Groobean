//
//  ScheduleVoteRepository.swift
//  Groobean
//
//  Created by kaeun on 9/15/25.
//
import Foundation

// 슬롯별 집계 타입(프로젝트에서 동일 타입을 쓰도록 맞춤)
typealias SlotCountMap = [TimeSlot: Int]

// 투표 집계를 제공하는 리포지터리 프로토콜
protocol ScheduleVoteRepository {
    // 한국어: 특정 일정/날짜에 대한 슬롯별 집계 조회
    func fetchAggregatedCounts(scheduleId: UUID, date: Date) async -> SlotCountMap
    /// 특정 날짜의 나의 투표 슬롯을 저장
    func saveVotes(scheduleId: UUID, date: Date, slots: Set<TimeSlot>) async
    /// 특정 날짜의 나의 투표 슬롯 집합을 반환
    func fetchMyVotes(scheduleId: UUID, date: Date) async -> Set<TimeSlot>
}

