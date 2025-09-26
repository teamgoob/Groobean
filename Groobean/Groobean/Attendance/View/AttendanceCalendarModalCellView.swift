//
//  AttendanceCalendarModalCellView.swift
//  Groobean
//
//  Created by 최명수 on 2025/8/21.
//

import SwiftUI
import Kingfisher

// MARK: - AttendanceCalendarModalCellView
// AttendanceCalendarModal 뷰에 각각의 멤버 정보를 표시하기 위한 셀 뷰
struct AttendanceCalendarModalCellView: View {
    let memberAttendanceData: AttendanceCalendarModalData
    var body: some View {
        HStack {
            // 프로필 이미지가 설정된 경우, 이미지 표시
            // 설정되지 않은 경우, 기본 이미지 표시
            if let profileImageUrl = memberAttendanceData.profileImageUrl, let url = URL(string: profileImageUrl) {
                KFImage(url)
                    .resizable()
                    .frame(width: 25, height: 25)
                    .clipShape(Circle())
            } else {
                Constants.Images.mainImage
                    .resizable()
                    .frame(width: 25, height: 25)
                    .clipShape(Circle())
            }
            // 별명을 설정한 경우, 별명 표시
            // 설정하지 않은 경우, 이름 표시
            Text("\(memberAttendanceData.nickname ?? memberAttendanceData.name)")
            Spacer()
        }
        .padding()
        .background(Constants.Colors.backgroundColor)
        .overlay(RoundedRectangle(cornerRadius: Constants.CornerRadius.block).stroke(Constants.Colors.primaryColor, lineWidth: Constants.Sizes.borderLineWidth))
        .padding(.horizontal)
        .padding(.vertical, 2)
    }
}

#Preview {
    AttendanceCalendarModalView(dateData: AttendanceDateCellData(date: Date(), isInCurrentMonth: true, isAttended: true))
}
