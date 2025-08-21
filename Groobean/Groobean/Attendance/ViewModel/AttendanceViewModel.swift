//
//  AttendanceViewModel.swift
//  Groobean
//
//  Created by 최명수 on 2025/8/15.
//

import Foundation

// MARK: - 출석 뷰 모델
// 출석 정보 저장 및 출석 관련 기능 구현
@Observable
final class AttendanceViewModel {
    var isAttendedToday: Bool = false
    var selectedTab: Int = 0
    
    // 순위표
    
    
    // MARK: - 월간 출석
    // 요일 표시 문자열
    let weekDaysString: [String] = ["일", "월", "화", "수", "목", "금", "토"]
    
    // 출석 정보가 존재하여 표시할 연월 정보 배열 - 샘플 데이터 적용
    var availableYearMonths: [AttendanceYearMonthData] = AttendanceYearMonthData.sampleData
    
    // 해당 연월에 사용자가 출석한 날짜 셋 - 샘플 데이터 적용
    var attendedDaysForYearMonth: Set<Int> = [1, 8, 15, 22]
    
    // 사용자가 선택한 연월
    var selectedYearMonthIndex: Int = 0
    
    init () {
        // 기본 표시할 연월을 가장 최신으로 초기화
        selectedYearMonthIndex = max(0, availableYearMonths.count - 1)
    }
    
    // 달력에 표시할 날짜를 생성하는 메서드
    func generateDaysForYearMonth() -> [AttendanceDateCellData] {
        let calendar = Calendar.current
        let firstDateOfMonth = availableYearMonths[selectedYearMonthIndex].startDate()
        
        guard let firstWeek = calendar.dateInterval(of: .weekOfMonth, for: firstDateOfMonth) else { return [] }
        
        // 6열 그리드에 맞게 날짜 데이터를 생성하여 배열 형태로 반환
        return (0..<42).compactMap { dateOffset in
            guard let date = calendar.date(byAdding: .day, value: dateOffset, to: firstWeek.start) else { return nil }
            let isInCurrentMonth = calendar.isDate(date, equalTo: firstDateOfMonth, toGranularity: .month)
            let isAttended = attendedDaysForYearMonth.contains(calendar.component(.day, from: date))
            
            return AttendanceDateCellData(date: date, isInCurrentMonth: isInCurrentMonth, isAttended: isAttended)
        }
    }
}
