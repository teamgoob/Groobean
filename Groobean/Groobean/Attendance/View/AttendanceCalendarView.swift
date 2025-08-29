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
                // 달력 헤더, 월 선택 Picker 및 월 변경 버튼 포함
                calendarHeader
                // 달력 내 요일 표시 부분
                calendarWeekday
                // 달력 내 날짜 표시 부분
                calendarGrid
            }
            .padding()
            .background(Constants.Colors.backgroundColor)
            .overlay(RoundedRectangle(cornerRadius: Constants.CornerRadius.block).stroke(Constants.Colors.primaryColor, lineWidth: 1))
            .padding()
        }
    }
    
    // MARK: - 달력 헤더
    // 현재 표시할 월 선택 Picker 및 월 변경 버튼 포함
    private var calendarHeader: some View {
        HStack {
            // 이전 달 버튼
            Button {
                // 표시 중인 월 인덱스 감소
                viewModel.selectedYearMonthIndex -= 1
            } label: {
                Image(systemName: "chevron.left")
                    .foregroundStyle(Constants.Colors.tintColor)
                    .font(.callout.weight(.semibold))
                    .padding(8)
            }
            // 표시 중인 월 인덱스가 0인 경우 비활성화
            .disabled(viewModel.selectedYearMonthIndex == 0)
            
            Spacer()
            
            // 월 선택 Picker
            // 출석 정보가 존재하는 월 목록을 메뉴 형태로 표시하여 선택
            Picker("Month Select", selection: $viewModel.selectedYearMonthIndex) {
                ForEach(viewModel.availableYearMonths.indices, id: \.self) { selectedIndex in
                    Text(viewModel.availableYearMonths[selectedIndex].descriptionString)
                        .tag(selectedIndex)
                }
            }
            .pickerStyle(.menu)
            .font(.title2.weight(.bold))
            .tint(Constants.Colors.textColor)
            
            Spacer()
            
            // 다음 달 버튼
            Button {
                // 표시 중인 월 인덱스 증가
                viewModel.selectedYearMonthIndex += 1
            } label: {
                Image(systemName: "chevron.right")
                    .foregroundStyle(Constants.Colors.tintColor)
                    .font(.callout.weight(.semibold))
                    .padding(8)
            }
            // 표시 중인 월 인덱스가 출석 정보가 존재하는 월 목록의 마지막 인덱스인 경우 비활성화
            .disabled(viewModel.selectedYearMonthIndex >= viewModel.availableYearMonths.count - 1)
        }
    }
    
    // MARK: - 요일 표시
    // 달력 내 요일 표시 부분
    private var calendarWeekday: some View {
        HStack {
            // 저장한 한글 문자열 형태로 표시
            ForEach(viewModel.weekDaysString, id: \.self) { weekday in
                Text(weekday)
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Constants.Colors.textColor)
                    .frame(maxWidth: .infinity)
            }
        }
        .padding(.vertical, 8)
    }
    
    // MARK: - 달력 Body Grid
    // 달력 내 날짜 표시 부분
    private var calendarGrid: some View {
        // 현재 표시 중인 연월에 맞는 날짜 생성
        let daysGenerated = viewModel.generateDaysForYearMonth()
        let gridColumns = Array(repeating: GridItem(.flexible(), spacing: 6), count: 7)
        // 생성한 날짜 정보를 이용하여 그리드 출력
        return LazyVGrid(columns: gridColumns, spacing: 10) {
            ForEach(daysGenerated) { dateData in
                AttendanceCalendarCellView(cellData: dateData)
            }
        }
        .animation(.snappy, value: viewModel.selectedYearMonthIndex)
    }
}

#Preview {
    AttendanceView()
}
