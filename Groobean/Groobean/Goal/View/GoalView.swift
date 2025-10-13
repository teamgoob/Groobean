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
    @State var viewModel = GoalListViewModel()
    @State var groupGoalListNotPrefix: Bool = false

    //    @State var detail
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                VStack(alignment: .center) {
//                    Spacer()
//                        .frame(height: 120)
                    Button {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                            groupGoalListNotPrefix.toggle()
                        }
                    } label: {
                        VStack(alignment: .leading, spacing: 2) {
                            HStack(spacing: 0) {
                                Image(systemName: "flag.fill")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 12, height: 12)
                                    .foregroundStyle(Constants.Colors.redColor)
                                
                                Text("세부목표 내역")
                                    .font(.subheadline)
                                    .bold()
                                    .foregroundStyle(Constants.Colors.textColor)
                                    
                            }
                            .padding(.bottom, 5)
                            if viewModel.isGroupGoalCehcking() == true {
                                if groupGoalListNotPrefix == false {
                                    ForEach(viewModel.goals.prefix(viewModel.returnIsGroupGoalPrefix3Count())) { goal in
                                        if goal.groupGoal != nil {
                                            Text("\(goal.title) - \(viewModel.returnDetailGoal(goal: goal) ?? "")")
                                                .font(.caption)
                                                .bold()
                                                .foregroundStyle(Constants.Colors.textColor)
                                        }
                                    }
                                    if viewModel.returnIsGroupGoalCount() > 3 {
                                        Text("...더보기")
                                            .font(.caption)
                                            .bold()
                                            .foregroundStyle(Constants.Colors.lightGrayColor)
                                    }
                                } else {
                                    ForEach(viewModel.goals) { goal in
                                        if goal.groupGoal != nil {
                                            Text("\(goal.title) - \(viewModel.returnDetailGoal(goal: goal) ?? "")")
                                                .font(.caption)
                                                .bold()
                                                .foregroundStyle(Constants.Colors.textColor)
                                        }
                                    }
                                }
                                
                            } else {
                                Text("현재 세부 목표가 없습니다.")
                                    .font(.caption)
                                    .bold()
                                    .foregroundStyle(Constants.Colors.lightGrayColor)
                            }
                        }
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Constants.Colors.backgroundColor)
                        .cornerRadius(Constants.CornerRadius.block)
                        .shadow(color: Color.black.opacity(0.25), radius: 4, x: 0, y: 2)
                        .padding(.horizontal)
                        .padding(.horizontal)
                        .padding(.bottom)
                        .padding(.bottom)
                    }
                    .disabled(viewModel.returnIsGroupGoalCount() > 3 ? false : true)
                    
                }
                .padding(.top, 120)
                .frame(maxWidth: .infinity)
                .background(Constants.Colors.primaryColor)
                .clipShape(Constants.RoundedCornerShape(radius: Constants.CornerRadius.block, corners: [.bottomLeft, .bottomRight]))
                GoalListView(viewModel: $viewModel)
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
//            if GroupManager.shared.currentGroupData?.ownerId == AuthManager.shared.currentUser?.uid {
//                ToolbarItem(placement: .topBarTrailing) {
//                    Button {
//                        print("선택누름")
//                    } label: {
//                        Text("선택")
//                            .font(.title3)
//                            .foregroundStyle(Constants.Colors.textColor)
//                    }
//                }
//            }
        }
    }
}

#Preview {
    GoalView()
}
