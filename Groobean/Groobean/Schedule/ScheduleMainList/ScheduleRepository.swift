//
//  ScheduleRepository.swift
//  Groobean
//
//  Created by kaeun on 10/20/25.
//

import Foundation
import FirebaseFirestore

final class ScheduleRepository {
    static let shared = ScheduleRepository()
    private init() {}

    private let db = Firestore.firestore()

    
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

    
    
    // 조율 → 확정 이동 메서드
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

        let confirmedRef = db.collection("groups")
            .document(groupId)
            .collection("confirmedSchedules")
            .document(pendingId)

        try await confirmedRef.setData(confirmedPayload, merge: true)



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

        print("✅ [createConfirmedDirect] /groups/\(groupId)/confirmedSchedules/\(docId) 문서 생성 완료")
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
