//
//  ScheduleVoteRepository.swift
//  Groobean
//
//  Created by kaeun on 9/15/25.
//

import SwiftUI
import FirebaseFirestore
import FirebaseAuth

struct VoteSlotKey {
    // 슬롯 키 문자열 생성: "h{hour}q{quarter}"
    static func make(_ slot: TimeSlot) -> String { "h\(slot.hour)q\(slot.quarter)" }
}

// 슬롯별 집계 타입(프로젝트에서 동일 타입을 쓰도록 맞춤)

typealias SlotCountMap = [TimeSlot: Int]

extension Dictionary where Key == TimeSlot, Value == Int {
    /// Firestore 집계 문서 → SlotCountMap 복원
    /// - data: [ 슬롯키("h9q0" 등) : Int ] 형태의 딕셔너리
    /// - 반환: [TimeSlot: Int]
    static func fromFirestore(data: [String: Any]) -> [TimeSlot: Int] {
        var result: [TimeSlot: Int] = [:]
        for (rawKey, rawValue) in data {
            // 집계 문서는 슬롯 키만 저장되어야 함. 다른 메타 필드는 무시
            guard let count = (rawValue as? NSNumber)?.intValue else { continue }
            guard let slot = Self.parseSlotKey(rawKey) else { continue }
            result[slot] = count
        }
        return result
    }

    /// 문자열 키("h{hour}q{quarter}")를 TimeSlot로 파싱
    private static func parseSlotKey(_ key: String) -> TimeSlot? {
        // 기대 포맷: h9q0, h15q1 등
        guard key.first == "h" else { return nil }
        // 'h' 다음부터 'q' 전까지가 hour, 'q' 다음이 quarter
        guard let qIndex = key.firstIndex(of: "q") else { return nil }
        let hourStr = String(key[key.index(after: key.startIndex)..<qIndex])
        let quarterStr = String(key[key.index(after: qIndex)..<key.endIndex])
        guard let hour = Int(hourStr), let quarter = Int(quarterStr) else { return nil }
        return TimeSlot(hour: hour, quarter: quarter)
    }
}

// MARK: - 투표 집계를 제공하는 리포지터리 프로토콜
protocol ScheduleVoteRepository {
    /// 특정 일정/날짜에 대한 슬롯별 집계 조회
    func fetchAggregatedCounts(groupId: String, scheduleId: String, date: Date) async -> SlotCountMap
    /// 특정 날짜의 나의 투표 슬롯을 저장
    func saveVotes(groupId: String, scheduleId: String, date: Date, slots: Set<TimeSlot>) async
    /// 특정 날짜의 나의 투표 슬롯 집합을 반환
    func fetchMyVotes(groupId: String, scheduleId: String, date: Date) async -> Set<TimeSlot>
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
    
    // 그룹/스케줄 공통 베이스 경로 생성 헬퍼
        private func baseScheduleRef(groupId: String, scheduleId: String) -> DocumentReference {
            // 경로: /groups/{groupId}/schedules/{scheduleId}
            db.collection("groups")
              .document(groupId)
              .collection("pendingSchedules")
              .document(scheduleId)
        }
    
    func fetchAggregatedCounts(groupId: String, scheduleId: String, date: Date) async -> SlotCountMap {
        do {
            // 같은 날짜 키로 저장된 집계 문서 조회
            let ref = baseScheduleRef(groupId: groupId, scheduleId: scheduleId)
                .collection("voteAggregates")
                .document(dayKey(for: date))
            let snap = try await ref.getDocument()
            guard let data = snap.data() else { return [:] }
            // 한국어: Firestore 문서 → SlotCountMap 복원
            return SlotCountMap.fromFirestore(data: data)
        } catch {
            print("집계 조회 실패: \(error)")
            return [:]
        }
    }

    func saveVotes(groupId: String, scheduleId: String, date: Date, slots: Set<TimeSlot>) async {
        // 동일인을 식별하기 위한 UID가 없으면 저장하지 않음
        guard let uid = Auth.auth().currentUser?.uid else {
            print("[Vote] UID 없음 → 저장 불가")
            return
        }

        let day = dayKey(for: date)
        
        let scheduleRef = baseScheduleRef(groupId: groupId, scheduleId: scheduleId)

        // 사용자 투표 문서 경로 (1인 1문서로 덮어쓰기)
        let memberRef = scheduleRef
            .collection("votes")
            .document(day)
            .collection("members")
            .document(uid)

        // 슬롯별 집계 문서 경로 (슬롯 키별 카운트 보관)
        let aggregateRef = scheduleRef
            .collection("voteAggregates")
            .document(day)

        do {
            // 트랜잭션의 반환값은 사용하지 않으므로 경고(Result of call to 'runTransaction' is unused)를 피하기 위해 무시
            _ = try await db.runTransaction { txn, _ in
                // 1) 이전 투표 읽기
                let oldSnap = try? txn.getDocument(memberRef)
                let oldSlotsArr = (oldSnap?.data()? ["slots"] as? [[String: Any]] ?? [])
                    .compactMap { TimeSlot.fromDictionary($0) }
                let old = Set(oldSlotsArr)

                // 2) 델타 계산: 제거/추가
                let removed = old.subtracting(slots)
                let added   = slots.subtracting(old)

                // 3) 사용자 문서 덮어쓰기(merge:false)
                let newPayload: [String: Any] = [
                    "slots": slots.map { $0.toDictionary() },
                    "updatedAt": FieldValue.serverTimestamp()
                ]
                txn.setData(newPayload, forDocument: memberRef, merge: false)

                // 4) 집계 반영: 제거는 -1, 추가는 +1 (동일 트랜잭션 내 원자적 반영)
                var updates: [String: Any] = [:]
                for s in removed {
                    updates[VoteSlotKey.make(s)] = FieldValue.increment(Int64(-1))
                }
                for s in added {
                    updates[VoteSlotKey.make(s)] = FieldValue.increment(Int64(1))
                }
                if !updates.isEmpty {
                    txn.setData(updates, forDocument: aggregateRef, merge: true)
                }
                return nil
            }
        } catch {
            print("내 투표 저장(트랜잭션) 실패: \(error)")
        }
    }

    func fetchMyVotes(groupId: String, scheduleId: String, date: Date) async -> Set<TimeSlot> {
        guard let uid = Auth.auth().currentUser?.uid else { return [] }
        do {
            let ref = baseScheduleRef(groupId: groupId, scheduleId: scheduleId)
                .collection("votes")
                .document(dayKey(for: date))
                .collection("members")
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
