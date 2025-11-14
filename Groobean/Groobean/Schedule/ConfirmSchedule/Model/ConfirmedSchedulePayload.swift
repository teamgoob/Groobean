//
//  ConfirmedSchedulePayload.swift
//  Groobean
//
//  Created by kaeun on 10/29/25.
//

import Foundation

// MARK: - 일정 확정 노티 이름/페이로드 (전역 단일 정의)
/// 일정 확정 시 상위로 전달할 페이로드 (전역 단일 정의)
struct ConfirmedSchedulePayload {
    // Firestore 경로/후속 처리에 필요한 식별자
    let groupId: String          // /groups/{groupId}
    let documentId: String       // 조율 문서 ID
    
    // 생성자 정보
    let createdByUid: String?    // 일정 생성자 UID (관리자/생성자 권한 판별용)
    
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
        finalEndDate: Date?,
        content: String,
        icon: ScheduleIcon?,
        confirmFlag: Bool = false,
        createdByUid : String?
    ) {
        self.groupId = groupId
        self.documentId = documentId
        self.title = title
        self.finalDate = finalDate
        self.content = content
        self.icon = icon
        self.confirmFlag = confirmFlag
        self.createdByUid = createdByUid
    }
}
