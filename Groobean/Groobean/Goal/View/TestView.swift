//
//  임시뷰.swift
//  Groobean
//
//  Created by 박선린 on 8/11/25.
//

import SwiftUI
import FirebaseFirestore

struct TestView: View {
    @State var toggle: Bool = true
//    var test = GoalListViewModel()
    var body: some View {
        NavigationStack {
            VStack {
                Button {
                    Task {
                        let groupID = GoalManager.shared.testGroupID
                        let _ = await GoalManager.shared.uploadGoalData(groupId: groupID, goal: Goal.goalDummy1)
                        let _ = await GoalManager.shared.uploadGoalData(groupId: groupID, goal: Goal.goalDummy2)
                        let _ = await GoalManager.shared.uploadGoalData(groupId: groupID, goal: Goal.goalDummy3)
                        let _ = await GoalManager.shared.uploadGoalData(groupId: groupID, goal: Goal.goalDummy4)
                    }
                } label: {
                    Text("더미 데이터 업로드 버튼")
                        .font(.title)
                }
                GoalListView()
                    .padding()
            }
        }
    }
}

#Preview {
    TestView()
}
