//
//  ScheduleRepository+Cleanup.swift
//  Groobean
//
//  Created by kaeun on 10/29/25.
//

import Foundation
import FirebaseFirestore

extension ScheduleRepository {
// MARK: - 조율일정(pendingSchedules)을 Firestore에서 삭제 + 관련 투표 데이터 정리
func deleteSchedule(_ schedule: PendingScheduleModel, groupId: String) async {
    await deletePendingById(groupId: groupId, documentId: schedule.documentId)
}
}

extension ScheduleRepository {
/// 조율일정 삭제(문서 ID 기반) + 투표 데이터 정리
func deletePendingById(groupId: String, documentId: String) async {
    let db = Firestore.firestore()
    // 문서 ID 확인
    guard !documentId.isEmpty else {
        print("[삭제 실패] 문서 ID가 비어 있음: \(documentId)")
        return
    }
    guard !groupId.isEmpty else {
        print("[삭제 실패] groupId가 비어 있음")
        return
    }
    
    do {
        let groupDoc = db.collection("groups").document(groupId)
        let pendingDoc = groupDoc
            .collection("pendingSchedules")
            .document(documentId)
        
        // 1) 평탄화 스키마(C안) 경로 삭제
        // 경로: /groups/{groupId}/voteEntries  (where scheduleId == documentId)
        do {
            try await deleteVoteEntriesBySchedule(groupId: groupId, scheduleId: documentId)
            print("🧹 voteEntries 정리 완료: /groups/\(groupId)/voteEntries (scheduleId=\(documentId))")
        } catch {
            print("⚠️ voteEntries 정리 실패(무시 가능): \(error)")
        }

        // 2) 집계 경로 삭제 (평탄화 스키마)
        // 경로: /groups/{groupId}/voteAggregates/{scheduleId}_{dayKey} → {documentId}_* 전부 삭제
        do {
            let aggCol = groupDoc.collection("voteAggregates")
            let prefix = documentId + "_"
            let upperBound = prefix + "\u{F7FF}" // Firestore 문자열 상한(문서ID 범위 쿼리)

            let snap = try await aggCol
                .whereField(FieldPath.documentID(), isGreaterThanOrEqualTo: prefix)
                .whereField(FieldPath.documentID(), isLessThan: upperBound)
                .getDocuments()

            if !snap.isEmpty {
                let batch = db.batch()
                for doc in snap.documents {
                    batch.deleteDocument(doc.reference)
                }
                try await batch.commit()
                print("🧹 voteAggregates(평탄화) 정리 완료: prefix=\(prefix), count=\(snap.count)")
            } else {
                print("ℹ️ voteAggregates(평탄화) 대상 없음: prefix=\(prefix)")
            }
        } catch {
            print("⚠️ voteAggregates(평탄화) 정리 실패(무시 가능): \(error)")
        }

        // 4) 조율일정 문서 삭제
        try await pendingDoc.delete()
        print("✅ 조율일정 문서 삭제 완료: \(pendingDoc.path)")
        // ✅ 보너스: 그룹 내 고아 votes/voteAggregates 정리(스케줄 문서가 존재하지 않는 id 전부 제거)
        await cleanupOrphanVotesAndAggregates(groupId: groupId)

        // 디버그 로그
        print("🧾 삭제 요청 scheduleId: \(documentId)")
        // 주석: 실시간 리스너가 .removed 이벤트를 내려주므로 로컬 수정 불필요
        
    } catch {
        print("[삭제 실패] id=\(documentId), error=\(error)")
    }
}
}

// MARK: - C안 평탄화 스키마 - voteEntries 일괄 삭제
extension ScheduleRepository {
    // 한국어 주석: C안 평탄화 스키마 - 특정 scheduleId의 표 엔트리를 일괄 삭제
    func deleteVoteEntriesBySchedule(groupId: String, scheduleId: String, batchSize: Int = 300) async throws {
        let db = Firestore.firestore()
        let col = db.collection("groups").document(groupId).collection("voteEntries")
        while true {
            let snap = try await col
                .whereField("scheduleId", isEqualTo: scheduleId)
                .limit(to: batchSize)
                .getDocuments()
            if snap.isEmpty { break }
            let batch = db.batch()
            for doc in snap.documents {
                batch.deleteDocument(doc.reference)
            }
            try await batch.commit()
            print("🧹 voteEntries batch 삭제: \(snap.count)건 (scheduleId=\(scheduleId))")
        }
    }
}

