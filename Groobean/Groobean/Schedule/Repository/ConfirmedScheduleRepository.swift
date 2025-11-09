//
//  ConfirmedScheduleRepository.swift
//  Groobean
//
//  Created by kaeun on 10/19/25.
//
//Firestore 리스너 관리

import Foundation
import FirebaseFirestore

// MARK: - 확정일정 저장소 프로토콜 (테스트/모킹 주입용)
protocol ConfirmedScheduleRepositoryType {
    func startListeningConfirmedSchedules(
        groupId: String,
        onChange: @escaping ([ConfirmedScheduleModel]) -> Void,
        onError: @escaping (Error) -> Void
    )
    func stopListening()
    func createConfirmedDirect(
        groupId: String,
        title: String,
        description: String,
        finalDate: Date,
        finalEndDate: Date?,
        icon: ScheduleIcon?,
        createdByUid: String

    ) async throws
    func deleteConfirmed(documentId: String, groupId: String) async throws

    // 확정일정 업데이트 (제목/설명/시간/아이콘)
    func updateConfirmed(
        groupId: String,
        documentId: String,
        title: String,
        description: String?,
        finalDate: Date,
        finalEndDate: Date?,
        icon: ScheduleIcon?
    ) async throws

    // 한국어: 조율 → 확정 이동 (권한/정리/알림 포함)
    func moveFromPending(payload: ConfirmedSchedulePayload) async throws
}

final class ConfirmedScheduleRepository: ConfirmedScheduleRepositoryType {
    static let shared = ConfirmedScheduleRepository()
    private let db: Firestore
    private init(db: Firestore = Firestore.firestore()) {
        self.db = db
    }

    private var listener: ListenerRegistration?

    // 현재 그룹의 확정일정 컬렉션을 실시간 리스닝 시작
    func startListeningConfirmedSchedules(
        groupId: String,
        onChange: @escaping ([ConfirmedScheduleModel]) -> Void,
        onError: @escaping (Error) -> Void
    ) {
        let gid = groupId.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !gid.isEmpty else {
            listener?.remove()
            listener = nil
            onChange([]) // 그룹 ID가 없으면 리스너를 시작하지 않음
            return
        }
        stopListening()

        // Required Firestore index: collection "confirmedSchedules" with field "finalDate" (type: timestamp) ascending
        // /groups/{groupId}/confirmedSchedules 경로에서 finalDate 기준 정렬
        let ref = db
            .collection("groups").document(gid)
            .collection("confirmedSchedules")
            .order(by: "finalDate", descending: false)


        listener = ref.addSnapshotListener { snapshot, error in
            if let error = error {
                onError(error)
                return
            }
            guard let docs = snapshot?.documents else {
                onChange([])
                return
            }

            // 스냅샷을 모델 배열로 변환
            let items = docs.compactMap { ConfirmedScheduleModel.fromSnapshot($0) }

            onChange(items)
        }
    }

    // 리스너 해제
    func stopListening() {
        listener?.remove()
        listener = nil
    }
    
    // MARK: - 바로확정 생성

