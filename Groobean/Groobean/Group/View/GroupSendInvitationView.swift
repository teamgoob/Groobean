//
//  GroupSendInvitationView.swift
//  Groobean
//
//  Created by 최명수 on 2025/10/3.
//

import SwiftUI

struct GroupSendInvitationView: View {
    @Environment(\.hideFloatingTabBar) var hideFloatingTabBar
    var body: some View {
        Button {
            hideFloatingTabBar.wrappedValue.toggle()
        } label: {
            Text("플로팅 탭바 토글")
        }
    }
}

#Preview {
    GroupSendInvitationView()
}