// MARK: - votes , votesAggregate 삭제 관련 헬퍼 함수 extension
extension ScheduleRepository {
    // 단일 컬렉션을 batch로 비우는 도우미 (문서만 있는 1단계 깊이)
     func deleteCollectionFlat(_ collection: CollectionReference, batchSize: Int = 200) async throws {
        let db = Firestore.firestore()
        while true {
            let snap = try await collection.limit(to: batchSize).getDocuments()
            if snap.isEmpty { break }
            let batch = db.batch()
            for doc in snap.documents {
                batch.deleteDocument(doc.reference)
            }
            try await batch.commit()
        }
    }

    // /{rootDoc}/dates/{dayKey} 형태의 하위 컬렉션을 비우는 도우미(각 day 문서만 삭제)
    func deleteSubcollectionDates(rootDoc: DocumentReference, batchSize: Int = 200) async throws {
        // 날짜 문서만 존재하는 스키마에 최적화된 삭제
        let db = Firestore.firestore()
        let datesCol = rootDoc.collection("dates")

        while true {
            let snap = try await datesCol.limit(to: batchSize).getDocuments()
            if snap.isEmpty { break }
            let batch = db.batch()
            for doc in snap.documents {
                batch.deleteDocument(doc.reference)
            }
            try await batch.commit()
        }

        // 모든 날짜 문서 제거 후 루트 문서도 삭제(없어도 무시)
        do {
            try await rootDoc.delete()
            print("🧹 voteAggregates 루트 문서 삭제: \(rootDoc.path)")
        } catch {
            print("⚠️ voteAggregates 루트 문서 삭제 실패(무시 가능): \(error.localizedDescription)")
        }
    }
    
    
    func deleteSubtreeDatesMembers(rootDoc: DocumentReference, batchSize: Int = 200) async throws {
        // 스키마 호환: members 유무 모두 대응
        let db = Firestore.firestore()
        let datesCol = rootDoc.collection("dates")
        let dateDocs = try await datesCol.getDocuments().documents

        for dateDoc in dateDocs {
            let membersCol = dateDoc.reference.collection("members")

            // members 하위가 있으면 모두 삭제 (없으면 즉시 빠져나옴)
            while true {
                let memberSnap = try await membersCol.limit(to: batchSize).getDocuments()
                if memberSnap.isEmpty { break }
                let batch = db.batch()
                for memberDoc in memberSnap.documents {
                    batch.deleteDocument(memberDoc.reference)
                }
                try await batch.commit()
            }

            // 날짜 문서 자체 삭제 (members 없더라도 날짜만 있는 스키마 대응)
            try await dateDoc.reference.delete()
        }

        // 루트 문서 삭제 시도 (이미 없어도 무시)
        do {
            try await rootDoc.delete()
            print("🧹 루트 문서 삭제: \(rootDoc.path)")
        } catch {
            print("⚠️ 루트 문서 삭제 실패(무시 가능): \(error.localizedDescription)")
        }
    }

}



// MARK: - 1회성 백필: 오래된 확정 문서에 finalDate/status 채우고 pending 전용 필드 제거
extension ConfirmedScheduleRepository {
    func backfillLegacyConfirmedDocuments(groupId: String) async {
        let col = Firestore.firestore()
            .collection("groups").document(groupId)
            .collection("confirmedSchedules")
        do {
            let snap = try await col.getDocuments()
            var count = 0
            let batch = Firestore.firestore().batch()

            for doc in snap.documents {
                let data = doc.data()
                // finalDate가 없으면 백필 대상
                if data["finalDate"] == nil {
                    // 최선의 후보: expectedDates의 첫 값 → 없으면 voteStartDate → 없으면 createdAt → 마지막으로 현재 시각
                    var chosen: Date? = nil
                    if let arr = data["expectedDates"] as? [Timestamp], let first = arr.first {
                        chosen = first.dateValue()
                    }
                    if chosen == nil, let ts = data["voteStartDate"] as? Timestamp {
                        chosen = ts.dateValue()
                    }
                    if chosen == nil, let ts = data["createdAt"] as? Timestamp {
                        chosen = ts.dateValue()
                    }
                    if chosen == nil { chosen = Date() }

                    var patch: [String: Any] = [
                        "finalDate": Timestamp(date: chosen!),
                        "status": "confirmed",
                        "updatedAt": FieldValue.serverTimestamp(),
                        // 조율 전용 필드 정리
                        "expectedDates": FieldValue.delete(),
                        "voteStartDate": FieldValue.delete(),
                        "voteEndDate": FieldValue.delete(),
                        "tabRaw": FieldValue.delete(),
                        "styleRaw": FieldValue.delete()
                    ]
                    // id, groupId 보강 (없는 경우에만)
                    if data["id"] == nil { patch["id"] = doc.documentID }
                    if data["groupId"] == nil { patch["groupId"] = groupId }

                    batch.setData(patch, forDocument: doc.reference, merge: true)
                    count += 1
                }
            }

            if count > 0 {
                try await batch.commit()
            }
        } catch {
            print("백필 오류:", error.localizedDescription)
        }
    }
}


