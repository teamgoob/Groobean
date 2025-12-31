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
    
    //리스트뷰에서 표기할 날짜 포맷
    static let pendingSchedule: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ko_KR")
        f.dateFormat = "yy.MM.dd (E)"
        return f
    }()
}

extension DateFormatter {
    //리스트뷰에서 표기할 날짜 포맷
    static let pendingSchedule: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ko_KR")
        f.dateFormat = "yy.MM.dd (E)"
        return f
    }()
    
    // 조율 마감일 표기를 위한 전용 포맷
    static let scheduleVoteEnd: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ko_KR")
        f.dateFormat = "yyyy.MM.dd.EEEE"
        return f
    }()
    
    //ScheduleVotingView 에서 사용
        static let shortKOR: DateFormatter = {
            let f = DateFormatter()
            f.locale = Locale(identifier: "ko_KR")
            f.dateFormat = "M월 d일(E)"
            return f
        }()
    
    //ConfirmScheduleView에서 사용
    static let timeOnly: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ko_KR")
        f.dateFormat = "a HH시 mm분"
        return f
    }()
    
    // 24시간제 시:분
    static let hm: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ko_KR")
        f.dateFormat = "HH:mm"
        return f
    }()
    
    // 날짜만 표시
    // Text(dateOnly.yyMMdd..string(from: model.finalDate))
    static let dateOnly: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ko_KR")
        f.dateFormat = "yy.MM.dd"
        return f
    }()
    
}
