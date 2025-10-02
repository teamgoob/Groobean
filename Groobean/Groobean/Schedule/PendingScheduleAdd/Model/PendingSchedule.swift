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
    // Firestore 문서 ID (문자열) — 스냅샷의 documentID를 그대로 사용
    let documentId: String
    
    // SwiftUI Identifiable이 요구하는 id는 documentId로 매핑
    var id: String { documentId }
    
    // UI 표시에 필요한 기본 필드
    var icon: String
    var title: String
    var subtitle: String? = nil
    
    // 앱 내부에서는 enum으로 직접 다룸(문자열 원시값은 변환 시에만 사용)
    var tab: ScheduleCategory
    var style: ScheduleStyle
    
    // 날짜 관련 필드
    let expectedDates: [Date]
    let voteStartDate: Date
    let voteEndDate: Date  // ← 마감일자
    
    let description: String

    // 필요 시 UUID로 접근(문서 ID가 UUID 문자열인 경우에만 유효)
    var uuid: UUID? { UUID(uuidString: documentId) }
    
    // -------- FirestoreSwift 없이 저장/불러오기 위한 매핑 유틸 --------
    // 딕셔너리로 변환하여 setData(_: )에 사용
    func toFirestoreData() -> [String: Any] {
        return [
            // 문서 키는 Firestore documentID로 관리하므로 별도 id 필드는 저장하지 않음
            "icon": icon,
            "title": title,
            "subtitle": subtitle as Any,
            "tabRaw": tab.rawValue,
            "styleRaw": style.rawValue,
            "expectedDates": expectedDates,      // Date 배열은 Timestamp로 자동 변환됨
            "voteStartDate": voteStartDate,
            "voteEndDate": voteEndDate,
            "description": description
        ]
    }
    
//    // DocumentSnapshot에서 모델로 복원
//    static func fromSnapshot(_ doc: DocumentSnapshot) -> PendingSchedule? {
//        guard let data = doc.data() else { return nil }
//        // 필수값 언랩
//        guard
//            let icon = data["icon"] as? String,
//            let title = data["title"] as? String,
//            let tabRaw = data["tabRaw"] as? String,
//            let styleRaw = data["styleRaw"] as? String,
//            let expectedDates = data["expectedDates"] as? [Timestamp],
//            let voteStartTS = data["voteStartDate"] as? Timestamp,
//            let voteEndTS = data["voteEndDate"] as? Timestamp,
//            let description = data["description"] as? String
//        else { return nil }
//        
//        // Timestamp → Date 변환
//        let dates: [Date] = expectedDates.map { $0.dateValue() }
//        let voteStart = voteStartTS.dateValue()
//        let voteEnd = voteEndTS.dateValue()
//        
//        return PendingSchedule(
//            documentId: doc.documentID,     // 문서 ID 주입
//            icon: icon,
//            title: title,
//            subtitle: data["subtitle"] as? String,
//            tab: ScheduleCategory(rawValue: tabRaw) ?? .pending,
//            style: ScheduleStyle(rawValue: styleRaw) ?? .votePending,
//            expectedDates: dates,
//            voteStartDate: voteStart,
//            voteEndDate: voteEnd,
//            description: description
//        )
//    }
    // DocumentSnapshot에서 모델로 복원 (안정/관대 파싱)
    static func fromSnapshot(_ doc: DocumentSnapshot) -> PendingSchedule? {
        let data = doc.data() ?? [:]

        // 필수 텍스트: 제목은 반드시 있어야 함
        guard let title = data["title"] as? String, title.isEmpty == false else { return nil }

        // 아이콘/서브타이틀: 없으면 기본값/옵셔널 처리
        let icon = (data["icon"] as? String) ?? "calendar"
        let subtitle = data["subtitle"] as? String

        // 카테고리/스타일: 원시값(rawValue)이 없거나 잘못되면 기본값으로 보정
        let tabRaw = data["tabRaw"] as? String
        let styleRaw = data["styleRaw"] as? String
        let tab = ScheduleCategory(rawValue: tabRaw ?? "") ?? .pending
        let style = ScheduleStyle(rawValue: styleRaw ?? "") ?? .votePending

        // 날짜 파서: Timestamp, Date, String(ISO8601/일반) 모두 수용
        func dateFrom(_ any: Any?) -> Date? {
            if let ts = any as? Timestamp { return ts.dateValue() }
            if let d  = any as? Date { return d }
            if let s  = any as? String {
                let fmts = [
                    "yyyy-MM-dd'T'HH:mm:ssXXXXX",
                    "yyyy-MM-dd HH:mm:ss",
                    "yyyy-MM-dd"
                ]
                let df = DateFormatter()
                df.locale = Locale(identifier: "en_US_POSIX")
                for f in fmts {
                    df.dateFormat = f
                    if let d = df.date(from: s) { return d }
                }
            }
            return nil
        }

        // expectedDates는 [Timestamp] 또는 [Date] 또는 혼합일 수 있음 → 모두 허용
        let rawDates = (data["expectedDates"] as? [Any]) ?? []
        let expectedDates: [Date] = rawDates.compactMap { dateFrom($0) }
        guard expectedDates.isEmpty == false else { return nil }

        // 투표 시작/마감일자도 유연하게 파싱
        guard let voteStartDate = dateFrom(data["voteStartDate"]),
              let voteEndDate   = dateFrom(data["voteEndDate"]) else { return nil }

        let description = (data["description"] as? String) ?? ""

        return PendingSchedule(
            documentId: doc.documentID,   // 문서 ID 주입
            icon: icon,
            title: title,
            subtitle: subtitle,
            tab: tab,
            style: style,
            expectedDates: expectedDates,
            voteStartDate: voteStartDate,
            voteEndDate: voteEndDate,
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
