//
//  PendingSchedule.swift
//  Groobean
//
//  Created by 김가은 on 8/8/25.
//

import SwiftUI
import Firebase
import FirebaseFirestore

// 조율일정에 들어갈 데이터 구조
struct PendingScheduleModel: Identifiable, Codable {
    // Firestore 문서 ID (문자열) — 스냅샷의 documentID를 그대로 사용
    let documentId: String
    
    // SwiftUI Identifiable이 요구하는 id는 documentId로 매핑
    var id: String { documentId }
    
    // UI 표시에 필요한 기본 필드
    var icon: String
    var title: String
    var subtitle: String? = nil
    
    // 이 일정을 생성한 사용자의 uid (기존 문서에는 없을 수 있으므로 옵셔널)
    let createdByUid: String?
    
    // 앱 내부에서는 enum으로 직접 다룸(문자열 원시값은 변환 시에만 사용)
    var tab: ScheduleSegmentedCategory
    var style: ScheduleStyle
    
    // 날짜 관련 필드
    let expectedDates: [Date]
    let voteStartDate: Date
    let voteEndDate: Date  // ← 마감일자
    
    let description: String
    
    // 필요 시 UUID로 접근(문서 ID가 UUID 문자열인 경우에만 유효)
    var uuid: UUID? { UUID(uuidString: documentId) }
}

