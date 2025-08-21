//
//  AttendanceCalendarCellView.swift
//  Groobean
//
//  Created by 최명수 on 2025/8/15.
//

import SwiftUI

struct AttendanceCalendarCellView: View {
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
            .frame(minHeight: 60)
        } else {
            // 표시할 날짜가 현재 연월에 속하지 않는 경우 날짜를 표시하지 않음
            Color.clear
                .frame(minHeight: 60)
        }
    }
}

#Preview {
    AttendanceView()
}
