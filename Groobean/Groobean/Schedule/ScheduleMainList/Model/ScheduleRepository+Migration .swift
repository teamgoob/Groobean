////
////  ScheduleRepository+Migration.swift
////  Groobean
////
////  Created by kaeun on 10/30/25.
////
//
//import FirebaseFirestore
//
//extension ScheduleRepository {
//    /// 기존 경로(/voteAggregates/{scheduleId}/dates/{dayKey}) → 새 경로(/voteAggregates/{scheduleId}_{dayKey})로 마이그레이션
//    /// - Warning: 한 번만 실행 (중복 방지용 콘솔 로그 포함)
//    func migrateVoteAggregates(groupId: String) async {
//        let db = Firestore.firestore()
//        let groupRef = db.collection("groups").document(groupId)
//        let oldAggCol = groupRef.collection("voteAggregates")
//
//        print("🚀 [Migration] Start voteAggregates flatten for group:", groupId)
//
//        do {
//            // 1️⃣ 기존 scheduleId 문서들 순회
//            let scheduleDocs = try await oldAggCol.getDocuments().documents
//            for scheduleDoc in scheduleDocs {
//                let scheduleId = scheduleDoc.documentID
//                let datesCol = scheduleDoc.reference.collection("dates")
//
//                // 2️⃣ dates 문서들을 새 평탄화 경로로 복사
//                let dateDocs = try await datesCol.getDocuments().documents
//                for dateDoc in dateDocs {
//                    let data = dateDoc.data()
//                    let newId = "\(scheduleId)_\(dateDoc.documentID)" // 평탄화 ID
//                    let newRef = oldAggCol.document(newId)
//                    try await newRef.setData(data, merge: false)
//                    print("✅ migrated:", newRef.path)
//                }
//
//                // 3️⃣ 기존 dates 하위 및 상위 schedule 문서 삭제
//                for dateDoc in dateDocs {
//                    try await dateDoc.reference.delete()
//                }
//                try? await scheduleDoc.reference.delete()
//            }
//
//            print("🎉 [Migration] Completed for group:", groupId)
//        } catch {
//            print("❌ [Migration] Failed:", error.localizedDescription)
//        }
//    }
//    // MARK: - 여러 그룹 일괄 마이그레이션
//    /// 모든 그룹에 대해 voteAggregates 평탄화 마이그레이션을 순차 실행
//    /// - 왜: 운영 중 스키마 변경 시, 그룹별로 수동 실행하는 번거로움을 줄이기 위함
//    /// - 어떻게: /groups 컬렉션을 페이지네이션으로 순회하며, 각 groupId에 대해 migrateVoteAggregates(groupId:) 호출
//    /// - 주의: 데이터가 많은 경우 시간이 오래 걸릴 수 있음(운영 전 테스트 권장)
//    func migrateVoteAggregatesForAllGroups(pageSize: Int = 200) async {
//        let db = Firestore.firestore()
//        let groupsCol = db.collection("groups")
//        print("🚀 [Migration-All] Start for all groups")
//
//        var last: QueryDocumentSnapshot? = nil
//        var totalGroups = 0
//        while true {
//            var q: Query = groupsCol.limit(to: pageSize)
//            if let l = last { q = q.start(afterDocument: l) }
//
//            do {
//                let snap = try await q.getDocuments()
//                if snap.isEmpty { break }
//
//                for groupDoc in snap.documents {
//                    let gid = groupDoc.documentID
//                    print("➡️ [Migration-All] group=\(gid) start")
//                    await migrateVoteAggregates(groupId: gid) // 기존 단일 그룹 마이그레이션 재사용
//                    print("✅ [Migration-All] group=\(gid) done")
//                    totalGroups += 1
//                }
//
//                last = snap.documents.last
//                if snap.count < pageSize { break }
//            } catch {
//                print("❌ [Migration-All] fetch groups failed:", error.localizedDescription)
//                break
//            }
//        }
//
//        print("🎉 [Migration-All] Completed. totalGroups=\(totalGroups)")
//    }
//
//    /// 지정된 그룹들에 한해 선택적으로 마이그레이션 실행
//    /// - 매개변수: groupIds가 비어 있으면 아무 것도 하지 않음(안전 장치)
//    func migrateVoteAggregates(for groupIds: [String]) async {
//        guard !groupIds.isEmpty else {
//            print("ℹ️ [Migration-Select] groupIds is empty → skip")
//            return
//        }
//        print("🚀 [Migration-Select] Start for groups: \(groupIds)")
//        for gid in groupIds {
//            print("➡️ [Migration-Select] group=\(gid) start")
//            await migrateVoteAggregates(groupId: gid)
//            print("✅ [Migration-Select] group=\(gid) done")
//        }
//        print("🎉 [Migration-Select] Completed. total=\(groupIds.count)")
//    }
//}
