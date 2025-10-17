//
//  GoalView.swift
//  Groobean
//
//  Created by 박선린 on 8/11/25.
//

import SwiftUI

struct GoalListView: View {
    
//    @State var viewModel = GoalListViewModel()
    @Binding var viewModel: GoalListViewModel
    
    var body: some View {
                ScrollView {
                    LazyVStack {
                        if let msg = viewModel.errorMessage {    // 에러 메시지 표시
                            Text(msg).foregroundStyle(Constants.Colors.redColor)
                        }
                        if viewModel.goals.isEmpty, viewModel.errorMessage == nil, !viewModel.isLoading {
                            Text("목표가 없습니다.")
                                .foregroundStyle(.secondary)
                        }
                        
                        ForEach(viewModel.goals.indices, id: \.self) { index in
                                VStack {
                                    Text(viewModel.goals[index].title)
                                        .foregroundStyle(Constants.Colors.textColor)
                                        .font(.headline)
                                        .padding(.vertical, 10)
                                        .background(Constants.Colors.backgroundColor)
                                    HStack(spacing: 20) {
                                        NavigationLink {
                                            GoalAchievementLeaderBoardView(viewModel: GoalAchievementLeaderBoardViewModel(goal: viewModel.goals[index]))
                                        } label: {
                                            Text("순위표")
                                                .foregroundStyle(Constants.Colors.textColor)
                                                .frame(maxWidth: .infinity)
                                                .padding(.horizontal, 10)
                                                .padding(.vertical, 5)
                                                .background(Constants.Colors.primaryColor)
                                                .clipShape(RoundedRectangle(cornerRadius: Constants.CornerRadius.smallButton))
                                        }
                                        
                                        NavigationLink {
                                            if let i = viewModel.getGoalAndUserData(index: index) {
                                                GoalAchievementDetailView(
                                                    viewModel:
                                                        GoalAchievementDetailViewModel(goal: viewModel.goals[index],userProgressData: $viewModel.userData[i]),updateUserProgressData: viewModel.updateUserProgressAfterfunc, updateGoalData: viewModel.afterGoalUpdate)
                                            }
                                        } label: {
                                            Text("세부 목표")
                                                .foregroundStyle(Constants.Colors.textColor)
                                                .frame(maxWidth: .infinity)
                                                .padding(.horizontal, 10)
                                                .padding(.vertical, 5)
                                                .background(Constants.Colors.primaryColor)
                                                .clipShape(RoundedRectangle(cornerRadius: Constants.CornerRadius.smallButton))
                                        }
                                    }
                                    .background(Constants.Colors.backgroundColor)
                                }
                                .frame(maxWidth: .infinity)
                                .padding()
                                .overlay(RoundedRectangle(cornerRadius: Constants.CornerRadius.block).stroke(Constants.Colors.primaryColor, lineWidth: Constants.Sizes.borderLineWidth))
                                .padding(.vertical, 10)
                                .padding(.horizontal, 5)
                            }
                    }
                    .padding(.top, 20)
                    .padding(.bottom, 110)
                    .padding(.horizontal)
                }
                .scrollIndicators(.hidden)
                .onChange(of: AuthManager.shared.currentUserData?.selectedGroupId) {
                    viewModel.refresh()
                }
                .refreshable {
                    viewModel.refresh()
                }
                .overlay(
                    VStack {
                        Spacer()
                        HStack {
                            Spacer()
                            NavigationLink {
                                CreatingGoalView(updateGoalData: viewModel.afterGoalUpdate)
                            } label: {
                                Image(systemName: "plus")
                                    .font(.title2)
                                    .fontWeight(.semibold)
                                    .foregroundColor(.white)
                                    .frame(width: 56, height: 56)
                                    .background(Constants.Colors.primaryColor)
                                    .clipShape(Circle())
                                    .shadow(color: .black.opacity(0.2), radius: 4, x: 0, y: 2)
                            }
                            .padding(.trailing, 20)
                            .padding(.bottom, 150) // 플로팅 탭바 위에 위치
                        }
                    }
                )
                .background(Color.white)
    }
}

#Preview {
    GoalListView(viewModel: .constant(GoalListViewModel()))
}
