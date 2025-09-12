//
//  TimeStamp.swift
//  Groobean
//
//  Created by 문주성 on 7/24/25.
//

import Foundation

// MARK: - Date 확장 (타임스탬프 기능)
/**
 * Date 타입에 게시판에서 사용하는 시간 표시 기능을 추가하는 확장
 * 
 * 제공 기능:
 * - 상대적 시간 표시 ("5분 전", "2시간 전" 등)
 * - 게시글, 댓글, 알림 등의 생성 시간을 사용자 친화적으로 표시
 * - 한국어 현지화 적용
 */
extension Date {
    /**
     * 영문 축약형 상대적 시간 표시 문자열 생성
     * 
     * Apple의 DateComponentsFormatter를 사용하여 시스템 표준 형식으로 시간 차이를 계산
     * 주로 디버그나 로그 용도로 사용되며, UI에서는 timeAgoDisplay() 사용 권장
     * 
     * - Returns: "5m ago", "2h ago" 형식의 영문 축약 문자열, 실패 시 빈 문자열
     */
    func timestampString() -> String {
        let formatter = DateComponentsFormatter()
        formatter.allowedUnits = [.second, .minute, .hour, .day, .weekOfMonth]
        formatter.unitsStyle = .abbreviated
        return formatter.string(from: self, to: Date()) ?? ""
    }
    
    /**
     * 한국어 상대적 시간 표시 문자열 생성
     * 
     * 게시글, 댓글, 알림 등에서 "몇 분 전" 형태로 시간을 표시할 때 사용
     * 한국 사용자에게 직관적인 시간 표현 제공
     * 
     * 표시 우선순위 (큰 단위부터):
     * 1. 년 -> "n년 전"
     * 2. 월 -> "n달 전" 
     * 3. 주 -> "n주 전"
     * 4. 일 -> "n일 전"
     * 5. 시간 -> "n시간 전"
     * 6. 분 -> "n분 전"
     * 7. 초 -> "n초 전"
     * 8. 1초 미만 -> "지금"
     * 
     * - Returns: 한국어 상대 시간 표시 문자열 ("5분 전", "방금" 등)
     */
    func timeAgoDisplay() -> String {
        let calendar = Calendar.current
        let now = Date()
        
        // 현재 시간과의 차이를 각 단위별로 계산
        let components = calendar.dateComponents([.minute, .hour, .day, .weekOfYear, .month, .year], from: self, to: now)

        // 가장 큰 의미있는 단위부터 확인하여 반환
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
        
        // 1초 미만인 경우 "지금"으로 표시
        return "지금"
    }
}
