//
//  PendingScheduleRepository.swift
//  Groobean
//
//  Created by kaeun on 11/7/25.
//

import Foundation
import FirebaseFirestore

enum PendingRepoError: Error {
    case emptyGroupId
    case emptyDocumentId
}

protocol PendingScheduleRepositoryType {
    func createPendingSchedule(
        groupId: String,
        title: String,
        description: String,
        expectedDates: [Date],
        voteStartDate: Date,
        voteEndDate: Date,
        tabRaw: String,
        styleRaw: String,
        createdByUid: String
    ) async throws -> String
    
    // 조율일정 삭제(문서 ID 기반) + 투표 데이터 정리
    func deletePendingById(groupId: String, documentId: String) async
    
    // 조율일정 단건 조회 (서버 최신값)
    func fetchPendingById(groupId: String, documentId: String) async throws -> PendingScheduleModel?
}

final class PendingScheduleRepository: PendingScheduleRepositoryType {
    static let shared = PendingScheduleRepository()
    private let db: Firestore

    // MARK: - Snapshot → Model 매핑 유틸
    /// 단건 문서 스냅샷을 PendingScheduleModel로 복원하면서 Firestore documentID를 주입
    private func mapPending(from snap: DocumentSnapshot) throws -> PendingScheduleModel {
        // 페이로드 디코드 (documentId는 ""로 들어있음)
        let decoded = try snap.data(as: PendingScheduleModel.self)
        // 스냅샷의 실제 documentID를 주입해 비옵셔널 보장
        return PendingScheduleModel(
            documentId: snap.documentID,
            icon: decoded.icon,
            title: decoded.title,
            subtitle: decoded.subtitle,
            createdByUid: decoded.createdByUid,
            tabRaw: decoded.tabRaw,
            style: decoded.style,
            expectedDates: decoded.expectedDates,
            voteStartDate: decoded.voteStartDate,
            voteEndDate: decoded.voteEndDate,
            description: decoded.description
        )
    }

    /// 쿼리 문서 스냅샷 버전 (목록 디코딩 시 사용)
    private func mapPending(from qdoc: QueryDocumentSnapshot) throws -> PendingScheduleModel {
        let decoded = try qdoc.data(as: PendingScheduleModel.self)
        return PendingScheduleModel(
            documentId: qdoc.documentID,
            icon: decoded.icon,
            title: decoded.title,
            subtitle: decoded.subtitle,
            createdByUid: decoded.createdByUid,
            tabRaw: decoded.tabRaw,
            style: decoded.style,
            expectedDates: decoded.expectedDates,
            voteStartDate: decoded.voteStartDate,
            voteEndDate: decoded.voteEndDate,
            description: decoded.description
        )
    }

    // 주입형 초기화: 테스트/에뮬레이터 주입 가능
    init(db: Firestore = Firestore.firestore()) {
        self.db = db
    }

    // MARK: - 조율일정 생성
    // 설명:
    // groups/{groupId}
    // pendingSchedules/{docId}    에 문서를 생성하고 docId를 반환
    // 왜: ViewModel은 docId로 알림 전송 등 후속 작업을 하기 위함
    func createPendingSchedule(
        groupId: String,
        title: String,
        description: String,
        expectedDates: [Date],
        voteStartDate: Date,
        voteEndDate: Date,
        tabRaw: String,
        styleRaw: String,
        createdByUid: String
    ) async throws -> String {
        // 문서 ID 선점
        let ref = db.collection("groups")
            .document(groupId)
            .collection("pendingSchedules")
            .document()

        let docId = ref.documentID
        let nowServer = FieldValue.serverTimestamp()
        let currentUser = AuthManager.shared.currentUserData?.id ?? "unknown"
        //    호출부에서 전달된 생성자 UID를 우선 사용하고, 비어 있으면 현재 사용자로 대체
        let creatorUid = {
            let trimmed = createdByUid.trimmingCharacters(in: .whitespacesAndNewlines)
            return trimmed.isEmpty ? currentUser : trimmed
        }()

        // 업로드 페이로드 (모델 스키마와 키 일치)
        let dict: [String: Any] = [
            "title": title,
            "description": description,
            "expectedDates": expectedDates.map { Timestamp(date: $0) }, // Date → Timestamp 배열
            "voteStartDate": Timestamp(date: voteStartDate),
            "voteEndDate": Timestamp(date: voteEndDate),
            "tabRaw": tabRaw,           // enum rawValue 문자열
            "styleRaw": styleRaw,       // enum rawValue 문자열
            "createdByUid": creatorUid, // 생성자 UID
            "createdAt": nowServer,
            "updatedAt": nowServer
        ]
        // 옵션 필드(icon/subtitle)는 값이 있을 때만 저장 (불필요한 nil 필드 방지)
        // 값 전달 경로가 따로 있다면, 이 함수 시그니처를 확장해 조건부 주입하세요.
        // 예: if let icon = icon { dict["icon"] = icon }
        //     if let subtitle = subtitle { dict["subtitle"] = subtitle }

        try await ref.setData(dict, merge: false)
#if DEBUG
        print("🟢 [CreatePending] createdByUid saved:", creatorUid, " docId:", docId)
#endif
        return docId
    }
    
    
    // MARK: - 조율일정 삭제(문서 ID 기반) + 투표 데이터 정리
    func deletePendingById(groupId: String, documentId: String) async {
        let db = self.db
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

            
            // 디버그 로그
            print("🧾 삭제 요청 scheduleId: \(documentId)")
            // 주석: 실시간 리스너가 .removed 이벤트를 내려주므로 로컬 수정 불필요
            
        } catch {
            print("[삭제 실패] id=\(documentId), error=\(error)")
        }
    }

    // MARK: -  voteEntries 일괄 삭제
    //특정 scheduleId의 표 엔트리를 일괄 삭제
    func deleteVoteEntriesBySchedule(groupId: String, scheduleId: String, batchSize: Int = 300) async throws {
        let db = self.db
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

    // MARK: - votes , votesAggregate 삭제 관련 헬퍼 함수 extension
    // 단일 컬렉션을 batch로 비우는 도우미 (문서만 있는 1단계 깊이)
     func deleteCollectionFlat(_ collection: CollectionReference, batchSize: Int = 200) async throws {
        let db = self.db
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
        let db = self.db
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
        let db = self.db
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
    
    //    FirestoreSwift 디코딩 사용(snap.data(as:)), createdByUid 등 필드가 모델로 매핑됨
    // MARK: - Read (단건 조회)
    /// 지정한 그룹/문서 ID로 조율일정을 단건 조회
    func fetchPendingById(groupId: String, documentId: String) async throws -> PendingScheduleModel? {
        //    경로 안전성 체크 (빈 문자열이면 Firestore가 "Document path cannot be empty." 예외를 던짐)
        let gid = groupId.trimmingCharacters(in: .whitespacesAndNewlines)
        let docId = documentId.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !gid.isEmpty else {
            #if DEBUG
            print("⚠️ [FetchPending] groupId 비어 있음")
            #endif
            throw PendingRepoError.emptyGroupId
        }
        guard !docId.isEmpty else {
            #if DEBUG
            print("⚠️ [FetchPending] documentId 비어 있음")
            #endif
            throw PendingRepoError.emptyDocumentId
        }

        let ref = db.collection("groups")
            .document(gid)
            .collection("pendingSchedules")
            .document(docId)

        let snap = try await ref.getDocument()
        guard snap.exists else { return nil }
        // 스냅샷 → 모델 매핑 유틸 사용 (documentID 주입 포함)
        return try mapPending(from: snap)
    }
}
