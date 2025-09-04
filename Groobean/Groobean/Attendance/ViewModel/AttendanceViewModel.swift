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
    
    // MARK: - 출석 정보 요약
    // 오늘 출석 여부
    var isAttendedToday: Bool = false
    
    // 이번 달에 사용자가 출석한 날짜 세트
    var attendedDaysForCurrentMonth: Set<Int> = []
    
    // 이번 달의 총 날짜 수를 반환하는 계산 속성
    var totalDaysForCurrentMonth: Int {
        Calendar.current.range(of: .day, in: .month, for: Date())?.count ?? 31
    }
    
    // 이번 달의 출석률을 반환하는 계산 속성
    var attendanceRateForCurrentMonth: Double {
        Double(attendedDaysForCurrentMonth.count) / Double(totalDaysForCurrentMonth) * 100
    }
    
    // MARK: - 이번 달 출석 순위표
    // 이번 달 출석한 멤버 순위 정보
    var attendanceRankingsForCurrentMonth: [AttendanceMemberListData] = []
    
    // MARK: - 월간 출석 달력
    // 요일 표시 문자열
    let weekDaysString: [String] = ["일", "월", "화", "수", "목", "금", "토"]
    
    // 현재 달력에 표시 중인 연월
    var currentYearMonth: AttendanceYearMonthData = AttendanceYearMonthData()
    
    // 해당 연월에 사용자가 출석한 날짜 셋 - 샘플 데이터 적용
    var attendedDaysForSelectedYearMonth: Set<Int> = []
    
    // 해당 연월 달력 표시를 위해 생성한 날짜 정보 배열
    var generatedDaysForSelectedYearMonth: [AttendanceDateCellData] = []
    
    // MARK: - Methods
    // 출석 뷰가 화면에 나타날 때마다 호출하는 메서드
    func loadAttendanceData() async {
        // 1. 출석 뷰 상단 출석 정보 요약 불러오기
        await loadAttendanceSummaryData()
        // 2. 이번 달 순위표 정보 불러오기
        await loadAttendanceRankingData()
        // 3. 월간 출석 정보 불러오기
        await loadCalendarData()
    }
    
    // MARK: - 출석 정보 요약
    // 오늘 출석 정보를 서버에 업로드하는 메서드
    // 출석 버튼 선택 시 호출
    func uploadAttendanceToday() async {
        // 1. 오늘 출석 정보 서버에 업로드
        await AttendanceManager.shared.saveAttendanceForToday()
        // 2. AttendanceView에 표시 중인 데이터를 업데이트하기 위해 loadAttendanceData() 호출
        await loadAttendanceData()
    }
    
    // 이번 달 출석일 정보를 불러오고, 오늘 출석 여부를 업데이트하는 메서드
    private func loadAttendanceSummaryData() async {
        // 1. attendedDaysForCurrentMonth - 사용자가 이번 달에 출석한 날짜 세트 업데이트
        attendedDaysForCurrentMonth = await AttendanceManager.shared.loadAttendanceDataForCurrentMonth()
        // 2. 오늘 출석 여부 업데이트
        checkAttendanceForToday()
    }
    
    // 이번 달 출석 날짜 목록에 오늘 날짜가 있는지 확인하여 오늘 출석 여부를 업데이트하는 메서드
    private func checkAttendanceForToday() {
        let today = Calendar.current.component(.day, from: Date())
        isAttendedToday = attendedDaysForCurrentMonth.contains(today)
    }
    
    // MARK: - 이번 달 출석 순위표
    // 이번 달 출석 순위 정보를 불러오는 메서드
    private func loadAttendanceRankingData() async {
        attendanceRankingsForCurrentMonth = await AttendanceManager.shared.loadAttendanceRankingForCurrentMonth()
    }
    
    // MARK: - 월간 출석 달력
    // 달력 데이터를 불러오는 메서드
    private func loadCalendarData() async {
        // 표시 중인 연월을 현재 연월로 초기화
        currentYearMonth = AttendanceYearMonthData()
        // 현재 선택한 연월의 달력 표시를 위한 날짜 생성
        await generateDaysForYearMonth()
    }
    
    // 표시 중인 연월을 이전 달로 변경하는 메서드
    func goToPreviousMonth() {
        var year = currentYearMonth.year
        var month = currentYearMonth.month - 1
        
        // 1월인 경우 지난 해 12월로 변경
        if month < 1 {
            year -= 1
            month = 12
        }
        
        currentYearMonth = AttendanceYearMonthData(year: year, month: month)
    }
    
    // 표시 중인 연월을 다음 달로 변경하는 메서드
    func goToNextMonth() {
        var year = currentYearMonth.year
        var month = currentYearMonth.month + 1
        
        // 12월인 경우 다음 해 1월로 변경
        if month > 12 {
            year += 1
            month = 1
        }
        
        currentYearMonth = AttendanceYearMonthData(year: year, month: month)
    }
    
    // 달력에 표시할 날짜를 생성하는 메서드
    // selectedYearMonthIndex가 변경될 때마다 호출
    func generateDaysForYearMonth() async {
        // 현재 사용 중인 달력
        let calendar = Calendar.current
        // 선택한 연월의 첫 번째 날짜
        let firstDateOfMonth = currentYearMonth.startDate()
        
        // 선택한 연월에 사용자가 출석한 날짜 목록 업데이트
        attendedDaysForSelectedYearMonth = await AttendanceManager.shared.loadAttendedDaysForSelectedYearMonth(for: currentYearMonth.id)
        
        guard let firstWeek = calendar.dateInterval(of: .weekOfMonth, for: firstDateOfMonth) else { return }
        
        // 6열 그리드에 맞게 날짜 데이터를 생성하여 배열 형태로 저장
        generatedDaysForSelectedYearMonth = (0..<42).compactMap { dateOffset in
            guard let date = calendar.date(byAdding: .day, value: dateOffset, to: firstWeek.start) else { return nil }
            let isInCurrentMonth = calendar.isDate(date, equalTo: firstDateOfMonth, toGranularity: .month)
            let isAttended = attendedDaysForSelectedYearMonth.contains(calendar.component(.day, from: date))
            
            return AttendanceDateCellData(date: date, isInCurrentMonth: isInCurrentMonth, isAttended: isAttended)
        }
    }
}
