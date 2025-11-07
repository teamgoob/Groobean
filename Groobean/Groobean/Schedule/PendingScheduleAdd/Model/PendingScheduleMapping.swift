//
//  File.swift
//  Groobean
//
//  Created by kaeun on 10/3/25.
//
import Foundation
import Firebase
import FirebaseFirestore

// PendingScheduleModel이 Firestore와 데이터를 주고받을 때 타입이 꼬이지 않도록 변환해주는 모델
// 헷갈릴까봐 파일 분리함

extension PendingScheduleModel {
    // 딕셔너리로 변환하여 setData(_:)에 사용
    // 이유: 모델 ↔ Firestore 간 변환을 한 곳에서 일관되게 처리
    func toFirestoreData() -> [String: Any] {
        return [
            // 문서 키는 Firestore documentID로 관리하므로 별도 id 필드는 저장하지 않음
            "icon": icon,
            "title": title,
            "subtitle": subtitle as Any,
            "tabRaw": tabRaw.rawValue,
            "styleRaw": style.rawValue,
            "expectedDates": expectedDates,      // Date 배열은 Timestamp로 자동 변환됨
            "voteStartDate": voteStartDate,
            "voteEndDate": voteEndDate,
            "description": description
        ]
    }

    // DocumentSnapshot에서 모델로 복원 (안정/관대 파싱)
    // 이유: Firestore 스키마/타입이 흔들려도 앱이 최대한 복원 동작을 하도록 설계
    static func fromSnapshot(_ doc: DocumentSnapshot) -> PendingScheduleModel? {
        let data = doc.data() ?? [:]

        // 필수 텍스트: 제목은 반드시 있어야 함
        guard let title = data["title"] as? String, title.isEmpty == false else { return nil }

        // 아이콘/서브타이틀: 없으면 기본값/옵셔널 처리
        let icon = (data["icon"] as? String) ?? "calendar"
        let subtitle = data["subtitle"] as? String

        // 카테고리/스타일: 원시값(rawValue)이 없거나 잘못되면 기본값으로 보정
        let tabRaw = data["tabRaw"] as? String
        let styleRaw = data["styleRaw"] as? String
        let tab = ScheduleSegmentedCategory(rawValue: tabRaw ?? "") ?? .pending
        let style = ScheduleStyle(rawValue: styleRaw ?? "") ?? .votePending

        // 다양한 타입을 유연하게 Date로 변환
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

        // expectedDates는 [Timestamp]/[Date]/혼합 모두 허용
        let rawDates = (data["expectedDates"] as? [Any]) ?? []
        let expectedDates: [Date] = rawDates.compactMap { dateFrom($0) }
        guard expectedDates.isEmpty == false else { return nil }

        // 투표 시작/마감일자 복원
        guard let voteStartDate = dateFrom(data["voteStartDate"]),
              let voteEndDate   = dateFrom(data["voteEndDate"]) else { return nil }

        let description = (data["description"] as? String) ?? ""

        return PendingScheduleModel(
            documentId: doc.documentID,   // 문서 ID 주입
            icon: icon,
            title: title,
            subtitle: subtitle,
            createdByUid: AuthManager.shared.currentUserData?.id ?? "", // 조율일정 생성자 uid 저장
            tabRaw: tab,
            style: style,
            expectedDates: expectedDates,
            voteStartDate: voteStartDate,
            voteEndDate: voteEndDate,
            description: description
        )
    }
}
