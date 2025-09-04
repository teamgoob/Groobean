//
//  AttendanceYearMonthData.swift
//  Groobean
//
//  Created by 최명수 on 2025/8/15.
//

import Foundation

// MARK: - AttendanceYearMonthData 구조체
// 출석 정보가 존재하는 연월을 저장
struct AttendanceYearMonthData: Identifiable {
    // 달력에 표시할 연도
    let year: Int
    // 달력에 표시할 월
    let month: Int
    // 연, 월 정보를 함께 표현하는 ID
    var id: String {
        "\(year)-\(String(format: "%02d", month))"
    }
    
    // 생성자
    init(year: Int, month: Int) {
        self.year = year
        self.month = month
    }
    
    init() {
        self.year = Calendar.current.component(.year, from: Date())
        self.month = Calendar.current.component(.month, from: Date())
    }
    
    // 문자열을 이용한 실패 가능 생성자
    init?(string: String) {
        let components = string.split(separator: "-")
        guard components.count == 2, let year = Int(String(components[0])), let month = Int(String(components[1])) else { return nil }
        self.year = year
        self.month = month
    }
    
    // "2025년 8월"과 같이 읽기 좋은 형태의 문자열로 변환하는 메서드
    var descriptionString: String {
        let dateFormatter = DateFormatter()
        dateFormatter.locale = Locale(identifier: "ko_KR")
        dateFormatter.dateFormat = "yyyy년 M월"
        
        return dateFormatter.string(from: startDate())
    }
    
    // 해당 월의 1일 Date를 반환하는 메서드
    func startDate() -> Date {
        let calendar = Calendar(identifier: .gregorian)
        guard let start = calendar.date(from: DateComponents(year: year, month: month, day: 1))
        else { return Date.distantPast }
        
        return start
    }
}

extension AttendanceYearMonthData {
    // 표시 연월 샘플 데이터
    static let sampleData: [AttendanceYearMonthData] = [
        AttendanceYearMonthData(year: 2025, month: 6),
        AttendanceYearMonthData(year: 2025, month: 7),
        AttendanceYearMonthData(year: 2025, month: 8)
    ]
}
