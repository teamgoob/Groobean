//
//  ConfirmedScheduleModel.swift
//  Groobean
//
//  Created by kaeun on 10/17/25.
//

import SwiftUI
import UIKit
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
    /// 생성자 UID (출석 체크 권한 판단용)
    let creatorUid: String?
    /// 과거 코드 호환용 별칭(읽기 전용): createdByUid → 내부적으로 creatorUid를 반환
    /// 기존 뷰/VM에서 createdByUid를 참조해도 컴파일 에러가 나지 않도록 유지
    var createdByUid: String? { creatorUid }

    // 메타(옵션)
    let createdAt: Date?
    let updatedAt: Date?
}


// MARK: - 뷰 표시용 편의 프로퍼티 (MVVM: 표현 로직을 모델이 제공)
extension ConfirmedScheduleModel {
    /// 카드/리스트에서 사용할 아이콘 이미지
    /// 아이콘이 없으면 에셋 "calendar"로 폴백(시스템 심볼 사용하지 않음)
    var displayImage: Image {
        if let icon {
            // 선택된 일정 성격 아이콘 에셋 사용
            return icon.image
        } else {
            // 기본 에셋 calendar 사용
            return Image("calendar")
        }
    }
    
    /// 아이콘 렌더링 크기(디자인 기준 통일)
    var displayIconSize: CGSize {
        // 필요 시 케이스별로 다르게 줄 수 있지만, 기본은 40x40로 통일
        return CGSize(width: 40, height: 40)
    }
    
    /// 아이콘 내부 패딩(여백 보정이 필요 없으면 0)
    var displayIconPadding: CGFloat {
        // 커스텀 에셋 기준으로 동일 패딩(없음)
        return 0
    }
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
        // 생성자 UID: 새 스키마(creatorUid) 우선, 구 스키마(createdByUid) 폴백
        let creatorUid = (data["creatorUid"] as? String) ?? (data["createdByUid"] as? String)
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
            creatorUid: creatorUid,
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
        if let creatorUid {
            dict["creatorUid"] = creatorUid
            dict["createdByUid"] = creatorUid // 구 키도 함께 저장하여 하위 호환 보장
        }
        return dict
    }
}
