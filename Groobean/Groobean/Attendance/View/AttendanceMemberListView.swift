//
//  AttendanceMemberListView.swift
//  Groobean
//
//  Created by 최명수 on 2025/8/15.
//

import SwiftUI

// MARK: - AttendanceMemberList 뷰
// AttendanceView에서 이번 달 순위표 탭 선택 시 표시
struct AttendanceMemberListView: View {
    @Bindable var viewModel: AttendanceViewModel
    
    var body: some View {
        // 순위 정보 배열을 이용하여 리스트 생성
        // 순위 정보를 AttendanceMemberCellView에 전달
        ScrollView(showsIndicators: true) {
            if viewModel.attendanceRankingsForCurrentMonth.isEmpty {
                VStack {
                    Text("이번 달 출석 정보가 없습니다.")
                        .font(.title2)
                        .foregroundStyle(Constants.Colors.textColor)
                        .padding()
                    Constants.Images.mainImage
                        .resizable()
                        .logoImageStyle(margin: 160)
                }
            } else {
                ForEach(viewModel.attendanceRankingsForCurrentMonth) { data in
                    AttendanceMemberCellView(memberAttendanceData: data)
                }
            }
        }
        .background(Constants.Colors.backgroundColor)
    }
}

#Preview {
    AttendanceView()
}
