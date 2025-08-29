//
//  TestButtonView.swift
//  Groobean
//
//  Created by 박선린 on 8/27/25.
//

import SwiftUI

// 버튼을 통해 데이터 통신 테스트하는 메서드
struct TestButtonView: View {
    var body: some View {
        Button {
            Task {
             await GoalManager.shared.fetchMemberProgressQuery(groupID: "TeamGroobean", goalID: "95B0F65E-70F0-4329-805E-D24C3B38D464")
            }
        } label: {
            Text("Hello, World!")
        }
    }
}

#Preview {
    TestButtonView()
}
