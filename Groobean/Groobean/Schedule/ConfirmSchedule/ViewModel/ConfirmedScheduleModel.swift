
//
//  ConfirmedScheduleModel.swift
//  Groobean
//
//  Created by kaeun on 10/17/25.
//

import Foundation
import FirebaseFirestore

//Firestore 문서 한 개를 표현하는 데이터 모델만 정의

// MARK: - 확정일정 데이터 구조 (confirmedSchedules)
// Firestore 경로: /groups/{groupId}/confirmedSchedules/{documentId}
struct ConfirmedScheduleModel: Identifiable, Codable {
    // 고유 식별자 (문서 ID)
    let documentId: String
    var id: String { documentId }

    // 표시/도메인 필드
    let title: String
    let icon: ScheduleIcon?        // Firestore에는 String(rawValue)로 저장, 복원 시 Enum 매핑
    let finalDate: Date            // 확정 시작 시각
    let finalEndDate: Date?        // 확정 종료 시각(옵션)
    let description: String?       // 설명/메모(옵션)

    // 메타(옵션)
    let createdAt: Date?
    let updatedAt: Date?
}

// MARK: - Firestore ↔︎ Model 변환 유틸
extension ConfirmedScheduleModel {
    /// Firestore DocumentSnapshot → ConfirmedScheduleModel
    /// - 주의: 누락된 필드는 기본값으로 보정합니다.
    static func fromSnapshot(_ doc: DocumentSnapshot) -> ConfirmedScheduleModel? {
        guard let data = doc.data() else { return nil }

        // 필수값 복원
        let title = data["title"] as? String ?? ""

        // 아이콘: String(rawValue) → Enum (확정 저장 스키마: iconRaw)
        let iconRaw = data["iconRaw"] as? String
        let icon = iconRaw.flatMap { ScheduleIcon(rawValue: $0) }

        // 날짜 필드 복원 (필수)
        guard let finalDateTS = data["finalDate"] as? Timestamp else {
            print("⚠️ [ConfirmedScheduleModel] finalDate 누락: \(doc.documentID)")
            return nil
        }
        let finalDate = finalDateTS.dateValue()
        let finalEndDate = (data["finalEndDate"] as? Timestamp)?.dateValue()

        // 기타 필드
        let description = data["description"] as? String

        // 메타
        let createdAt = (data["createdAt"] as? Timestamp)?.dateValue()
        let updatedAt = (data["updatedAt"] as? Timestamp)?.dateValue()

        return ConfirmedScheduleModel(
            documentId: doc.documentID,
            title: title,
            icon: icon,
            finalDate: finalDate,
            finalEndDate: finalEndDate,
            description: description,
            createdAt: createdAt,
            updatedAt: updatedAt
        )
    }

    /// Model → Firestore 저장용 Dictionary
    /// - 서버 타임스탬프가 필요한 필드는 호출부에서 FieldValue.serverTimestamp()를 넣으세요.
    func toDictionary() -> [String: Any] {
        var dict: [String: Any] = [
            "title": title,
            "finalDate": Timestamp(date: finalDate)
        ]

        if let end = finalEndDate {
            dict["finalEndDate"] = Timestamp(date: end)
        }
        if let desc = description, !desc.isEmpty {
            dict["description"] = desc
        }
        if let icon = icon?.rawValue {
            dict["iconRaw"] = icon
        }
        if let createdAt {
            dict["createdAt"] = Timestamp(date: createdAt)
        }
        if let updatedAt {
            dict["updatedAt"] = Timestamp(date: updatedAt)
        }
        return dict
    }
}
