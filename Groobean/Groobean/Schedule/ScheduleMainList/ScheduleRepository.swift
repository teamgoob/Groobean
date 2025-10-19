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

        // 2️⃣ 읽은 데이터를 확정 일정 컬렉션으로 복사
        let confirmedRef = db.collection("groups")
            .document(groupId)
            .collection("confirmedSchedules")
            .document(pendingId)

        try await confirmedRef.setData(pendingData)

        // 3️⃣ 기존 조율 일정 문서 삭제
        try await pendingRef.delete()
    }
}
