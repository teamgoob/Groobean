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
                VStack {
                    Spacer().frame(height: 45)
                    Text("목표")
                        .font(.title2)
                        .foregroundColor(Constants.Colors.textColor)
                }
                .padding()
                .padding(.top,20)
                .frame(maxWidth: .infinity)
                .background(Color(Constants.Colors.primaryColor))
                .clipShape(Constants.RoundedCornerShape(radius: Constants.CornerRadius.block, corners: [.bottomLeft, .bottomRight]))
                GoalListView()
            }
            .ignoresSafeArea(edges: .top)
        }    
    }
}

#Preview {
    GoalView()
}
