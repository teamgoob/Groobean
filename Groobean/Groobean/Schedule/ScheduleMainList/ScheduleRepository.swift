//
//  ScheduleRepository.swift
//  Groobean
//
//  Created by kaeun on 10/20/25.
//

import Foundation

import FirebaseFirestore

// MARK: - 일정 확정 노티 이름/페이로드 (전역 단일 정의)
// 여러 파일에서 중복 선언되어 'Invalid redeclaration' 오류가 나지 않도록 여기서만 정의함
extension Notification.Name {
    /// 사용자가 일정 확정을 완료했을 때 포스트되는 노티
    static let didConfirmSchedule = Notification.Name("didConfirmSchedule")
}

/// 일정 확정 시 상위로 전달할 페이로드 (전역 단일 정의)
struct ConfirmedSchedulePayload {
    // Firestore 경로/후속 처리에 필요한 식별자
    let groupId: String          // /groups/{groupId}
    let documentId: String       // 조율 문서 ID
    
    // 확정 본문
    let title: String            // 확정 제목
    let finalDate: Date          // 확정된 날짜+시간
    let content: String          // 확정 메모/내용
    let icon: ScheduleIcon?      // 일정 성격 아이콘(옵셔널)
    
    // 후속 분기용 플래그 (예: 확정 후 조율 문서 삭제 여부 등)
    let confirmFlag: Bool
    
    // 명시적 이니셜라이저(필요 필드만 받도록 유지)
    init(
        groupId: String,
        documentId: String,
        title: String,
        finalDate: Date,
        content: String,
        icon: ScheduleIcon?,
        confirmFlag: Bool = false
    ) {
        self.groupId = groupId
        self.documentId = documentId
        self.title = title
        self.finalDate = finalDate
        self.content = content
        self.icon = icon
        self.confirmFlag = confirmFlag
    }
}

final class ScheduleRepository {
    static let shared = ScheduleRepository()
    private init() {}

    private let db = Firestore.firestore()

    // MARK: - 공통 컬렉션 식별자 (조율/확정 공통 처리용)
    enum ScheduleCollection {
        case pending     // 조율일정
        case confirmed   // 확정일정

        // Firestore 컬렉션명 매핑
        var collectionName: String {
            switch self {
            case .pending:   return "pendingSchedules"
            case .confirmed: return "confirmedSchedules"
            }
        }
    }

    
    // MARK: - 조율일정 추가 메서드 (작성 즉시 Firestore 업로드)
    /// 조율 일정 생성: /groups/{groupId}/pendingSchedules/{docId}
    func createPendingSchedule(
        groupId: String,
        title: String,
        description: String,
        expectedDates: [Date],
        voteStartDate: Date,
        voteEndDate: Date,
        tabRaw: String,
        styleRaw: String
    ) async throws -> String {
        // Firestore 업로드 로직 (그룹 컬렉션 + 루트 schedules 동시 저장)
        // 동일한 scheduleId를 두 경로에서 공유하기 위해 /schedules 문서 ID를 먼저 생성
        let rootDoc = db.collection("groups")
            .document(groupId)
            .collection("pendingSchedules")
            .document()
        
        let docId = rootDoc.documentID
        
        // 서버 시간 사용(클라이언트 시간과 편차 방지)
        let nowServer = FieldValue.serverTimestamp()

        // 공통 페이로드 (그룹 리스트에 필요한 필드 중심)
        //업로드 데이터
        let groupPayload: [String: Any] = [
            "id": docId,
            "groupId": groupId,                          // 그룹 식별자(쿼리 편의)
            "title": title,                            // 제목
            "description": description,                  // 설명(빈 문자열 허용)
            "expectedDates": expectedDates.map { Timestamp(date: $0) },
            "voteStartDate": Timestamp(date: voteStartDate),
            "voteEndDate": Timestamp(date: voteEndDate),
            // 열거형은 rawValue로 저장
            "tabRaw": tabRaw,
            "styleRaw": styleRaw,
            "createdAt": nowServer,                      // 생성 시각(서버 기준)
            "updatedAt": nowServer                       // 수정 시각(서버 기준)
        ]

        try await rootDoc.setData(groupPayload, merge: false)
        
        return docId
    }

