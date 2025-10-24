//
//  DateFormatter+Extension.swift
//  Groobean
//
//  Created by kaeun on 8/22/25.


import Foundation

// MARK: - Date 포맷 확장
extension Date {
    // 한국어 요일 (수, 목 등)
    var weekdayKOR: String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ko_KR")
        f.dateFormat = "E" // 요일 축약
        return f.string(from: self)
    }
    
    // 08.29 형식
    var MMdd: String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ko_KR")
        f.dateFormat = "MM.dd"
        return f.string(from: self)
    }
}

extension DateFormatter {
    //리스트뷰에서 표기할 날짜 포맷
    static let pendingSchedule: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ko_KR")
        f.dateFormat = "yy.MM.dd (E)"
        return f
    }()
}


extension DateFormatter {
    // 조율 마감일 표기를 위한 전용 포맷
    static let scheduleVoteEnd: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ko_KR")
        f.dateFormat = "yyyy.MM.dd.EEEE"
        return f
    }()
}

extension DateFormatter { //ScheduleVotingView 에서 사용
    static let shortKOR: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ko_KR")
        f.dateFormat = "M월 d일(E)"
        return f
    }()
}

extension DateFormatter {
    //ConfirmScheduleView에서 사용
    static let timeOnly: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ko_KR")
        f.dateFormat = "a HH시 mm분"
        return f
    }()
}

extension DateFormatter {
    // 24시간제 시:분
    static let hm: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ko_KR")
        f.dateFormat = "HH:mm"
        return f
    }()
}

// 날짜만 표시
// Text(dateOnly.yyMMdd..string(from: model.finalDate))
extension DateFormatter {
    static let dateOnly: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ko_KR")
        f.dateFormat = "yy.MM.dd"
        return f
    }()
    
    
}

struct ConfirmedTimeFormatter {    
    //시작/끝 시간이 모두 있으면 "HH:mm~HH:mm", 아니면 시작만
    static func timeLine(start: Date, end: Date?) -> String {
        if let end { return "\(DateFormatter.hm.string(from: start))~\(DateFormatter.hm.string(from: end))" }
        return DateFormatter.hm.string(from: start)
    }

    // 한글 주석: "yyyy.MM.dd E   HH:mm~HH:mm" 형태로 합성
    static func dateAndTimeLine(date: Date, end: Date?) -> String {
        let d = DateFormatter.pendingSchedule.string(from: date)
        let t = timeLine(start: date, end: end)
        return "\(d)   \(t)"
    }
}
