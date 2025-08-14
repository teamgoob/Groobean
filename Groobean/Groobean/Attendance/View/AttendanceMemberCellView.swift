//
//  AttendanceMemberCellView.swift
//  Groobean
//
//  Created by 최명수 on 2025/8/15.
//

import SwiftUI
import Kingfisher

struct AttendanceMemberCellView : View {
    let memberAttendanceData: AttendanceMemberListData
    
    var body: some View {
        HStack {
            Text("\(memberAttendanceData.rank)")
                .frame(width: 25, height: 25)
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
            Text("\(memberAttendanceData.nickname ?? memberAttendanceData.name)")
            Spacer()
            Text("\(memberAttendanceData.attendanceCount)일 출석")
        }
        .padding()
        .background(Constants.Colors.backgroundColor)
        .overlay(RoundedRectangle(cornerRadius: Constants.CornerRadius.block).stroke(Constants.Colors.primaryColor, lineWidth: 1))
        .padding(.horizontal)
        .padding(.vertical, 2)
    }
}

#Preview {
    AttendanceView()
}