    func createConfirmedDirect(
        groupId: String,
        title: String,
        description: String,
        finalDate: Date,
        finalEndDate: Date? = nil,
        icon: ScheduleIcon? = nil,
        createdByUid: String

    ) async throws {
        let db = self.db
        
        let gid = groupId.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !gid.isEmpty else {
            throw NSError(domain: "ConfirmedScheduleRepository", code: 400, userInfo: [
                NSLocalizedDescriptionKey: "groupId가 비어 있습니다."
            ])
        }
        
        // 주입된 생성자 UID로 권한 및 작성자 저장을 일관 처리
        let actorUid = createdByUid
        let groupDataForAuth = await GroupManager.shared.loadGroupData(for: gid)
        let isAdmin = (groupDataForAuth?.ownerId == actorUid)
        let isMember = groupDataForAuth?.members[actorUid] != nil
        guard isAdmin || isMember else {
            throw NSError(domain: "ConfirmedScheduleRepository", code: 403, userInfo: [
                NSLocalizedDescriptionKey: "확정 생성 권한이 없습니다. 그룹 멤버만 생성할 수 있습니다."
            ])
        }
        
        let ref = db.collection("groups")
            .document(gid)
            .collection("confirmedSchedules")
            .document()                  // 새 문서 ID 생성
        let docId = ref.documentID

        var payload: [String: Any] = [
            "id": docId,
            "groupId": gid,
            "title": title,
            "description": description,
            "finalDate": Timestamp(date: finalDate),
            "status": "confirmed",
            "createdAt": FieldValue.serverTimestamp(),
            "updatedAt": FieldValue.serverTimestamp()
        ]
        // 생성자 uid 저장 (바로 확정의 경우 주입된 UID 사용)
        payload["createdByUid"] = actorUid
        
        if let end = finalEndDate {
            payload["finalEndDate"] = Timestamp(date: end)
        }
        if let icon { payload["iconRaw"] = icon.rawValue }

        try await ref.setData(payload, merge: false)
        
        // ✨ 일정 확정 알림 발송
        Task {
            do {
                // 주입된 UID 사용
                let userId = actorUid
                if userId.isEmpty {
                    print("⚠️ 생성자 UID 없음 - 알림 발송 생략")
                    return
                }

                // 표시 이름 가져오기 (별명 우선, 없으면 본명)
                let displayName = await ConfirmedScheduleRepository.shared.getDisplayName(userId: userId, groupId: gid)

                // 그룹명 가져오기
                let groupData = await GroupManager.shared.loadGroupData(for: gid)
                let groupName = groupData?.name ?? "그룹"

                _ = try await NotificationAPI.shared.sendScheduleConfirmationNotification(
                    scheduleId: docId,
                    scheduleTitle: title,
                    confirmerName: displayName,
                    groupId: gid,
                    groupName: groupName
                )
                print("✅ 바로 확정 알림 발송 성공: \(title)")
            } catch {
                print("❌ 바로 확정 알림 발송 실패: \(error)")
            }
        }

    }
    
    
    // MARK: - 일정확정 알림에서 사용 : 표시 이름 가져오기 (별명 우선, 없으면 본명)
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
    
    // MARK: - 확정일정 삭제
    // 확정 일정 삭제 (뷰모델에서 Firestore 직접 접근하지 않도록 저장소로 위임)
    func deleteConfirmed(documentId: String, groupId: String) async throws {
        // 필수 파라미터 검증
        guard !documentId.isEmpty, !groupId.isEmpty else {
            throw NSError(
                domain: "ConfirmedScheduleRepository",
                code: 400,
                userInfo: [NSLocalizedDescriptionKey: "groupId/documentId 비어 있음"]
            )
        }

        let db = self.db

        // 현재 사용자 uid
        let currentUid = AuthManager.shared.currentUser?.uid ?? ""
        guard !currentUid.isEmpty else {
            throw NSError(
                domain: "ConfirmedScheduleRepository",
                code: 401,
                userInfo: [NSLocalizedDescriptionKey: "로그인이 필요합니다."]
            )
        }

        // 그룹 정보 로드 → 관리자(owner) 여부 판정
        let groupDoc = try await db.collection("groups").document(groupId).getDocument()
        let ownerId = groupDoc.data()? ["ownerId"] as? String
        let isAdmin = (ownerId == currentUid)

        // 삭제 대상 확정 문서 로드 → 생성자(createdByUid) 확인
        let confirmedRef = db.collection("groups")
            .document(groupId)
            .collection("confirmedSchedules")
            .document(documentId)
        let confirmedSnap = try await confirmedRef.getDocument()
        guard confirmedSnap.exists else {
            throw NSError(
                domain: "ConfirmedScheduleRepository",
                code: 404,
                userInfo: [NSLocalizedDescriptionKey: "확정 일정 문서가 존재하지 않습니다."]
            )
        }
        let createdByUid = confirmedSnap.data()? ["createdByUid"] as? String ?? ""

        // 권한 가드: 관리자이거나 생성자만 삭제 가능
        guard isAdmin || (!createdByUid.isEmpty && createdByUid == currentUid) else {
            throw NSError(
                domain: "ConfirmedScheduleRepository",
                code: 403,
                userInfo: [NSLocalizedDescriptionKey: "삭제 권한이 없습니다. 관리자 또는 생성자만 삭제할 수 있습니다."]
            )
        }

        // 삭제 실행
        try await confirmedRef.delete()
    }

