//
//  GroupHomeView.swift
//  Groobean
//
//  Created by 최명수 on 2025/8/7.
//

import SwiftUI

// MARK: - 로그인 상태를 확인하기 위한 임시 HomeView
struct GroupHomeView: View {
    var body: some View {
        VStack {
            Text("User ID: " + (AuthManager.shared.currentUserData?.id ?? "No User Data"))
            Text("User Name: " + (AuthManager.shared.currentUserData?.name ?? "No User Data"))
            Text("User Email: " + (AuthManager.shared.currentUserData?.email ?? "No User Data"))
            Text("Current Group ID: " + (AuthManager.shared.currentUserData?.selectedGroupId ?? "No Group ID"))
            Text("Current Group Name: " + (GroupManager.shared.currentGroupData?.name ?? "No Group Name"))
            Button {
                Task {
                    await AuthManager.shared.signOut()
                }
            } label: {
                Text("로그아웃")
                    .padding()
            }
            Button {
                Task {
                    await AttendanceManager.shared.deleteAttendanceData(userId: AuthManager.shared.currentUserData?.id ?? "", groupId: AuthManager.shared.currentUserData?.selectedGroupId ?? "testGroupId")
                }
            } label: {
                Text("출석 데이터 삭제")
                    .padding()
            }
        }
    }
}

#Preview {
    GroupHomeView()
}
