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

    /// 특정 일정/날짜의 슬롯별 집계 문서를 실시간 구독
    /// - Returns: 리스너 해제용 핸들(ListenerRegistration)
    func startListeningAggregatedCounts(
        groupId: String,
        scheduleId: String,
        date: Date,
        onChange: @escaping (SlotCountMap) -> Void,
        onError: @escaping (Error) -> Void
    ) -> ListenerRegistration

    /// 특정 일정/날짜에 대한 '내 투표' 엔트리를 실시간 구독
    /// - Returns: 리스너 해제용 핸들(ListenerRegistration)
    func startListeningMyVotes(
        groupId: String,
        scheduleId: String,
        date: Date,
        onChange: @escaping (Set<TimeSlot>) -> Void,
        onError: @escaping (Error) -> Void
    ) -> ListenerRegistration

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

    // 집계 문서 경로(평탄화): /groups/{groupId}/voteAggregates/{scheduleId}_{dayKey}
    // 왜: 중첩 레벨(dates 서브컬렉션)을 제거해 경로 깊이를 줄이고, 조회/삭제를 단순화
    private func aggregateDocRef(groupId: String, scheduleId: String, date: Date) -> DocumentReference {
        let day = dayKey(for: date)
        let docId = "\(scheduleId)_\(day)" // 예: "K9W..._25.10.30 (목)"
        return db.collection("groups")
            .document(groupId)
            .collection("voteAggregates")
            .document(docId)
    }

    // MARK: - 특정 일정/날짜에 대한 슬롯별 집계 조회
    func fetchAggregatedCounts(groupId: String, scheduleId: String, date: Date) async -> SlotCountMap {
        do {
            // 한국어: 평탄화된 경로로 집계 문서 단건 조회
            // /groups/{groupId}/voteAggregates/{scheduleId}_{dayKey}
            let ref = aggregateDocRef(groupId: groupId, scheduleId: scheduleId, date: date)
            let snap = try await ref.getDocument()
            guard let data = snap.data() else { return [:] }
            return SlotCountMap.fromFirestore(data: data)
        } catch {
            print("집계 조회 실패: \(error)")
            return [:]
        }
    }

    // MARK: - 특정 일정/날짜에 대한 슬롯별 집계 실시간 구독
    func startListeningAggregatedCounts(
        groupId: String,
        scheduleId: String,
        date: Date,
        onChange: @escaping (SlotCountMap) -> Void,
        onError: @escaping (Error) -> Void
    ) -> ListenerRegistration {
        //집계 문서(/voteAggregates/{scheduleId}_{dayKey})를 실시간 구독
        let gid = groupId.trimmingCharacters(in: .whitespacesAndNewlines)
        let sid = scheduleId.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !gid.isEmpty, !sid.isEmpty else {
            // 리스너는 반드시 반환해야 하므로 더미 리스너 반환
            let dummy = db.collection("_invalid").document(UUID().uuidString)
            return dummy.addSnapshotListener { _, _ in }
        }

        let ref = aggregateDocRef(groupId: gid, scheduleId: sid, date: date)
        return ref.addSnapshotListener { snap, error in
            if let error = error {
                onError(error)
                return
            }
            guard let data = snap?.data() else {
                onChange([:])
                return
            }
            onChange(SlotCountMap.fromFirestore(data: data))
        }
    }
    
    // MARK: - 특정 날짜의 나의 투표 슬롯을 저장 (C안: 평탄화 스키마)
    func saveVotes(groupId: String, scheduleId: String, date: Date, slots: Set<TimeSlot>) async {
        // 동일인을 식별하기 위한 UID가 없으면 저장하지 않음
        guard let uid = Auth.auth().currentUser?.uid else {
            print("[Vote] UID 없음 → 저장 불가")
            return
        }
        //경로 안전성 보강 — 공백 제거 후 빈값 가드
        let gid = groupId.trimmingCharacters(in: .whitespacesAndNewlines)
        let sid = scheduleId.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !gid.isEmpty else {
            print("[Vote] groupId 비어 있음 → 저장 중단")
            return
        }
        guard !sid.isEmpty else {
            print("[Vote] scheduleId 비어 있음 → 저장 중단")
            return
        }

        let day = dayKey(for: date)
        let docId = "\(sid)_\(day)_\(uid)"

        // 한국어 주석: C안 평탄화 경로
        // /groups/{groupId}/voteEntries/{docId}  (docId = "{scheduleId}_{dayKey}_{uid}")
        let entryRef = db.collection("groups")
            .document(gid)
            .collection("voteEntries")
            .document(docId)

        // 집계 문서 경로(평탄화): /groups/{groupId}/voteAggregates/{scheduleId}_{dayKey}
        // 왜: 중첩 컬렉션(dates)을 제거해 경로 깊이를 낮추고, 삭제/조회 단순화
        let aggregateRef = aggregateDocRef(groupId: gid, scheduleId: sid, date: date)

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
                    "scheduleId": sid,
                    "dayKey": day,
                    "uid": uid,
                    "slots": slots.map { $0.toDictionary() },
                    "updatedAt": FieldValue.serverTimestamp()
                ]
                txn.setData(payload, forDocument: entryRef, merge: false)

                // 집계 반영: 현재 문서를 읽고 델타 적용 → 0이 된 키 제거 → 비면 문서 삭제
                var agg: [String: Int] = [:]
                if let aggSnap = try? txn.getDocument(aggregateRef),
                   let raw = aggSnap.data() {
                    for (k, v) in raw {
                        // 슬롯 키만 복원 (h?q? 포맷 + 숫자 값)
                        if k.first == "h", k.contains("q"),
                           let n = (v as? NSNumber)?.intValue {
                            agg[k] = n
                        }
                    }
                }
                // 제거는 -1
                for s in removed {
                    let key = VoteSlotKey.make(s)
                    let next = (agg[key] ?? 0) - 1
                    agg[key] = next
                }
                // 추가는 +1
                for s in added {
                    let key = VoteSlotKey.make(s)
                    let next = (agg[key] ?? 0) + 1
                    agg[key] = next
                }
                // 0 이하 키 제거
                agg = agg.filter { $0.value > 0 }

                if agg.isEmpty {
                    // 더 이상 아무 슬롯도 남지 않으면 집계 문서 삭제
                    txn.deleteDocument(aggregateRef)
                } else {
                    // 남은 키만 덮어쓰기 (merge:false)로 문서 정규화
                    txn.setData(agg, forDocument: aggregateRef, merge: false)
                }
                return nil
            }
            print("✅ voteEntry 저장 완료(C안): \(docId)")
            print("🟢 [Vote Debug] gid:\(gid) sid:\(sid) day:\(day) uid:\(uid)")
        } catch {
            print("❌ voteEntry 저장(트랜잭션) 실패: \(error)")
        }
    }
    // MARK: - 특정 날짜의 나의 투표 슬롯 집합을 반환 (C안: 평탄화 스키마)
    func fetchMyVotes(groupId: String, scheduleId: String, date: Date) async -> Set<TimeSlot> {
        guard let uid = Auth.auth().currentUser?.uid else { return [] }
        let gid = groupId.trimmingCharacters(in: .whitespacesAndNewlines)
        let sid = scheduleId.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !gid.isEmpty, !sid.isEmpty else {
            print("⚠️ [fetchMyVotes] 빈 ID(gid:'\(gid)' sid:'\(sid)') → 조회 중단")
            return []
        }
        let day = dayKey(for: date)
        let docId = "\(sid)_\(day)_\(uid)"

        let ref = db.collection("groups")
            .document(gid)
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

    // MARK: - 특정 일정/날짜에 대한 내 투표 실시간 구독
    func startListeningMyVotes(
        groupId: String,
        scheduleId: String,
        date: Date,
        onChange: @escaping (Set<TimeSlot>) -> Void,
        onError: @escaping (Error) -> Void
    ) -> ListenerRegistration {
        // 로그인 사용자 UID 기준으로 voteEntries 문서(단건)를 실시간 구독
        let uid = Auth.auth().currentUser?.uid ?? ""

        //  경로 안전성 보강 — 공백 제거 후 빈값 가드
        let gid = groupId.trimmingCharacters(in: .whitespacesAndNewlines)
        let sid = scheduleId.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !gid.isEmpty, !sid.isEmpty, !uid.isEmpty else {
            // 리스너는 반드시 반환해야 하므로 더미 리스너 반환
            let dummy = db.collection("_invalid").document(UUID().uuidString)
            return dummy.addSnapshotListener { _, _ in }
        }

        let day = dayKey(for: date)
        let docId = "\(sid)_\(day)_\(uid)"

        let ref = db.collection("groups")
            .document(gid)
            .collection("voteEntries")
            .document(docId)

        return ref.addSnapshotListener { snap, error in
            if let error = error {
                onError(error)
                return
            }
            guard let data = snap?.data(),
                  let raw = data["slots"] as? [[String: Any]] else {
                onChange([])
                return
            }
            let set = Set(raw.compactMap { TimeSlot.fromDictionary($0) })
            onChange(set)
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
