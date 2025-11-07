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
    // 변경(문서 스냅샷의 ID를 자동 매핑)
    @DocumentID var documentId: String?
    
    // SwiftUI Identifiable이 요구하는 id는 documentId로 매핑
    var id: String { documentId ?? "" }
    
    // UI 표시에 필요한 기본 필드
    var icon: String?
    var title: String
    var subtitle: String? = nil
    
    // 이 일정을 생성한 사용자의 uid (기존 문서에는 없을 수 있으므로 옵셔널)
    let createdByUid: String
    
    // 앱 내부에서는 enum으로 직접 다룸(문자열 원시값은 변환 시에만 사용)
    var tabRaw: ScheduleSegmentedCategory
    var style: ScheduleStyle
    
    // 날짜 관련 필드
    let expectedDates: [Date]
    let voteStartDate: Date
    let voteEndDate: Date  // ← 마감일자
    
    let description: String
    
    // 필요 시 UUID로 접근(문서 ID가 UUID 문자열인 경우에만 유효)
    var uuid: UUID? { UUID(uuidString:  documentId ?? "") }
    
    init(documentId: String? = nil, icon: String? = nil, title: String, subtitle: String? = nil, createdByUid: String, tabRaw: ScheduleSegmentedCategory, style: ScheduleStyle, expectedDates: [Date], voteStartDate: Date, voteEndDate: Date, description: String) {
        self.documentId = documentId
        self.icon = icon
        self.title = title
        self.subtitle = subtitle
        self.createdByUid = createdByUid
        self.tabRaw = tabRaw
        self.style = style
        self.expectedDates = expectedDates
        self.voteStartDate = voteStartDate
        self.voteEndDate = voteEndDate
        self.description = description
    }
    //  Firestore 필드 키 매핑 (tab/style은 *_Raw로 저장됨)
    private enum CodingKeys: String, CodingKey {
        case icon
        case title
        case subtitle
        case createdByUid
        case expectedDates
        case voteStartDate
        case voteEndDate
        case description
        case tabRaw                  // Firestore 그대로
        case style = "styleRaw"      // Firestore: styleRaw → Model: style
        // @DocumentID 는 CodingKeys에 포함하지 않음
    }

}

 // MARK: - 디코딩 보강: ScheduleStyle 관대한 디코딩
 extension ScheduleStyle {
     public init(from decoder: Decoder) throws {
         let container = try decoder.singleValueContainer()
         let raw = (try? container.decode(String.self))?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
         switch raw {
         case "votePending", "VOTE_PENDING", "조율":
             self = .votePending
         default:
             // 알 수 없는 값은 보수적으로 .votePending 으로 폴백
             self = .votePending
         }
     }

     public func encode(to encoder: Encoder) throws {
         var container = encoder.singleValueContainer()
         // 저장은 항상 표준 rawValue로 기록
         try container.encode(self.rawValue)
     }
 }
