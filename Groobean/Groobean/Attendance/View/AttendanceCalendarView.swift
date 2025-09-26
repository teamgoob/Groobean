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
        ScrollView(showsIndicators: false) {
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
            .overlay(RoundedRectangle(cornerRadius: Constants.CornerRadius.block).stroke(Constants.Colors.primaryColor, lineWidth: Constants.Sizes.borderLineWidth))
            .padding(.horizontal)
            .padding(.top, 2)
            // 달력에 표시할 연월이 변경될 때마다 해당 월의 사용자 출석 정보를 불러오는 메서드 호출
            .onChange(of: viewModel.currentYearMonth.month) {
                Task {
                    await viewModel.generateDaysForYearMonth()
                }
            }
            
        }
    }
    
    // MARK: - 달력 헤더
    // 현재 표시할 월 선택 Picker 및 월 변경 버튼 포함
    private var calendarHeader: some View {
        HStack {
            // 이전 달 버튼
            Button {
                // 표시 중인 연월을 이전 달로 변경
                viewModel.goToPreviousMonth()
            } label: {
                Image(systemName: "chevron.left")
                    .foregroundStyle(Constants.Colors.tintColor)
                    .font(.callout.weight(.semibold))
                    .padding(8)
            }
            // 표시 중인 연월이 2000년 1월인 경우 비활성화
            .disabled(viewModel.currentYearMonth.year == 2000 && viewModel.currentYearMonth.month == 1)
            
            Spacer()
            
            // 현재 연월 표시 Label
            // 출석 정보가 존재하는 월 목록을 메뉴 형태로 표시하여 선택
            Text(viewModel.currentYearMonth.descriptionString)
            .font(.title3.weight(.bold))
            .foregroundStyle(Constants.Colors.textColor)
            
            Spacer()
            
            // 다음 달 버튼
            Button {
                // 표시 중인 연월을 다음 달로 변경
                viewModel.goToNextMonth()
            } label: {
                Image(systemName: "chevron.right")
                    .foregroundStyle(Constants.Colors.tintColor)
                    .font(.callout.weight(.semibold))
                    .padding(8)
            }
            // 표시 중인 연월이 2999년 12월인 경우 비활성화
            .disabled(viewModel.currentYearMonth.year == 2999 && viewModel.currentYearMonth.month == 12)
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
        let gridColumns = Array(repeating: GridItem(.flexible(), spacing: 6), count: 7)
        // 생성한 날짜 정보를 이용하여 그리드 출력
        return LazyVGrid(columns: gridColumns, spacing: 10) {
            ForEach(viewModel.generatedDaysForSelectedYearMonth) { dateData in
                AttendanceCalendarCellView(cellData: dateData)
            }
        }
    }
}

#Preview {
    AttendanceView()
}
