//
//  GoalAchievementLeaderBoardView.swift
//  Groobean
//
//  Created by 박선린 on 8/25/25.
//

import SwiftUI
import Kingfisher

// MARK: - 강의 진도 랭킹
struct GoalAchievementLeaderBoardView: View {
    @Environment(\.dismiss) var dismiss
    @State var viewModel: GoalAchievementLeaderBoardViewModel
    @State var isPercentage: Bool = true
    var body: some View {
        ScrollView {
            LazyVStack {
                ForEach(viewModel.rankData) { member in
                    HStack(spacing: 5) {
                        if member.userProgress.completedItems.count != 0 {
                            if member.rank == 1 {
                                Text("1등")
                                    .padding(.leading, 5)
                                    .font(.title2)
                                    .bold()
                                    .foregroundStyle(.yellow)
                            }
                            if member.rank == 2 {
                                Text("2등")
                                    .padding(.leading, 5)
                                    .font(.title2)
                                    .bold()
                                    .foregroundStyle(.gray)
                            }
                            if member.rank == 3 {
                                Text("3등")
                                    .padding(.leading, 5)
                                    .font(.title2)
                                    .bold()
                                    .foregroundStyle(.brown)
                            }
                            
                            if member.rank > 3 {
                                Text("\(member.rank)등")
                                    .padding(.leading, 5)
                                    .font(.caption)
                                    .bold()
                                    .foregroundStyle(.brown)
                            }
                        }
                        ZStack {
                            if let url = member.userData.profileImageUrl {
                                KFImage(URL(string: url))
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 60, height: 60)
                                    .clipShape(Circle())
                            } else {
                                Image("kongdol")
                                    .resizable()
                                    .frame(width: 60, height: 60)
                                    .clipShape(Circle())
                                    .overlay(Circle().stroke(Constants.Colors.primaryColor.opacity(0.7), lineWidth: 0.5))
                            }
                            if member.userProgress.completedItems.count != 0 {
                                if member.rank == 1 {
                                    Image(systemName: "crown.fill")
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: 50, height: 20)
                                        .foregroundStyle(.yellow)
                                        .offset(x: 0, y: -38)
                                }
                                if member.rank == 2 {
                                    Image(systemName: "crown.fill")
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: 50, height: 20)
                                        .foregroundStyle(.gray)
                                        .offset(x: 0, y: -38)
                                }
                                if member.rank == 3 {
                                    Image(systemName: "crown.fill")
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: 50, height: 20)
                                        .foregroundStyle(.brown)
                                        .offset(x: 0, y: -38)
                                }
                            }
                        }
                        .padding()
                        
                        VStack(alignment: .leading, spacing: 10) {
                            Text(member.userData.name)
                            Button {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                    self.isPercentage.toggle()
                                    
                                }
                            }label: {
                                HStack(spacing: 10) {
//                                    if isPercentage {
//                                        Text("\(Double(member.userProgress.completedItems.count) * viewModel.unitPercentage, specifier: "%.0f")%")
//                                            .fontWeight(.bold)
////                                            .foregroundColor(Constants.Colors.textColor)
//                                            .foregroundColor(Double(member.userProgress.completedItems.count) * viewModel.unitPercentage < viewModel.groupGoalPercentage ? .red : Constants.Colors.textColor)
//                                        Text("|")
//                                            .foregroundColor(.gray)
//                                        Text("\(viewModel.groupGoalPercentage, specifier: "%.0f")%")
//                                            .foregroundColor(.gray)
//                                    } else {
//                                        Text("완료: \(member.userProgress.completedItems.count)")
//                                            .fontWeight(.bold)
////                                            .foregroundColor(Constants.Colors.textColor)
//                                            .foregroundColor(member.userProgress.completedItems.count < viewModel.groupGoalInex + 1 ? .red : Constants.Colors.textColor)
//                                        
//                                        Text("|")
//                                            .foregroundColor(.gray)
//                                        Text("목표: \(viewModel.groupGoalInex + 1)")
//                                            .foregroundColor(.gray)
//                                    }
                                    if isPercentage {
                                        if viewModel.goal.groupGoal == nil {
                                            Text("\(Double(member.userProgress.completedItems.count) * viewModel.unitPercentage, specifier: "%.0f")%")
                                                .fontWeight(.bold)
                                                .foregroundColor(Double(member.userProgress.completedItems.count) * viewModel.unitPercentage < viewModel.groupGoalPercentage ? .red : Constants.Colors.textColor)
                                        } else {
                                            Text("\(Double(member.userProgress.completedItems.count) * viewModel.unitPercentage, specifier: "%.0f")%")
                                                .fontWeight(.bold)
                                                .foregroundColor(Double(member.userProgress.completedItems.count) * viewModel.unitPercentage < viewModel.groupGoalPercentage ? .red : Constants.Colors.textColor)
                                            Text("|")
                                                .foregroundColor(.gray)
                                            Text("\(viewModel.groupGoalPercentage, specifier: "%.0f")%")
                                                .foregroundColor(.gray)
                                        }
                                    } else {
                                        if viewModel.goal.groupGoal == nil {
                                            Text("완료: \(member.userProgress.completedItems.count)")
                                                .fontWeight(.bold)
                                                .foregroundColor(member.userProgress.completedItems.count < viewModel.groupGoalInex + 1 ? .red : Constants.Colors.textColor)
                                        } else {
                                            Text("완료: \(member.userProgress.completedItems.count)")
                                                .fontWeight(.bold)
                                                .foregroundColor(member.userProgress.completedItems.count < viewModel.groupGoalInex + 1 ? .red : Constants.Colors.textColor)
                                            
                                            Text("|")
                                                .foregroundColor(.gray)
                                            Text("목표: \(viewModel.groupGoalInex + 1)")
                                                .foregroundColor(.gray)
                                        }
                                    }
                                }
                            }
                        }
                        Spacer()
                        
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal)
                    .padding(.vertical , member.rank > 0 && member.rank < 4 && member.userProgress.completedItems.count != 0 ? 7 : -5)
                    .background(member.id == AuthManager.shared.currentUserData?.id ? Color(Constants.Colors.primaryColor).opacity(0.5) : Color.clear)
                    .cornerRadius(10)
                    
                }
            }
            .padding()
        }
        .refreshable {
            Task { await viewModel.reload() }
        }
        .onAppear {
            if viewModel.rankData.isEmpty {
                Task{
                    await viewModel.reload()
                }
            }
        }
        
        .background(EnableSwipeBack())
        .navigationBarBackButtonHidden(true)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbarBackground(Color(Constants.Colors.primaryColor), for: .navigationBar)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "chevron.left")
                            .foregroundStyle(Constants.Colors.textColor)
                            .font(.system(size: 17, weight: .semibold)) // 아이콘 크기/굵기
                            .frame(width: 36, height: 36)               // 터치 영역 확보
                            .contentShape(Rectangle())                  // 탭 인식 영역 확장
                            .accessibilityLabel("뒤로가기")              // 접근성 라벨
                    }
            }
            
            // MARK: - 가운데: 제목 (principal 위치를 사용하면 가운데 정렬)
            ToolbarItem(placement: .principal) {
                Text(viewModel.goal.title)
                    .font(.headline)          // 제목 폰트
                    .lineLimit(1)             // 한 줄로 제한
                    .truncationMode(.tail)    // 길면 말줄임
                    .accessibilityAddTraits(.isHeader) // 헤더 역할 지정(접근성)
            }
            
            ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        Task {
                         await viewModel.reload()
                        }
                    } label: {
                        Image(systemName: "gobackward")
                            .foregroundStyle(Constants.Colors.textColor)
                            .font(.system(size: 17, weight: .semibold)) // 아이콘 크기/굵기
                            .frame(width: 36, height: 36)               // 터치 영역 확보
                            .contentShape(Rectangle())                  // 탭 인식 영역 확장
                            .accessibilityLabel("새로고침")              // 접근성 라벨
                    }
            }
        }

    }

}


#Preview {
    var test = GoalAchievementLeaderBoardViewModel(goal: Goal.goalDummy1)
    GoalAchievementLeaderBoardView(viewModel: test)
}
