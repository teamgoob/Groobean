//
//  AttendanceDateCellData.swift
//  Groobean
//
//  Created by 최명수 on 2025/8/15.
//

import Foundation

// MARK: - AttendanceDateCellData 구조체
// 달력 한 칸에 표시할 데이터 저장
struct AttendanceDateCellData: Identifiable {
    // ForEach 뷰 사용을 위한 ID
    let id = UUID()
    // 해당 칸이 나타내는 날짜 정보
    let date: Date
    // 현재 표시 중인 월에 포함되는지 저장
    let isInCurrentMonth: Bool
    // 사용자의 해당 날짜 출석 여부 저장
    let isAttended: Bool
    
    // 파이어베이스 조회에 사용하는 형태로 연월 정보를 바꾸기 위한 계산 속성
    var yearMonth: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM"
        return formatter.string(from: date)
    }
    // 파이어베이스 조회에 사용하는 날짜 형태로 날짜 정보를 바꾸기 위한 계산 속성
    var dateInfo: Int {
        Calendar.current.component(.day, from: date)
    }
}