// MARK: - 고아 votes/voteAggregates 스윕 헬퍼
extension ScheduleRepository {
    /// 그룹 내에서 pending/confirmed 어디에도 존재하지 않는 scheduleId의 voteAggregates(평탄화)와 레거시 votes를 정리
    /// - 평탄화 스키마: /groups/{groupId}/voteAggregates/{scheduleId}_{dayKey}
    /// - 동작: voteAggregates를 페이징 순회하여 prefix(scheduleId) 기준으로 고아 여부 판단 후 삭제
    func cleanupOrphanVotesAndAggregates(groupId: String, batchSize: Int = 300) async {
        let db = Firestore.firestore()
        let groupDoc = db.collection("groups").document(groupId)
        let voteAggCol = groupDoc.collection("voteAggregates")

        do {
            // 1) 평탄화된 voteAggregates 전수 스캔(페이징)
            var lastAgg: QueryDocumentSnapshot? = nil
            var removedAgg = 0
            while true {
                var q: Query = voteAggCol.limit(to: batchSize)
                if let l = lastAgg { q = q.start(afterDocument: l) }
                let snap = try await q.getDocuments()
                if snap.isEmpty { break }

                for doc in snap.documents {
                    // 문서 ID 형식: {scheduleId}_{dayKey}
                    let docId = doc.documentID
                    guard let sep = docId.firstIndex(of: "_") else { continue } // 포맷 불일치 문서는 건너뜀
                    let scheduleId = String(docId[..<sep])

                    // 해당 스케줄이 pending/confirmed 어디에도 없다면 고아로 간주
                    async let p = groupDoc.collection("pendingSchedules").document(scheduleId).getDocument()
                    async let c = groupDoc.collection("confirmedSchedules").document(scheduleId).getDocument()
                    let (pDoc, cDoc) = try await (p, c)

                    if !pDoc.exists && !cDoc.exists {
                        try? await doc.reference.delete()
                        removedAgg += 1
                    }
                }

                lastAgg = snap.documents.last
                if snap.count < batchSize { break }
            }
            print("🧹 고아 voteAggregates(평탄화) 정리 완료: removed=\(removedAgg)")

            // 2) (선택적 레거시) /groups/{gid}/votes/{scheduleId}/dates/*/members/* 트리 정리
            //    프로젝트에 votes를 사용하지 않는 경우 0건으로 통과됨
            let votesCol = groupDoc.collection("votes")
            var lastVotes: QueryDocumentSnapshot? = nil
            var removedVotes = 0
            while true {
                var q: Query = votesCol.limit(to: batchSize)
                if let l = lastVotes { q = q.start(afterDocument: l) }
                let snap = try await q.getDocuments()
                if snap.isEmpty { break }

                for root in snap.documents {
                    let scheduleId = root.documentID
                    async let p = groupDoc.collection("pendingSchedules").document(scheduleId).getDocument()
                    async let c = groupDoc.collection("confirmedSchedules").document(scheduleId).getDocument()
                    let (pDoc, cDoc) = try await (p, c)

                    if !pDoc.exists && !cDoc.exists {
                        try? await deleteSubtreeDatesMembers(rootDoc: root.reference)
                        removedVotes += 1
                    }
                }

                lastVotes = snap.documents.last
                if snap.count < batchSize { break }
            }
            print("🧹 고아 votes(레거시) 정리 완료: removed=\(removedVotes)")
        } catch {
            print("⚠️ 고아 데이터 정리 스윕 실패: \(error.localizedDescription)")
        }
    }
}
