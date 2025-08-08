//
//  PostListView.swift
//  Groobean
//
//  Created by 문주성 on 7/24/25.
//

import SwiftUI

struct PostListView: View {
    @State private var posts: [PostModel] = []
    
    var body: some View {
        NavigationStack {
            ZStack {
                // 배경색
                Color.white
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // 헤더
                    headerView
                    
                    // 게시글 리스트
                    ScrollView {
                        LazyVStack(spacing: 0) {
                            ForEach(posts) { post in
                                NavigationLink(destination: PostDetailView(post: post)) {
                                    PostListCellView(post: post)
                                        .padding(.horizontal, 16)
                                        .padding(.vertical, 12)
                                }
                                .buttonStyle(PlainButtonStyle())
                                
                                Divider()
                                    .padding(.horizontal, 16)
                            }
                        }
                        .padding(.top, 8)
                    }
                    
                    Spacer()
                }
                
                // 플로팅 액션 버튼
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        Button(action: {
                            // 새 게시글 작성 액션
                        }) {
                            Image(systemName: "plus")
                                .font(.title2)
                                .fontWeight(.semibold)
                                .foregroundColor(.white)
                                .frame(width: 56, height: 56)
                                .background(Color.pink)
                                .clipShape(Circle())
                                .shadow(color: .black.opacity(0.2), radius: 4, x: 0, y: 2)
                        }
                        .padding(.trailing, 20)
                        .padding(.bottom, 80) // 하단 네비게이션 위에 위치
                    }
                }
            }
        }
        .onAppear {
            posts = BoardViewPreviewData.sampleGrooBeanPosts
        }
    }
    
    // MARK: - 헤더 뷰
    var headerView: some View {
        VStack(spacing: 0) {
            // 상태바 영역 (실제로는 시스템이 관리)
            Rectangle()
                .fill(Color.clear)
                .frame(height: 24)
            
            // 헤더 타이틀
            HStack {
                Spacer()
                Text("스터디이야기")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.black)
                Spacer()
            }
            .frame(height: 44)
            .background(Color.white)
            
            // 구분선
            Divider()
                .background(Color.gray.opacity(0.3))
        }
    }
}

// MARK: - 게시글 셀 뷰
struct PostListCellView: View {
    let post: PostModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // 상단: 제목과 시간
            HStack {
                Text(post.title)
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(.black)
                    .lineLimit(2)
                
                Spacer()
                
                Text(post.timestamp.timeAgoDisplay())
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            
            // 중간: 설명
            Text(getDescription(for: post))
                .font(.body)
                .foregroundColor(.black)
                .lineLimit(2)
            
            // 하단: 좋아요, 댓글, 조회수
            HStack {
                // 좋아요와 댓글
                HStack(spacing: 16) {
                    HStack(spacing: 4) {
                        Image(systemName: post.isLikedByAuthUser ? "heart.fill" : "heart")
                            .foregroundColor(post.isLikedByAuthUser ? .red : .gray)
                            .font(.caption)
                        Text("\(post.likes)")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                    
                    HStack(spacing: 4) {
                        Image(systemName: "bubble.left")
                            .foregroundColor(.gray)
                            .font(.caption)
                        Text("\(getCommentCount(for: post))")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                }
                
                Spacer()
                
                // 조회수
                Text("조회 \(getViewCount(for: post))")
                    .font(.caption)
                    .foregroundColor(.gray)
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
        return BoardViewPreviewData.getCommentCountForPost(postId: post.postID)
    }
    
    private func getViewCount(for post: PostModel) -> Int {
        switch post.postID {
        case "post1": return 23
        case "post2": return 423
        case "post3": return 1052
        default: return 0
        }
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
