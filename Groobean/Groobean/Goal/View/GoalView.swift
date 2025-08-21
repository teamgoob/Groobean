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
                    Text("목표")
                        .font(.title3)
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity)
                        .background(Constants.Colors.primaryColor)    
                }
                .padding(.top, 65)
                .padding(.bottom, 15)
                .padding(.horizontal, 35)
                .background(Constants.Colors.primaryColor)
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
