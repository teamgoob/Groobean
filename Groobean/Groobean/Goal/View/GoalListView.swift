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
                            // 목표 리스트 셀 뷰
                            HStack {
                                // 목표 제목 및 목표 생성 날짜
                                VStack(alignment: .leading, spacing: 6) {
                                    // 목표 제목
                                    Text(viewModel.goals[index].title)
                                        .foregroundStyle(Constants.Colors.textColor)
                                        .font(.headline)
                                        .fontWeight(.bold)
                                        .background(Constants.Colors.backgroundColor)
                                    // 목표 생성 날짜
                                    Text(DateFormatter.pendingSchedule.string(from: viewModel.goals[index].createdAt))
                                        .foregroundStyle(Constants.Colors.textColor.opacity(0.5))
                                        .font(.subheadline)
                                        .background(Constants.Colors.backgroundColor)
                                }
                                .padding(.leading, 4)
                                Spacer()
                                // 세부 목표 버튼
                                NavigationLink {
                                    if let i = viewModel.getGoalAndUserData(index: index) {
                                        GoalAchievementDetailView(
                                            viewModel:
                                                GoalAchievementDetailViewModel(goal: viewModel.goals[index],userProgressData: $viewModel.userData[i]),updateUserProgressData: viewModel.updateUserProgressAfterfunc, updateGoalData: viewModel.afterGoalUpdate)
                                    }
                                } label: {
                                    VStack(spacing: 6) {
                                        Image(systemName: "list.bullet")
                                            .resizable()
                                            .frame(width: 20, height: 15)
                                            .foregroundStyle(Constants.Colors.tintColor.opacity(0.7))
                                        Text("세부 목표")
                                            .foregroundStyle(Constants.Colors.textColor.opacity(0.7))
                                            .font(.caption)
                                            .fontWeight(.bold)
                                    }
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 12)
                                    .background(Constants.Colors.primaryColor)
                                    .clipShape(RoundedRectangle(cornerRadius: Constants.CornerRadius.longButton))
                                }
                                
                                // 순위표 버튼
                                NavigationLink {
                                    GoalAchievementLeaderBoardView(viewModel: GoalAchievementLeaderBoardViewModel(goal: viewModel.goals[index]))
                                } label: {
                                    VStack(spacing: 6) {
                                        Image(systemName: "crown.fill")
                                            .resizable()
                                            .frame(width: 20, height: 15)
                                            .foregroundStyle(Constants.Colors.primaryColor)
                                        Text("순위표")
                                            .foregroundStyle(Constants.Colors.primaryColor)
                                            .font(.caption)
                                            .fontWeight(.bold)
                                    }
                                    .padding(.horizontal, 18)
                                    .padding(.vertical, 12)
                                    .background(Constants.Colors.tintColor)
                                    .clipShape(RoundedRectangle(cornerRadius: Constants.CornerRadius.longButton))
                                }
                                
                            }
                            .padding(.horizontal)
                            .padding(.vertical)
                            .background(Constants.Colors.backgroundColor)
                            .overlay(RoundedRectangle(cornerRadius: Constants.CornerRadius.block).stroke(Constants.Colors.primaryColor, lineWidth: Constants.Sizes.borderLineWidth))
                            // MARK: -------------- 기존 코드 ----------------
                            //                                VStack {
                            //                                    Text(viewModel.goals[index].title)
                            //                                        .foregroundStyle(Constants.Colors.textColor)
                            //                                        .font(.headline)
                            //                                        .padding(.vertical, 10)
                            //                                        .background(Constants.Colors.backgroundColor)
                            //                                    HStack(spacing: 20) {
                            //                                        NavigationLink {
                            //                                            GoalAchievementLeaderBoardView(viewModel: GoalAchievementLeaderBoardViewModel(goal: viewModel.goals[index]))
                            //                                        } label: {
                            //                                            Text("순위표")
                            //                                                .foregroundStyle(Constants.Colors.textColor)
                            //                                                .frame(maxWidth: .infinity)
                            //                                                .padding(.horizontal, 10)
                            //                                                .padding(.vertical, 5)
                            //                                                .background(Constants.Colors.primaryColor)
                            //                                                .clipShape(RoundedRectangle(cornerRadius: Constants.CornerRadius.smallButton))
                            //                                        }
                            //
                            //                                        NavigationLink {
                            //                                            if let i = viewModel.getGoalAndUserData(index: index) {
                            //                                                GoalAchievementDetailView(
                            //                                                    viewModel:
                            //                                                        GoalAchievementDetailViewModel(goal: viewModel.goals[index],userProgressData: $viewModel.userData[i]),updateUserProgressData: viewModel.updateUserProgressAfterfunc, updateGoalData: viewModel.afterGoalUpdate)
                            //                                            }
                            //                                        } label: {
                            //                                            Text("세부 목표")
                            //                                                .foregroundStyle(Constants.Colors.textColor)
                            //                                                .frame(maxWidth: .infinity)
                            //                                                .padding(.horizontal, 10)
                            //                                                .padding(.vertical, 5)
                            //                                                .background(Constants.Colors.primaryColor)
                            //                                                .clipShape(RoundedRectangle(cornerRadius: Constants.CornerRadius.smallButton))
                            //                                        }
                            //                                    }
                            //                                    .background(Constants.Colors.backgroundColor)
                            //                                }
                            //                                .frame(maxWidth: .infinity)
                            //                                .padding()
                            //                                .overlay(RoundedRectangle(cornerRadius: Constants.CornerRadius.block).stroke(Constants.Colors.primaryColor, lineWidth: Constants.Sizes.borderLineWidth))
                            //                                .padding(.vertical, 10)
                            //                                .padding(.horizontal, 5)
                            // MARK: ^^^^^^^^^^ 기존 코드 ^^^^^^^^^^^^
                        }
                    }
                }
                .padding(.top, 20)
                .padding(.bottom, 110)
                .padding(.horizontal)
            }
            .scrollIndicators(.hidden)
        }
                .onChange(of: AuthManager.shared.currentUserData?.selectedGroupId) {
                    viewModel.refresh()
                }
                .refreshable {
                    viewModel.refresh()
                }
    }
}

#Preview {
    GoalListView(viewModel: .constant(GoalListViewModel()))
}
