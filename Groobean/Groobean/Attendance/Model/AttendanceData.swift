//
//  AttendanceData.swift
//  Groobean
//
//  Created by 최명수 on 2025/9/4.
//

import Foundation

// MARK: - AttendanceData 구조체
// 파이어베이스 출석 정보 저장을 위한 구조체
struct AttendanceData: Codable {
    // 사용자 ID
    let userId: String
    // 그룹 ID
    let groupId: String
    // 출석 날짜 연월 정보
    let yearMonth: String
    // 출석 날짜 일 정보
    let day: Int
    // 파이어베이스에 저장되는 도큐먼트 ID를 반환하는 계산 속성
    var documentId: String {
        "\(yearMonth)-\(String(format: "%02d", day))-\(groupId)-\(userId)"
    }
    
    // Date 타입을 입력 받아 yearMonth와 day 속성을 초기화하는 생성자
    init(userId: String, groupId: String, date: Date = Date()) {
        self.userId = userId
        self.groupId = groupId
        
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM"
        self.yearMonth = formatter.string(from: date)
        self.day = Calendar.current.component(.day, from: date)
    }
}
