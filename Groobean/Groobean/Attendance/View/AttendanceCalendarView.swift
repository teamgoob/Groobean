//
//  AttendanceCalendarView.swift
//  Groobean
//
//  Created by 최명수 on 2025/8/15.
//

import SwiftUI

// MARK: - AttendanceCalendar 뷰
// 사용자의 출석 정보를 달력 형태로 표시
struct AttendanceCalendarView: View {
    @Bindable var viewModel: AttendanceViewModel
    var body: some View {
        ScrollView {
            VStack {
                calendarHeader
                calendarWeekday
                calendarGrid
            }
            .padding()
        }
    }
    
    private var calendarHeader: some View {
        Text("dd")
    }
    
    private var calendarWeekday: some View {
        Text("dd")
    }
    
    private var calendarGrid: some View {
        Text("dd")
    }
}

#Preview {
    AttendanceView()
}
