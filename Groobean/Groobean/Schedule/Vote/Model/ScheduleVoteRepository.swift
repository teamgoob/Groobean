//
//  ScheduleVoteRepository.swift
//  Groobean
//
//  Created by kaeun on 9/15/25.
//


import SwiftUI
import FirebaseFirestore
import FirebaseAuth

/// 투표자 썸네일 표현용 경량 모델
struct MemberThumb {
    let uid: String
    let displayName: String?
    let photoURL: String?
}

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
    
//    // 그룹/스케줄 공통 베이스 경로 생성 헬퍼
//    private func baseScheduleRef(groupId: String, scheduleId: String) -> DocumentReference {
//        // 경로: /groups/{groupId}/schedules/{scheduleId}
//        db.collection("groups")
//            .document(groupId)
//            .collection("pendingSchedules")
//            .document(scheduleId)
//    }
    // MARK: - 특정 일정/날짜에 대한 슬롯별 집계 조회
    func fetchAggregatedCounts(groupId: String, scheduleId: String, date: Date) async -> SlotCountMap {
        do {
            // 같은 날짜 키로 저장된 집계 문서 조회
            let ref = db.collection("groups")
                .document(groupId)
                .collection("voteAggregates")
                .document(scheduleId)
                .collection("dates")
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
    
    // MARK: - 특정 날짜의 나의 투표 슬롯을 저장 (C안: 평탄화 스키마)
    func saveVotes(groupId: String, scheduleId: String, date: Date, slots: Set<TimeSlot>) async {
        // 동일인을 식별하기 위한 UID가 없으면 저장하지 않음
        guard let uid = Auth.auth().currentUser?.uid else {
            print("[Vote] UID 없음 → 저장 불가")
            return
        }

        let day = dayKey(for: date)
        let docId = "\(scheduleId)_\(day)_\(uid)"

        // 한국어 주석: C안 평탄화 경로
        // /groups/{groupId}/voteEntries/{docId}  (docId = "{scheduleId}_{dayKey}_{uid}")
        let entryRef = db.collection("groups")
            .document(groupId)
            .collection("voteEntries")
            .document(docId)

        // 한국어 주석: 집계 문서 경로는 기존과 동일 유지
        // /groups/{groupId}/voteAggregates/{scheduleId}/dates/{dayKey}
        let aggregateRef = db.collection("groups")
            .document(groupId)
            .collection("voteAggregates")
            .document(scheduleId)
            .collection("dates")
            .document(day)

        do {
            // 한국어 주석: 트랜잭션으로 이전 투표 → 델타 계산 → voteEntries 저장 → 집계 반영까지 원자 처리
            _ = try await db.runTransaction { txn, _ in
                // 이전 엔트리 읽기
                let oldSnap = try? txn.getDocument(entryRef)
                let oldSlotsArr = (oldSnap?.data()?["slots"] as? [[String: Any]] ?? [])
                    .compactMap { TimeSlot.fromDictionary($0) }
                let old = Set(oldSlotsArr)

                // 델타 계산
                let removed = old.subtracting(slots)
                let added   = slots.subtracting(old)

                // 엔트리 문서 덮어쓰기(merge:false)
                let payload: [String: Any] = [
                    "scheduleId": scheduleId,
                    "dayKey": day,
                    "uid": uid,
                    "slots": slots.map { $0.toDictionary() },
                    "updatedAt": FieldValue.serverTimestamp()
                ]
                txn.setData(payload, forDocument: entryRef, merge: false)

                // 집계 반영: 제거는 -1, 추가는 +1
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
            print("✅ voteEntry 저장 완료(C안): \(docId)")
        } catch {
            print("❌ voteEntry 저장(트랜잭션) 실패: \(error)")
        }
    }
    // MARK: - 특정 날짜의 나의 투표 슬롯 집합을 반환 (C안: 평탄화 스키마)
    func fetchMyVotes(groupId: String, scheduleId: String, date: Date) async -> Set<TimeSlot> {
        guard let uid = Auth.auth().currentUser?.uid else { return [] }
        let day = dayKey(for: date)
        let docId = "\(scheduleId)_\(day)_\(uid)"

        let ref = db.collection("groups")
            .document(groupId)
            .collection("voteEntries")
            .document(docId)

        do {
            let snap = try await ref.getDocument()
            guard let data = snap.data(),
                  let raw = data["slots"] as? [[String: Any]] else { return [] }
            return Set(raw.compactMap { TimeSlot.fromDictionary($0) })
        } catch {
            print("❌ 내 투표 조회 실패(C안): \(error)")
            return []
        }
    }

    // MARK: - 슬롯별 투표자 썸네일/프로필 조회 (C안: voteEntries 사용)

    /// 특정 일정+날짜+슬롯에 투표한 사용자 썸네일(닉네임/사진) 목록을 반환
    /// - 경로: /groups/{groupId}/voteEntries
    /// - 필터: scheduleId == X AND dayKey == Y AND slots arrayContains slotDict
    func fetchVotersForSlot(groupId: String, scheduleId: String, date: Date, slot: TimeSlot) async -> [MemberThumb] {
        let day = dayKey(for: date)
        let col = db.collection("groups").document(groupId).collection("voteEntries")
        do {
            let snap = try await col
                .whereField("scheduleId", isEqualTo: scheduleId)
                .whereField("dayKey", isEqualTo: day)
                .whereField("slots", arrayContains: slot.toDictionary())
                .getDocuments()
            let uids = snap.documents.compactMap { $0.data()["uid"] as? String }
            return await fetchMemberThumbs(groupId: groupId, uids: uids)
        } catch {
            print("❌ [fetchVotersForSlot] 실패: \(error)")
            return []
        }
    }

    /// 주어진 uid 배열에 대해 그룹 멤버 → users 순으로 프로필 정보를 병합하여 반환
    private func fetchMemberThumbs(groupId: String, uids: [String]) async -> [MemberThumb] {
        let unique = Array(Set(uids))
        return await withTaskGroup(of: MemberThumb?.self) { group in
            for uid in unique {
                group.addTask { [db] in
                    // 1) 그룹 멤버 경로 우선
                    let gRef = db.collection("groups").document(groupId)
                        .collection("members").document(uid)
                    if let gSnap = try? await gRef.getDocument(),
                       let g = gSnap.data() {
                        let name = (g["nickname"] as? String) ?? (g["displayName"] as? String)
                        let photo = (g["profileImageUrl"] as? String)
                            ?? (g["photoURL"] as? String)
                            ?? (g["avatarUrl"] as? String)
                        return MemberThumb(uid: uid, displayName: name, photoURL: photo)
                    }
                    // 2) users 폴백
                    let uRef = db.collection("users").document(uid)
                    if let uSnap = try? await uRef.getDocument(),
                       let u = uSnap.data() {
                        let name = (u["nickname"] as? String) ?? (u["displayName"] as? String)
                        let photo = (u["profileImageUrl"] as? String)
                            ?? (u["photoURL"] as? String)
                            ?? (u["avatarUrl"] as? String)
                        return MemberThumb(uid: uid, displayName: name, photoURL: photo)
                    }
                    // 3) 모두 실패 시 빈 썸네일
                    return MemberThumb(uid: uid, displayName: nil, photoURL: nil)
                }
            }
            var result: [MemberThumb] = []
            for await item in group {
                if let t = item { result.append(t) }
            }
            return result
        }
    }
    // MARK: - 특정 일정+날짜+슬롯에 투표한 사용자 uid 목록만 반환 (C안: 평탄화, 경량 버전)
    /// 경로: /groups/{groupId}/voteEntries
    /// 필터: scheduleId == X AND dayKey == Y AND slots arrayContains slotDict
    /// 반환: 해당 슬롯에 투표한 사용자 uid 배열(중복 제거 안 함, 필요 시 상위에서 Set 처리)
    func fetchVoterUIDsForSlot(groupId: String, scheduleId: String, date: Date, slot: TimeSlot) async -> [String] {
        let day = dayKey(for: date)
        let col = db.collection("groups").document(groupId).collection("voteEntries")
        do {
            let snap = try await col
                .whereField("scheduleId", isEqualTo: scheduleId)
                .whereField("dayKey", isEqualTo: day)
                .whereField("slots", arrayContains: slot.toDictionary())
                .getDocuments()
            return snap.documents.compactMap { $0.data()["uid"] as? String }
        } catch {
            print("❌ [fetchVoterUIDsForSlot] 실패: \(error)")
            return []
        }
    }
}
