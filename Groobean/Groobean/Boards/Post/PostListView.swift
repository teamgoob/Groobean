//
//  PostListView.swift
//  Groobean
//
//  Created by 문주성 on 7/24/25.
//

import SwiftUI

struct PostListView: View {
    @StateObject private var viewModel = PostListViewModel()
    private let headerHeight: CGFloat = 130
    
    var body: some View {
        NavigationStack {

            ZStack {
                // 배경색
                Constants.Colors.backgroundColor
                    .ignoresSafeArea()
                
                ZStack(alignment: .top) {
                    // 게시글 리스트 (헤더 높이만큼 상단 패딩을 줘 초기 위치 확보)
                    ScrollView {
                        LazyVStack(spacing: 0) {
                            ForEach(viewModel.posts) { post in
                                NavigationLink(destination: PostDetailView(post: post)) {
                                    PostListCellView(post: post, viewModel: viewModel)
                                        .padding(.horizontal, 16)
                                        .padding(.vertical, 12)
                                }
                                .buttonStyle(PlainButtonStyle())
                                Divider()
                                    .padding(.horizontal, 16)
                                    .background(Constants.Colors.lightGrayColor.opacity(0.3))
                            }
                        }
                        .padding(.top, 70)
                    }
                }
                .overlay(alignment: .top) {
                    // 상단 초록색 헤더 영역 (ScheduleListView 스타일) - 전체 너비/안전영역 덮기
                    ZStack {
                        Constants.Colors.primaryColor
                        headerView
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: headerHeight)
                    .clipShape(Constants.RoundedCornerShape(radius: Constants.CornerRadius.block, corners: [.bottomLeft, .bottomRight]))
                    .ignoresSafeArea(edges: .top)
                }
                
                // 플로팅 액션 버튼
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        NavigationLink(destination: PostEditingView(onPostCreated: { newPost in
                            viewModel.addNewPost(newPost)
                        })) {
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
                        .padding(.bottom, 80) // 하단 네비게이션 위에 위치
                    }
                }
            }
        }
        .customBackButton()
        .alert("오류", isPresented: $viewModel.showError) {
            Button("확인") { }
        } message: {
            Text(viewModel.errorMessage ?? "알 수 없는 오류가 발생했습니다.")
        }
    }
    
    // MARK: - 헤더 뷰
    var headerView: some View {
        VStack {
            Spacer().frame(height: 45)
            Text("스터디이야기")
                .font(.title2)
                .foregroundColor(Constants.Colors.textColor)
        }
    }
}

// MARK: - 게시글 셀 뷰
struct PostListCellView: View {
    let post: PostModel
    @ObservedObject var viewModel: PostListViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // 상단: 제목과 시간
            HStack {
                Text(post.title)
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(Constants.Colors.textColor)
                    .lineLimit(1)
                
                Spacer()
                
                Text(post.timestamp.timeAgoDisplay())
                    .font(.caption)
                    .foregroundColor(Constants.Colors.lightGrayColor)
            }
            
            // 중간: 설명
            Text(getDescription(for: post))
                .font(.body)
                .foregroundColor(Constants.Colors.textColor)
                .lineLimit(1)
            
            // 하단: 좋아요, 댓글, 조회수
            HStack {
                // 좋아요와 댓글
                HStack(spacing: 16) {
                    Button(action: {
                        viewModel.toggleLike(for: post.postID)
                    }) {
                        HStack(spacing: 4) {
                            Image(systemName: post.isLikedByAuthUser ? "heart.fill" : "heart")
                                .foregroundColor(post.isLikedByAuthUser ? Constants.Colors.redColor : Constants.Colors.lightGrayColor)
                                .font(.caption)
                            Text("\(post.likes)")
                                .font(.caption)
                                .foregroundColor(Constants.Colors.lightGrayColor)
                        }
                    }
                    .buttonStyle(PlainButtonStyle())
                    
                    HStack(spacing: 4) {
                        Image(systemName: "bubble.left")
                            .foregroundColor(Constants.Colors.lightGrayColor)
                            .font(.caption)
                        Text("\(getCommentCount(for: post))")
                            .font(.caption)
                            .foregroundColor(Constants.Colors.lightGrayColor)
                    }
                }
                
                Spacer()
                
                // 조회수
                Text("조회 \(getViewCount(for: post))")
                    .font(.caption)
                    .foregroundColor(Constants.Colors.lightGrayColor)
            }
        }
        .padding(.vertical, 4)
    }
    
    // MARK: - 헬퍼 메서드들
    private func getDescription(for post: PostModel) -> String {
        // 실제 포스트 내용에서 앞부분을 가져옴
        let content = post.caption
        
        // 줄바꿈을 공백으로 변경하여 한 줄로 만들기
        let singleLineContent = content.replacingOccurrences(of: "\n", with: " ")
        
        // 연속된 공백을 하나로 줄이기
        let cleanedContent = singleLineContent.replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
        
        // 최대 길이 설정 (약 50자)
        let maxLength = 50
        
        if cleanedContent.count <= maxLength {
            return cleanedContent
        } else {
            // maxLength까지 자르고 "..." 추가
            let index = cleanedContent.index(cleanedContent.startIndex, offsetBy: maxLength)
            return String(cleanedContent[..<index]) + "..."
        }
    }
    
    private func getCommentCount(for post: PostModel) -> Int {
        return viewModel.getCommentCount(for: post.postID)
    }
    
    private func getViewCount(for post: PostModel) -> Int {
        return viewModel.getViewCount(for: post.postID)
    }
}

// MARK: - 하단 탭 열거형 
enum BottomTab: CaseIterable {
    case home, board, progress, schedule, settings
    
    var title: String {
        switch self {
        case .home: return "HOME"
        case .board: return "게시판"
        case .progress: return "진도"
        case .schedule: return "일정"
        case .settings: return "설정"
        }
    }
}

#Preview {
    PostListView()
        .previewDisplayName("PostListView")
}
