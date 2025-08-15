//
//  GroupHomeView.swift
//  Groobean
//
//  Created by 최명수 on 2025/8/7.
//

import SwiftUI

struct GroupHomeView: View {
    var body: some View {
        VStack {
            Text("User ID: " + (AuthManager.shared.currentUserData?.id ?? "No User Data"))
            Text("User Name: " + (AuthManager.shared.currentUserData?.name ?? "No User Data"))
            Text("User Email: " + (AuthManager.shared.currentUserData?.email ?? "No User Data"))
            Button {
                Task {
                    await AuthManager.shared.signOut()
                }
            } label: {
                Text("로그아웃")
                    .padding()
            }
        }
    }
}

#Preview {
    GroupHomeView()
}
