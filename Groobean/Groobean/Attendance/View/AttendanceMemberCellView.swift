//
//  AttendanceMemberCellView.swift
//  Groobean
//
//  Created by 최명수 on 2025/8/15.
//

import SwiftUI
import Kingfisher

// MARK: - AttendanceMemberCell 뷰
// 출석 순위표에 표시될 각각의 셀
struct AttendanceMemberCellView : View {
    // 표시할 데이터 저장
    let memberAttendanceData: AttendanceMemberListData
    
    var body: some View {
        HStack {
            // 사용자의 순위 표시
            Text("\(memberAttendanceData.rank)")
                .frame(width: 25, height: 25)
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
            // 출석한 날짜 수 표시
            Text("\(memberAttendanceData.attendanceCount)일 출석")
        }
        .padding()
        .background(Constants.Colors.backgroundColor)
        .overlay(RoundedRectangle(cornerRadius: Constants.CornerRadius.block).stroke(Constants.Colors.primaryColor, lineWidth: Constants.Sizes.borderLineWidth))
        .padding(.horizontal)
        .padding(.vertical, 2)
    }
}

#Preview {
    AttendanceView()
}
