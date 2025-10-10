//
//  임시뷰.swift
//  Groobean
//
//  Created by 박선린 on 8/11/25.
//

import SwiftUI
import FirebaseFirestore

struct GoalView: View {
    @State var toggle: Bool = true

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Constants.Colors.primaryColor
                    .frame(maxWidth: .infinity)
                    .frame(height: 110)
                    .clipShape(Constants.RoundedCornerShape(radius: Constants.CornerRadius.block, corners: [.bottomLeft, .bottomRight]))
                
                GoalListView()
            }
        }
        .ignoresSafeArea(edges: .top)
        .ignoresSafeArea(edges: .bottom)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("목표")
                    .font(.title2)
                    .foregroundStyle(Constants.Colors.textColor)
            }
        }
    }
}

#Preview {
    GoalView()
}
