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
    var isAttended: Bool = false
    var selectedTab: Int = 0
    
    // 순위표
    
    
    // MARK: - 월간 출석
    // 출석 정보가 존재하여 표시할 연월 정보 배열
    // 샘플 데이터 적용
    let availableYearMonths: [AttendanceYearMonthData] = AttendanceYearMonthData.sampleData
    var selectedYearMonthIndex: Int = 0
    
    init () {
        selectedYearMonthIndex = max(0, availableYearMonths.count - 1)
    }
}
