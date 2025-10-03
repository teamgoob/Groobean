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
struct PendingSchedule: Identifiable, Codable {
    // Firestore 문서 ID(문자열). 필드에 저장해도 되고, 스냅샷의 documentID에서 주입해도 됨
    var id: String?
    
    // UI 표시에 필요한 기본 필드
//    var id: UUID   // Firebase(Firestore) 문서 ID는 uuidString으로 저장/조회, 앱 내부는 UUID 유지
    var icon: String
    var title: String
    var subtitle: String? = nil
    var tabRaw: String               // ScheduleCategory.rawValue 저장
    var styleRaw: String             // ScheduleStyle.rawValue 저장

    
    let expectedDates: [Date]
    let voteStartDate: Date
    let voteEndDate: Date  // ← 마감일자
    
    let description: String
    
    
    // -------- 계산 프로퍼티(브릿지) --------
    // Firestore에는 문자열로 저장하지만, 앱에서는 enum으로 다루기 위해 변환 제공
    var tab: ScheduleCategory {
        get { ScheduleCategory(rawValue: tabRaw) ?? .pending }
        set { tabRaw = newValue.rawValue }
}



    var style: ScheduleStyle {
        get { ScheduleStyle(rawValue: styleRaw) ?? .votePending }
        set { styleRaw = newValue.rawValue }
    }
    
    // 필요 시 UUID로 접근해야 할 때 사용 (문서 ID → UUID)
    var uuid: UUID? { UUID(uuidString: id ?? "") }
    
    // -------- FirestoreSwift 없이 저장/불러오기 위한 매핑 유틸 --------
    // 딕셔너리로 변환하여 setData(_: )에 사용
    func toFirestoreData() -> [String: Any] {
        return [
            // id는 보통 필드로 저장하지 않고 documentID로 관리하지만, 필요하면 같이 저장 가능
            "id": id as Any,
            "icon": icon,
            "title": title,
            "subtitle": subtitle as Any,
            "tabRaw": tabRaw,
            "styleRaw": styleRaw,
            "expectedDates": expectedDates,      // Date 배열은 Timestamp로 자동 변환됨
            "voteStartDate": voteStartDate,
            "voteEndDate": voteEndDate,
            "description": description
        ]
    }
    
    // DocumentSnapshot에서 모델로 복원
    static func fromSnapshot(_ doc: DocumentSnapshot) -> PendingSchedule? {
        guard let data = doc.data() else { return nil }
        // 필수값 언랩
        guard
            let icon = data["icon"] as? String,
            let title = data["title"] as? String,
            let tabRaw = data["tabRaw"] as? String,
            let styleRaw = data["styleRaw"] as? String,
            let expectedDates = data["expectedDates"] as? [Timestamp],
            let voteStartTS = data["voteStartDate"] as? Timestamp,
            let voteEndTS = data["voteEndDate"] as? Timestamp,
            let description = data["description"] as? String
        else { return nil }
        
        // Timestamp → Date 변환
        let dates: [Date] = expectedDates.map { $0.dateValue() }
        let voteStart = voteStartTS.dateValue()
        let voteEnd = voteEndTS.dateValue()
        
        return PendingSchedule(
            id: doc.documentID,     // 문서 ID 주입
            icon: icon,
            title: title,
            subtitle: data["subtitle"] as? String,
            tabRaw: tabRaw,
            styleRaw: styleRaw,
            expectedDates: dates,
            voteStartDate: voteStart,
            voteEndDate: voteEnd,
            description: description
        )
    }
}

// 조율일정의 투표 상태
enum ScheduleStyle: String, CaseIterable, Identifiable, Codable {
    case votePending    // 투표 안함
    case voted          // 투표함

    var id: Self { self }

    var title: String {
        switch self {
        case .votePending:
            return "투표 전"
        case .voted:
            return "투표 완료"
        }
    }
}

// --------------------------
// ViewModel: 리스트 관리용
// --------------------------

// 리스트 전체를 관리하며, 특정 일정의 투표 상태를 갱신하면 UI에 반영되도록 함
final class PendingScheduleViewModel: ObservableObject {
    @Published var schedules: [PendingSchedule] = []
    
    // 특정 일정의 투표 상태를 완료로 갱신 (UUID 버전)
    func markVoted(scheduleID: UUID) {
        if let index = schedules.firstIndex(where: { $0.uuid == scheduleID }) {
            schedules[index].style = .voted  // 투표 완료 상태로 변경
        }
    }

    // 편의 오버로드: String → UUID 변환 후 동일 로직 수행
    func markVoted(scheduleID: String) {
        // 한국어 주석: 외부에서 String으로 넘어올 수 있는 경우를 대비해 안전 변환
        guard let uuid = UUID(uuidString: scheduleID) else { return }
        markVoted(scheduleID: uuid)
    }
}
