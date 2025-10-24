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
                    Button {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                            groupGoalListNotPrefix.toggle()
                        }
                    } label: {
                        VStack(alignment: .leading, spacing: 2) {
                            HStack {
                                Image(systemName: "bookmark.fill")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 15, height: 15)
                                    .foregroundStyle(Constants.Colors.lightGrayColor)
                                
                                Text("세부목표")
                                    .font(.headline)
                                    .foregroundStyle(Constants.Colors.textColor)
                                Spacer()
                                    
                            }
                            .padding(.bottom, 5)
                            if viewModel.isGroupGoalCehcking() == true {
                                if groupGoalListNotPrefix == false {
                                    ForEach(viewModel.goals.prefix(viewModel.returnIsGroupGoalPrefix3Count())) { goal in
                                        if goal.groupGoal != nil, let detailGoal = viewModel.returnDetailGoal(goal: goal) {
                                            GeometryReader { geo in
                                                let totalWidth = geo.size.width
                                                
                                                HStack {
                                                    Text(goal.title)
                                                        .font(.caption)
                                                        .bold()
                                                        .foregroundStyle(Constants.Colors.textColor)
                                                        .lineLimit(1)
                                                        .frame(width: totalWidth * 0.25, alignment: .leading)
                                                    Divider()
                                                        .frame(height: 15) // 높이 설정
                                                        .frame(width: 1.5)   // 세로선 두께 설정
                                                        .background(Color.black)
                                                        .frame(width: totalWidth * 0.05)
                                                    Text(detailGoal)
                                                        .font(.caption)
                                                        .bold()
                                                        .foregroundStyle(Constants.Colors.textColor)
                                                        .lineLimit(1)
                                                        .frame(width: totalWidth * 0.7, alignment: .leading)
                                                }
                                                
                                                
                                            }
                                            .frame(height: 20)
                                            .frame(maxWidth: .infinity)
                                            .padding(.horizontal, 15)
                                            .padding(.top, 7)
                                            
                                        }
                                    }
                                    if viewModel.returnIsGroupGoalCount() > 3 {
                                        HStack {
                                            Spacer()
                                            Image(systemName: "chevron.down")
                                                .foregroundStyle(Constants.Colors.lightGrayColor)
                                                .frame(width: 10, height: 10)
                                            Spacer()
//                                            Divider()
//                                            Text("더보기")
//                                                .font(.system(size: 8))
//                                                .bold()
//                                                .foregroundStyle(Constants.Colors.lightGrayColor)
//                                                .padding(.horizontal, 20)
                                        }
                                        .padding(.top, 7)
                                        .frame(maxHeight: .infinity)
                                        .frame(height: 10)
                                    }
                                } else {
                                    ForEach(viewModel.goals) { goal in
                                        if goal.groupGoal != nil, let detailGoal = viewModel.returnDetailGoal(goal: goal) {
                                            GeometryReader { geo in
                                                let totalWidth = geo.size.width
                                                
                                                HStack {
                                                    Text(goal.title)
                                                        .font(.caption)
                                                        .bold()
                                                        .foregroundStyle(Constants.Colors.textColor)
                                                        .lineLimit(1)
                                                        .frame(width: totalWidth * 0.25, alignment: .leading)
                                                    Divider()
                                                        .frame(height: 15) // 높이 설정
                                                        .frame(width: 1.5)   // 세로선 두께 설정
                                                        .background(Color.black)
                                                        .frame(width: totalWidth * 0.05)
                                                    Text(detailGoal)
                                                        .font(.caption)
                                                        .bold()
                                                        .foregroundStyle(Constants.Colors.textColor)
                                                        .lineLimit(1)
                                                        .frame(width: totalWidth * 0.7, alignment: .leading)
                                                }
                                                
                                            }
                                            .frame(height: 20)
                                            .padding(.horizontal, 15)
                                            .padding(.top, 7)
                                            
                                        }
                                    }
                                    if viewModel.returnIsGroupGoalCount() > 3 {
                                        HStack {
                                            Spacer()
                                            Image(systemName: "chevron.up")
                                                .foregroundStyle(Constants.Colors.lightGrayColor)
                                                .frame(width: 10, height: 10)
                                            Spacer()
//                                            Divider()
//                                            Text("더보기")
//                                                .font(.system(size: 8))
//                                                .bold()
//                                                .foregroundStyle(Constants.Colors.lightGrayColor)
//                                                .padding(.horizontal, 20)
                                        }
                                        .padding(.top, 7)
                                        .frame(maxHeight: .infinity)
                                        .frame(height: 10)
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
    GoalView()
}
