//
//  ScheduleRepository.swift
//  Groobean
//
//  Created by kaeun on 10/20/25.
//

import Foundation
import FirebaseFirestore



final class ScheduleRepository {
    // 싱글톤은 유지하되, 테스트/모킹을 위해 생성자 주입도 허용
    static let shared = ScheduleRepository()

    // Firestore 인스턴스를 주입 가능하게 변경
    private let db: Firestore

    // 왜: 단위 테스트에서 모킹 Firestore 또는 에뮬레이터를 주입하기 위함
    init(db: Firestore = Firestore.firestore()) {
        self.db = db
    }
    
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

            // 2) 평탄화된 경로 삭제: /groups/{groupId}/voteAggregates/{scheduleId}_{dayKey} 전체 삭제
            // 이유: dates 서브컬렉션을 제거하고 문서ID를 {scheduleId}_{dayKey}로 평탄화했으므로,
            //       {pendingId}_ 프리픽스를 가진 문서들을 범위 쿼리로 일괄 삭제
            let aggCol = groupDoc.collection("voteAggregates")
            let prefix = pendingId + "_"
            let upperBound = prefix + "\u{F7FF}" // Firestore 범위 쿼리용 상한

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
            }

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

// MARK: - 저장소 프로토콜 (테스트/모킹 주입용)
// 왜: ViewModel이 프로토콜 타입에만 의존하면, 단위 테스트에서 모킹 저장소를 쉽게 교체할 수 있음
protocol ScheduleRepositoryType {
    // 조율 일정 생성
    func createPendingSchedule(
        groupId: String,
        title: String,
        description: String,
        expectedDates: [Date],
        voteStartDate: Date,
        voteEndDate: Date,
        tabRaw: String,
        styleRaw: String
    ) async throws -> String

    // 조율 일정 삭제 (모델 기반)
    func deleteSchedule(_ schedule: PendingScheduleModel, groupId: String) async

    // 조율 → 확정 이동
    func movePendingToConfirmed(payload: ConfirmedSchedulePayload) async throws

    // 바로 확정 생성
    func createConfirmedDirect(
        groupId: String,
        title: String,
        description: String,
        finalDate: Date,
        finalEndDate: Date?,
        icon: ScheduleIcon?
    ) async throws

    // 일정 삭제(통합 API)
    func delete(groupId: String, documentId: String, in collection: ScheduleRepository.ScheduleCollection) async
}

// MARK: - 프로토콜 적합 선언
extension ScheduleRepository: ScheduleRepositoryType {}
