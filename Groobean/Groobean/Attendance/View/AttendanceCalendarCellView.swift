//
//  AttendanceCalendarCellView.swift
//  Groobean
//
//  Created by 최명수 on 2025/8/15.
//

import SwiftUI

// MARK: - AttendanceCalendarCellView
// 월간 출석 달력 각각의 셀 표시를 위한 뷰
struct AttendanceCalendarCellView: View {
    // 하단 시트 표시를 위한 상태 값
    @State private var showAttendanceDetailModal = false
    
    // 현재 셀에 표시할 데이터
    let cellData: AttendanceDateCellData
    
    var body: some View {
        // 표시할 날짜가 현재 연월에 속하는 경우 날짜 표시
        if cellData.isInCurrentMonth {
            VStack {
                Text("\(Calendar.current.component(.day, from: cellData.date))")
                    .font(.caption)
                    .foregroundColor(Constants.Colors.textColor)
                Constants.Images.mainImage
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, 5)
                // 출석 정보가 있는 경우에만 이미지 표시
                    .opacity(cellData.isAttended ? 1.0 : 0.0)
            }
            .frame(minHeight: 50)
            // 셀 선택 시 하단 시트 표시
            .onTapGesture {
                showAttendanceDetailModal = true
            }
            // 하단 시트 설정
            .sheet(isPresented: $showAttendanceDetailModal) {
                // 하단 시트에 표시할 뷰
                AttendanceCalendarModalView(date: cellData.date)
                // 하단 시트 높이 설정 - 40 %, 전체
                    .presentationDetents([.fraction(0.4), .large])
                // 하단 시트 드래그 핸들 표시
                    .presentationDragIndicator(.visible)
            }
        } else {
            // 표시할 날짜가 현재 연월에 속하지 않는 경우 날짜를 표시하지 않음
            Color.clear
                .frame(minHeight: 50)
        }
    }
}

#Preview {
    AttendanceView()
}