    // MARK: - 확정일정 업데이트
    /// 확정 일정의 제목/설명/시간/아이콘을 수정합니다.
    /// 권한: 그룹 오너(owner) 또는 문서 생성자(createdByUid)만 허용
    func updateConfirmed(
        groupId: String,
        documentId: String,
        title: String,
        description: String?,
        finalDate: Date,
        finalEndDate: Date?,
        icon: ScheduleIcon?
    ) async throws {
        // 필수 파라미터 검증
        let gid = groupId.trimmingCharacters(in: .whitespacesAndNewlines)
        let did = documentId.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !gid.isEmpty, !did.isEmpty else {
            throw NSError(
                domain: "ConfirmedScheduleRepository",
                code: 400,
                userInfo: [NSLocalizedDescriptionKey: "groupId/documentId 비어 있음"]
            )
        }

        // 현재 사용자 uid
        let currentUid = AuthManager.shared.currentUser?.uid ?? ""
        guard !currentUid.isEmpty else {
            throw NSError(
                domain: "ConfirmedScheduleRepository",
                code: 401,
                userInfo: [NSLocalizedDescriptionKey: "로그인이 필요합니다."]
            )
        }

        // 대상 문서 참조 및 로드
        let confirmedRef = db.collection("groups").document(gid)
            .collection("confirmedSchedules").document(did)
        let snap = try await confirmedRef.getDocument()
        guard snap.exists, let data = snap.data() else {
            throw NSError(
                domain: "ConfirmedScheduleRepository",
                code: 404,
                userInfo: [NSLocalizedDescriptionKey: "확정 일정 문서가 존재하지 않습니다."]
            )
        }

        // 권한 가드: 그룹 오너 또는 생성자
        let groupDoc = try await db.collection("groups").document(gid).getDocument()
        let ownerId = groupDoc.data()? ["ownerId"] as? String
        let isAdmin = (ownerId == currentUid)
        let createdByUid = (data["createdByUid"] as? String) ?? ""
        guard isAdmin || (!createdByUid.isEmpty && createdByUid == currentUid) else {
            throw NSError(
                domain: "ConfirmedScheduleRepository",
                code: 403,
                userInfo: [NSLocalizedDescriptionKey: "수정 권한이 없습니다. 관리자 또는 일정 작성자만 수정할 수 있습니다."]
            )
        }

        // 업데이트 페이로드 구성
        var update: [String: Any] = [
            "title": title,
            "finalDate": Timestamp(date: finalDate),
            "updatedAt": FieldValue.serverTimestamp()
        ]
        // 설명: nil이면 필드 삭제, 값 있으면 저장
        if let desc = description, !desc.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            update["description"] = desc
        } else {
            update["description"] = FieldValue.delete()
        }
        // 종료시간: nil이면 필드 삭제
        if let end = finalEndDate {
            update["finalEndDate"] = Timestamp(date: end)
        } else {
            update["finalEndDate"] = FieldValue.delete()
        }
        // 아이콘: nil이면 필드 삭제, 있으면 rawValue 저장
        if let icon = icon {
            update["iconRaw"] = icon.rawValue
        } else {
            update["iconRaw"] = FieldValue.delete()
        }