    // MARK: - 조율일정(pendingSchedules)을 Firestore에서 삭제 + 관련 투표 데이터 정리
    func deleteSchedule(_ schedule: PendingScheduleModel, groupId: String) async {
        await deletePendingById(groupId: groupId, documentId: schedule.documentId)
    }

    /// 조율일정 삭제(문서 ID 기반) + 투표 데이터 정리
    fileprivate func deletePendingById(groupId: String, documentId: String) async {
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
            let db = Firestore.firestore()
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

            // 2) 집계 경로 삭제
            // 경로: /groups/{groupId}/voteAggregates/{scheduleId}/dates/{dayKey}
            do {
                let voteAggRoot = groupDoc.collection("voteAggregates").document(documentId)
                try await deleteSubcollectionDates(rootDoc: voteAggRoot)
                print("🧹 voteAggregates 정리 완료: \(voteAggRoot.path)")
            } catch {
                print("⚠️ voteAggregates 정리 실패(무시 가능): \(error)")
            }

            // 3) (보조) 레거시 중첩 스키마 경로 삭제
            // 경로: /groups/{groupId}/pendingSchedules/{scheduleId}/votes, voteAggregates
            do {
                try await deleteCollectionFlat(pendingDoc.collection("votes"))
                try await deleteCollectionFlat(pendingDoc.collection("voteAggregates"))
                print("🧹 레거시 votes/voteAggregates 정리 완료: \(pendingDoc.path)")
            } catch {
                print("⚠️ 레거시 votes/voteAggregates 정리 실패(무시 가능): \(error)")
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
    
    // MARK: - 조율 → 확정 이동 메서드
    func movePendingToConfirmed(payload: ConfirmedSchedulePayload) async throws {
        // 안전 가드: 사용자가 확정 버튼을 눌러 보낸 페이로드만 처리
        guard payload.confirmFlag == true else {
            print("⛔️ movePendingToConfirmed skipped: confirmFlag is false or missing")
            return
        }
        let groupId = payload.groupId
        let pendingId = payload.documentId

        // 1️⃣ 조율 일정 문서를 읽기
        let pendingRef = db.collection("groups")
            .document(groupId)
            .collection("pendingSchedules")
            .document(pendingId)

        guard let pendingData = try await pendingRef.getDocument().data() else {
            throw NSError(domain: "ScheduleRepository", code: 404, userInfo: [
                NSLocalizedDescriptionKey: "조율 일정 문서가 존재하지 않음"
            ])
        }

        // 2️⃣ 읽은 데이터를 확정 일정 컬렉션으로 복사(확정 전용 필드 보강 + 조율 전용 필드 정리)
        var confirmedPayload = pendingData // 기존 조율 데이터 복사

        confirmedPayload["id"] = pendingId
        confirmedPayload["groupId"] = groupId
        confirmedPayload["title"] = payload.title
        confirmedPayload["description"] = payload.content
        confirmedPayload["finalDate"] = Timestamp(date: payload.finalDate)

        // 아이콘이 있으면 Firestore에 iconRaw로 저장
        if let icon = payload.icon {
            confirmedPayload["iconRaw"] = icon.rawValue
        }

        confirmedPayload["status"] = "confirmed"
        confirmedPayload["updatedAt"] = FieldValue.serverTimestamp()

        // 조율 전용 필드 삭제
        confirmedPayload["expectedDates"] = FieldValue.delete()
        confirmedPayload["voteStartDate"] = FieldValue.delete()
        confirmedPayload["voteEndDate"] = FieldValue.delete()
        confirmedPayload["tabRaw"] = FieldValue.delete()
        confirmedPayload["styleRaw"] = FieldValue.delete()
        confirmedPayload["voteAggregates"] = FieldValue.delete()

        let confirmedRef = db.collection("groups")
            .document(groupId)
            .collection("confirmedSchedules")
            .document(pendingId)

        try await confirmedRef.setData(confirmedPayload, merge: true)

        // 확정 성공 후: 투표 데이터 정리 (C안 평탄화 + 집계 + 레거시 보조)
        do {
            let groupDoc = db.collection("groups").document(groupId)

            // 1) /groups/{groupId}/voteEntries (where scheduleId == pendingId) 일괄 삭제
            try await deleteVoteEntriesBySchedule(groupId: groupId, scheduleId: pendingId)

            // 2) /groups/{groupId}/voteAggregates/{pendingId}/dates/{dayKey} 전체 삭제
            let voteAggDoc = groupDoc.collection("voteAggregates").document(pendingId)
            try await deleteSubcollectionDates(rootDoc: voteAggDoc)

            // 3) (보조) 레거시 스키마 정리
            let legacyVotes = pendingRef.collection("votes")
            let legacyVoteAgg = pendingRef.collection("voteAggregates")
            try await deleteCollectionFlat(legacyVotes)
            try await deleteCollectionFlat(legacyVoteAgg)
        } catch {
            print("⚠️ 투표 데이터 정리 실패(무시 가능): \(error)")
        }

        // ✨ 일정 확정 알림 발송
        Task {
            do {
                // 현재 사용자 ID 가져오기
                guard let userId = AuthManager.shared.currentUser?.uid else {
                    print("⚠️ 사용자 ID 없음 - 알림 발송 생략")
                    return
                }

                // 표시 이름 가져오기 (별명 우선, 없으면 본명)
                let displayName = await self.getDisplayName(userId: userId, groupId: groupId)

                // 그룹명 가져오기
                let groupData = await GroupManager.shared.loadGroupData(for: groupId)
                let groupName = groupData?.name ?? "그룹"

                _ = try await NotificationAPI.shared.sendScheduleConfirmationNotification(
                    scheduleId: pendingId,
                    scheduleTitle: payload.title,
                    confirmerName: displayName,
                    groupId: groupId,
                    groupName: groupName
                )
                print("✅ 일정 확정 알림 발송 성공: \(payload.title)")
            } catch {
                print("❌ 일정 확정 알림 발송 실패: \(error)")
            }
        }

        // 3️⃣ 기존 조율 일정 문서 삭제
        try await pendingRef.delete()

    }
    
    // MARK: - 바로 확정 생성 (조율 없이 확정 일정 직접 추가)
    func createConfirmedDirect(
        groupId: String,
        title: String,
        description: String,
        finalDate: Date,
        finalEndDate: Date? = nil,
        icon: ScheduleIcon? = nil
    ) async throws {
        let db = Firestore.firestore()
        let ref = db.collection("groups")
            .document(groupId)
            .collection("confirmedSchedules")
            .document() // 새 문서 ID 생성

        let docId = ref.documentID
        var payload: [String: Any] = [
            "id": docId,
            "groupId": groupId,
            "title": title,
            "description": description,
            "finalDate": Timestamp(date: finalDate),
            "status": "confirmed",
            "createdAt": FieldValue.serverTimestamp(),
            "updatedAt": FieldValue.serverTimestamp()
        ]

        if let end = finalEndDate {
            payload["finalEndDate"] = Timestamp(date: end)
        }
        if let icon {
            payload["iconRaw"] = icon.rawValue
        }

        try await ref.setData(payload, merge: false)

        // ✨ 일정 확정 알림 발송
        Task {
            do {
                // 현재 사용자 ID 가져오기
                guard let userId = AuthManager.shared.currentUser?.uid else {
                    print("⚠️ 사용자 ID 없음 - 알림 발송 생략")
                    return
                }

                // 표시 이름 가져오기 (별명 우선, 없으면 본명)
                let displayName = await self.getDisplayName(userId: userId, groupId: groupId)

                // 그룹명 가져오기
                let groupData = await GroupManager.shared.loadGroupData(for: groupId)
                let groupName = groupData?.name ?? "그룹"

                _ = try await NotificationAPI.shared.sendScheduleConfirmationNotification(
                    scheduleId: docId,
                    scheduleTitle: title,
                    confirmerName: displayName,
                    groupId: groupId,
                    groupName: groupName
                )
                print("✅ 바로 확정 알림 발송 성공: \(title)")
            } catch {
                print("❌ 바로 확정 알림 발송 실패: \(error)")
            }
        }

        print("✅ [createConfirmedDirect] /groups/\(groupId)/confirmedSchedules/\(docId) 문서 생성 완료")
    }
    
    
}

// MARK: - 표시 이름 가져오기 (별명 우선, 없으면 본명)
extension ScheduleRepository {
    /// 그룹 내 사용자의 표시 이름 가져오기 (별명 우선, 없으면 본명)
    /// - Parameters:
    ///   - userId: 사용자 ID
    ///   - groupId: 그룹 ID
    /// - Returns: 별명 또는 본명, 실패 시 "사용자"
    func getDisplayName(userId: String, groupId: String) async -> String {
        do {
            // 1. 사용자 본명 가져오기 (기본값)
            let userDoc = try await db.collection("users")
                .document(userId)
                .getDocument()

            guard let userData = try? userDoc.data(as: UserData.self) else {
                return "사용자"
            }

            var displayName = userData.name  // 기본값: 본명

            // 2. 그룹 별명 가져오기
            let groupDoc = try await db.collection("groups")
                .document(groupId)
                .getDocument()

            if let groupData = try? groupDoc.data(as: GroupData.self),
               let nickname = groupData.members[userId] {
                displayName = nickname  // 별명이 있으면 별명 사용
            }

            return displayName

        } catch {
            print("❌ 표시 이름 가져오기 실패: \(error)")
            return "사용자"
        }
    }
}

// MARK: - C안 평탄화 스키마 - voteEntries 일괄 삭제
extension ScheduleRepository {
    // 한국어 주석: C안 평탄화 스키마 - 특정 scheduleId의 표 엔트리를 일괄 삭제
    fileprivate func deleteVoteEntriesBySchedule(groupId: String, scheduleId: String, batchSize: Int = 300) async throws {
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
    fileprivate func deleteCollectionFlat(_ collection: CollectionReference, batchSize: Int = 200) async throws {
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
    fileprivate func deleteSubcollectionDates(rootDoc: DocumentReference, batchSize: Int = 200) async throws {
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
        // 루트 문서도 비워주고 싶다면 주석 해제:
         try? await rootDoc.delete()
    }

    // /{rootDoc}/dates/{dayKey}/members/{uid} (2단계) 구조를 전부 비우는 도우미
    // /{rootDoc}/dates/{dayKey}/members/{uid} (2단계) 구조를 완전 재귀적으로 삭제
    
    fileprivate func deleteSubtreeDatesMembers(rootDoc: DocumentReference, batchSize: Int = 200) async throws {
        let datesCol = rootDoc.collection("dates")
        let dateDocs = try await datesCol.getDocuments().documents
        
        for dateDoc in dateDocs {
//            // 1) members 전체 삭제
//            try await deleteCollectionFlat(dateDoc.reference.collection("members"), batchSize: batchSize)
            
            let membersCol = dateDoc.reference.collection("members")

            // 1️⃣ members 컬렉션의 모든 문서 삭제
            while true {
                let memberSnap = try await membersCol.limit(to: batchSize).getDocuments()
                if memberSnap.isEmpty { break }
                let batch = db.batch()
                for memberDoc in memberSnap.documents {
                    batch.deleteDocument(memberDoc.reference)
                }
                try await batch.commit()
            }
            
            // 2) date 문서 삭제
            try await dateDoc.reference.delete()
        }
//        // 3️⃣ dates 컬렉션 메타데이터도 완전히 제거 (빈 상태 남지 않도록)
//        try await deleteCollectionFlat(datesCol, batchSize: batchSize)
        
        // 3️⃣ dates 컬렉션도 완전히 비우기
        while true {
            let snap = try await datesCol.limit(to: batchSize).getDocuments()
            if snap.isEmpty { break }
            let batch = db.batch()
            for doc in snap.documents {
                batch.deleteDocument(doc.reference)
            }
            try await batch.commit()
        }

        // 4️⃣ 약간의 대기 (Firestore 내부 커밋 동기화 대기)
        try await Task.sleep(nanoseconds: 500_000_000) // 0.5초

        // 5️⃣ 루트 문서(votes/{scheduleId}) 삭제
        do {
            try await rootDoc.delete()
            print("🧹 루트 문서 삭제 성공: \(rootDoc.path)")
        } catch {
            print("⚠️ 루트 문서 삭제 실패: \(error.localizedDescription)")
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
    /// 그룹 내에서 pending/confirmed 어디에도 존재하지 않는 scheduleId의 votes / voteAggregates를 정리
    fileprivate func cleanupOrphanVotesAndAggregates(groupId: String, batchSize: Int = 100) async {
        let groupDoc = db.collection("groups").document(groupId)
        let votesCol = groupDoc.collection("votes")
        let voteAggCol = groupDoc.collection("voteAggregates")

        do {
            // 1) votes 루트 문서들을 전수 스캔 (배치 페이징)
            var lastSnapshot: QueryDocumentSnapshot? = nil
            while true {
                var query: Query = votesCol.limit(to: batchSize)
                if let last = lastSnapshot { query = query.start(afterDocument: last) }
                let snap = try await query.getDocuments()
                if snap.isEmpty { break }

                for doc in snap.documents {
                    let scheduleId = doc.documentID

                    // 해당 스케줄이 pending/confirmed 어디에도 없다면 고아로 간주
                    async let pending = groupDoc.collection("pendingSchedules").document(scheduleId).getDocument()
                    async let confirmed = groupDoc.collection("confirmedSchedules").document(scheduleId).getDocument()
                    let (pDoc, cDoc) = try await (pending, confirmed)

                    let isPendingExists = pDoc.exists
                    let isConfirmedExists = cDoc.exists

                    if !isPendingExists && !isConfirmedExists {
                        // 🧹 고아 votes 정리
                        do {
                            try await deleteSubtreeDatesMembers(rootDoc: doc.reference)
                            print("🧹 고아 votes 정리 완료: \(doc.reference.path)")
                        } catch {
                            print("⚠️ 고아 votes 정리 실패: \(error.localizedDescription)")
                        }

                        // 🧹 고아 voteAggregates 정리 (동일 scheduleId)
                        let aggRoot = voteAggCol.document(scheduleId)
                        do {
                            try await deleteSubcollectionDates(rootDoc: aggRoot)
                            print("🧹 고아 voteAggregates 정리 완료: \(aggRoot.path)")
                        } catch {
                            print("⚠️ 고아 voteAggregates 정리 실패: \(error.localizedDescription)")
                        }
                    }
                }

                lastSnapshot = snap.documents.last
                if snap.count < batchSize { break }
            }
        } catch {
            print("⚠️ 고아 데이터 정리 스윕 실패: \(error.localizedDescription)")
        }
    }
}

// MARK: - 일정 삭제(통합 API)
extension ScheduleRepository {
    @MainActor
    func delete(groupId: String, documentId: String, in collection: ScheduleCollection) async {
        guard !groupId.isEmpty, !documentId.isEmpty else {
            print("[ScheduleRepository] ❌ delete: groupId/documentId 비어 있음 (groupId: \(groupId), doc: \(documentId))")
            return
        }
        switch collection {
        case .pending:
            // 조율일정 삭제는 투표/집계 정리까지 포함
            await deletePendingById(groupId: groupId, documentId: documentId)
        case .confirmed:
            do {
                let db = Firestore.firestore()
                try await db
                    .collection("groups").document(groupId)
                    .collection(collection.collectionName)
                    .document(documentId)
                    .delete()
                print("[ScheduleRepository] ✅ delete: /groups/\(groupId)/\(collection.collectionName)/\(documentId)")
            } catch {
                print("[ScheduleRepository] ❌ delete 실패: \(error)")
            }
        }
    }
}
