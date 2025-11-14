//
//  File.swift
//  Groobean
//
//  Created by kaeun on 11/10/25.
//

import Foundation

// MARK: - 날짜와 시간 합성 유틸
/// 날짜(연-월-일)와 시간(시-분)을 합쳐 단일 Date로 반환
func combinedDate(date: Date, time: Date) -> Date {
    let cal = Calendar.current
    let day = cal.dateComponents([.year, .month, .day], from: date)
    let t = cal.dateComponents([.hour, .minute, .second], from: time)
    
    var comps = DateComponents()
    comps.year = day.year
    comps.month = day.month
    comps.day = day.day
    comps.hour = t.hour
    comps.minute = t.minute
    comps.second = t.second ?? 0
    
    return cal.date(from: comps) ?? date
}
