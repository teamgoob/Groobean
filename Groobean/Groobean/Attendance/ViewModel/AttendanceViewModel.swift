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
    // MARK: - Properties
    // 현재 선택된 탭 인덱스
    var selectedTab: Int = 0
    
    // MARK: - 출석 정보 요약 관련
    // 오늘 출석 여부
    var isAttendedToday: Bool = false
    
    // 이번 달에 사용자가 출석한 날짜 세트
    var attendedDaysForCurrentMonth: Set<Int> = []
    
    // MARK: - 월간 출석 달력 관련
    // 요일 표시 문자열
    let weekDaysString: [String] = ["일", "월", "화", "수", "목", "금", "토"]
    
    // 출석 정보가 존재하여 표시할 연월 정보 배열 - 샘플 데이터 적용
    var availableYearMonths: [AttendanceYearMonthData] = AttendanceYearMonthData.sampleData
    
    // 해당 연월에 사용자가 출석한 날짜 셋 - 샘플 데이터 적용
    var attendedDaysForSelectedYearMonth: Set<Int> = [1, 8, 15, 22]
    
    // 사용자가 선택한 연월
    var selectedYearMonthIndex: Int = 0
    
    // MARK: - Methods
    // 출석 뷰가 화면에 나타날 때마다 호출하는 메서드
    func loadAttendanceData() {
        // 출석 뷰가 화면에 나타날 때마다 오늘 출석 여부 업데이트
        // attendedDaysForCurrentMonth 업데이트하는 메서드 호출 -> checkAttendanceToday() 로컬에서 확인하도록 변경 필요
        checkAttendanceToday()
        // availableYearMonths 불러오기
        // attendedDaysForSelectedYearMonth 불러오기
    }
    
    // MARK: - 출석 정보 요약 관련
    // 오늘 출석 여부를 서버에서 확인, 로컬에 저장된 출석 여부를 업데이트하는 메서드
    func checkAttendanceToday() {
        Task {
            let attendance = await AttendanceManager.shared.checkAttendance()
            await setAttendanceToday(to: attendance)
        }
    }
    
    // isAttendedToday 값을 변경하는 메서드
    // isAttendedToday 값의 변경을 MainActor에서 수행하도록 하기 위해 메서드 정의
    @MainActor
    private func setAttendanceToday(to status: Bool) {
        self.isAttendedToday = status
    }
    
    // 오늘 출석 정보를 서버에 업로드하는 메서드
    // 출석 버튼 선택 시 호출
    func uploadAttendanceToday() {
        Task {
            // 1. 출석 정보 서버에 업로드
            // loadAttendanceData() 호출
            // 2. 오늘 출석 여부 변경 - setAttendanceToday(to:) 호출
            // 3. availableYearMonths 불러오기
            // 4. attendedDaysForSelectedYearMonth 불러오기
        }
    }
    
    // MARK: - 월간 출석 달력 관련
    // 생성자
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
            let isAttended = attendedDaysForSelectedYearMonth.contains(calendar.component(.day, from: date))
            
            return AttendanceDateCellData(date: date, isInCurrentMonth: isInCurrentMonth, isAttended: isAttended)
        }
    }
}