        // 실제 업데이트 수행 (merge)
        try await confirmedRef.setData(update, merge: true)
    }
    
    
    // MARK: - 조율 → 확정 이동 메서드
    func moveFromPending(payload: ConfirmedSchedulePayload) async throws {
        // 안전 가드: 사용자가 확정 버튼을 눌러 보낸 페이로드만 처리
        guard payload.confirmFlag == true else {
            print("⛔️ movePendingToConfirmed skipped: confirmFlag is false or missing")
            return
        }
        let groupId = payload.groupId
        let pendingId = payload.documentId

        let gid = groupId.trimmingCharacters(in: .whitespacesAndNewlines)
        let pid = pendingId.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !gid.isEmpty, !pid.isEmpty else {
            throw NSError(domain: "ConfirmedScheduleRepository", code: 400, userInfo: [
                NSLocalizedDescriptionKey: "groupId/documentId가 비어 있습니다."
            ])
        }

        // 1️⃣ 조율 일정 문서를 읽기
        let pendingRef = db.collection("groups")
            .document(gid)
            .collection("pendingSchedules")
            .document(pid)

        guard let pendingData = try await pendingRef.getDocument().data() else {
            throw NSError(domain: "ConfirmedScheduleRepository", code: 404, userInfo: [
                NSLocalizedDescriptionKey: "조율 일정 문서가 존재하지 않음"
            ])
        }

        // 권한 가드: 관리자 또는 생성자만 확정 가능
        // 현재 로그인한 사용자 uid
        let currentUid = AuthManager.shared.currentUser?.uid ?? ""
        // 그룹 정보 로드로 관리자(owner) 여부 판정
        let groupDataForAuth = await GroupManager.shared.loadGroupData(for: gid)
        let isAdmin = (groupDataForAuth?.ownerId == currentUid)
        // 조율일정 생성자 uid (기존 문서에 없을 수 있어 옵셔널 처리)
        let createdByUid = (pendingData["createdByUid"] as? String) ?? ""

        // 관리자이거나 생성자인 경우만 진행
        guard isAdmin || (!createdByUid.isEmpty && createdByUid == currentUid) else {
            throw NSError(domain: "ConfirmedScheduleRepository", code: 403, userInfo: [
                NSLocalizedDescriptionKey: "확정 권한이 없습니다. 관리자 또는 생성자만 확정할 수 있습니다."
            ])
        }

        // 2️⃣ 읽은 데이터를 확정 일정 컬렉션으로 복사(확정 전용 필드 보강 + 조율 전용 필드 정리)
        var confirmedPayload = pendingData // 기존 조율 데이터 복사

        confirmedPayload["id"] = pid
        confirmedPayload["groupId"] = gid
        confirmedPayload["title"] = payload.title
        confirmedPayload["description"] = payload.content
        confirmedPayload["finalDate"] = Timestamp(date: payload.finalDate)

        // 생성자 uid를 확정 문서에도 보존 (없다면 현재 사용자로 대체)
        confirmedPayload["createdByUid"] = createdByUid.isEmpty ? currentUid : createdByUid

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
            .document(gid)
            .collection("confirmedSchedules")
            .document(pid)

        try await confirmedRef.setData(confirmedPayload, merge: true)

        // 확정 성공 후: 투표 데이터 정리 (C안 평탄화 + 집계 + 레거시 보조)
        do {
            let groupDoc = db.collection("groups").document(gid)

            // 1) /groups/{groupId}/voteEntries (where scheduleId == pendingId) 일괄 삭제
            try await PendingScheduleRepository.shared.deleteVoteEntriesBySchedule(groupId: gid, scheduleId: pid)

            // 2) 평탄화된 경로 삭제: /groups/{groupId}/voteAggregates/{scheduleId}_{dayKey} 전체 삭제
            // 이유: dates 서브컬렉션을 제거하고 문서ID를 {scheduleId}_{dayKey}로 평탄화했으므로,
            //       {pendingId}_ 프리픽스를 가진 문서들을 범위 쿼리로 일괄 삭제
            let aggCol = groupDoc.collection("voteAggregates")
            let prefix = pid + "_"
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
            try await PendingScheduleRepository.shared.deleteCollectionFlat(legacyVotes)
            try await PendingScheduleRepository.shared.deleteCollectionFlat(legacyVoteAgg)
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
                let displayName = await self.getDisplayName(userId: userId, groupId: gid)

                // 그룹명 가져오기
                let groupData = await GroupManager.shared.loadGroupData(for: gid)
                let groupName = groupData?.name ?? "그룹"

                _ = try await NotificationAPI.shared.sendScheduleConfirmationNotification(
                    scheduleId: pid,
                    scheduleTitle: payload.title,
                    confirmerName: displayName,
                    groupId: gid,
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
}
