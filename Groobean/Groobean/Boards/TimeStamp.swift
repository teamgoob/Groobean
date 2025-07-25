//
//  TimeStamp.swift
//  Groobean
//
//  Created by 문주성 on 7/24/25.
//

import Foundation

extension Date {
    func timestampString() -> String {
        let formatter = DateComponentsFormatter()
        formatter.allowedUnits = [.second, .minute, .hour, .day, .weekOfMonth]
        formatter.unitsStyle = .abbreviated
        return formatter.string(from: self, to: Date()) ?? ""
    }
    
    func timeAgoDisplay() -> String {
        let calendar = Calendar.current
        let now = Date()
        let components = calendar.dateComponents([.minute, .hour, .day, .weekOfYear, .month, .year], from: self, to: now)

        if let year = components.year, year >= 1 {
            return "\(year)년 전"
        }
        if let month = components.month, month >= 1 {
            return "\(month)달 전"
        }
        if let week = components.weekOfYear, week >= 1 {
            return "\(week)주 전"
        }
        if let day = components.day, day >= 1 {
            return "\(day)일 전"
        }
        if let hour = components.hour, hour >= 1 {
            return "\(hour)시간 전"
        }
        if let minute = components.minute, minute >= 1 {
            return "\(minute)분 전"
        }
        if let second = components.second, second >= 1 {
            return "\(second)초 전"
        }
        return "지금"
    }
}
