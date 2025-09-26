//
//  ScheduleVoteRepository.swift
//  Groobean
//
//  Created by kaeun on 9/15/25.
//

import SwiftUI
import FirebaseFirestore
import FirebaseAuth

// 슬롯별 집계 타입(프로젝트에서 동일 타입을 쓰도록 맞춤)
typealias SlotCountMap = [TimeSlot: Int]

// MARK: - 투표 집계를 제공하는 리포지터리 프로토콜
protocol ScheduleVoteRepository {
    /// 특정 일정/날짜에 대한 슬롯별 집계 조회
    func fetchAggregatedCounts(scheduleId: String, date: Date) async -> SlotCountMap
    /// 특정 날짜의 나의 투표 슬롯을 저장
    func saveVotes(scheduleId: String, date: Date, slots: Set<TimeSlot>) async
    /// 특정 날짜의 나의 투표 슬롯 집합을 반환
    func fetchMyVotes(scheduleId: String, date: Date) async -> Set<TimeSlot>
}

// MARK: - Firestore 구현체
final class FirestoreScheduleVoteRepository: ScheduleVoteRepository {
    static let shared = FirestoreScheduleVoteRepository()
    private init() {}
    private let db = Firestore.firestore()

    // 날짜 문자열 키: 프로젝트에서 이미 쓰는 포맷이 있다면 그걸 사용
    private func dayKey(for date: Date) -> String {
        DateFormatter.pendingSchedule.string(from: date) // 예: "yy.MM.dd (E)"
    }

    func fetchAggregatedCounts(scheduleId: String, date: Date) async -> SlotCountMap {
        do {
            let ref = db.collection("voteAggregates")
                .document(scheduleId)
                .collection("dates")
                .document(dayKey(for: date))
            let snap = try await ref.getDocument()
            guard let data = snap.data() else { return [:] }
            // SlotCountMap 복원 로직은 프로젝트에 맞게 구현
            return SlotCountMap.fromFirestore(data: data)
        } catch {
            print("집계 조회 실패: \(error)")
            return [:]
        }
    }

    func saveVotes(scheduleId: String, date: Date, slots: Set<TimeSlot>) async {
        guard let uid = Auth.auth().currentUser?.uid else { return }
        do {
            let ref = db.collection("userVotes")
                .document(scheduleId)
                .collection("dates")
                .document(dayKey(for: date))
                .collection("users")
                .document(uid)

            try await ref.setData(["slots": slots.map { $0.toDictionary() }])
        } catch {
            print("내 투표 저장 실패: \(error)")
        }
    }

    func fetchMyVotes(scheduleId: String, date: Date) async -> Set<TimeSlot> {
        guard let uid = Auth.auth().currentUser?.uid else { return [] }
        do {
            let ref = db.collection("userVotes")
                .document(scheduleId)
                .collection("dates")
                .document(dayKey(for: date))
                .collection("users")
                .document(uid)
            let snap = try await ref.getDocument()
            guard let data = snap.data(),
                  let raw = data["slots"] as? [[String: Any]] else { return [] }
            return Set(raw.compactMap { TimeSlot.fromDictionary($0) })
        } catch {
            print("내 투표 조회 실패: \(error)")
            return []
        }
    }
}
