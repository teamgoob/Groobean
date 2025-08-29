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
    
    var body: some View {
        VStack {
            if viewModel.loadingState == .loading {
                VStack {
                    Spacer()
                    ProgressView()
                    Text("그룹 멤버 정보 불러오는 중...")
                        .font(.caption)
                        .foregroundStyle(Constants.Colors.textColor)
                        .padding()
                    Spacer()
                }
            } else {
                ScrollView {
                    VStack {
//                        ForEach(viewModel.ranked) { member in
                        ForEach(1...10, id: \.self) { member in //테스트용
                            HStack {
                                if member == 1 { // 테스트용
//                                if member.profileImageURL == nil {
                                    Image("kongdol")
                                    .resizable()
                                    .frame(width: 70, height: 70)
                                    .clipShape(Circle())
                                    .overlay(Circle().stroke(Color.black.opacity(0.3), lineWidth: 0.5))
                                } else {
                                    KFImage(URL(string: "https://search.pstatic.net/common/?src=http%3A%2F%2Fimgnews.naver.net%2Fimage%2F5820%2F2025%2F07%2F01%2F0000124995_001_20250701104818306.jpg&type=sc960_832"))
                                        .resizable()
                                        .scaledToFill() // 또는 .scaledToFit()
                                        .frame(width: 70, height: 70)
                                        .clipShape(Circle())
                                }
                                
                                VStack {
                                    
                                    Text(viewModel.goal.sectionItemCount.description)
                                }
                                
                            }
                        }
                    }
                }
            }
        }
        .task {
            await viewModel.fetchMemberProgressQuery()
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
                            .foregroundStyle(Color(.black))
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
        
        }

    }

}


#Preview {
    GoalAchievementLeaderBoardView(viewModel: GoalAchievementLeaderBoardViewModel(goal: Goal.goalDummy1))
}
