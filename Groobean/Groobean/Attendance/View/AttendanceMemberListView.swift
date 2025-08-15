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
    var body: some View {
        // 순위 정보 배열을 이용하여 리스트 생성
        // 순위 정보를 AttendanceMemberCellView에 전달
        ScrollView {
            ForEach(AttendanceMemberListData.sampleData) { data in
                AttendanceMemberCellView(memberAttendanceData: data)
            }
        }
    }
}

#Preview {
    AttendanceView()
}
