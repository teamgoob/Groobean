//
//  PostDetailView.swift
//  Groobean
//
//  Created by 문주성 on 7/24/25.
//

import SwiftUI
import Kingfisher

struct BoardDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var viewModel: BoardListViewModel
    @State private var post: PostModel
    @State private var commentCount: Int = 0
    @State private var isLoading = false
    @State private var showingActionSheet = false
    @State private var showingEditView = false
    @State private var showingImageViewer: FullScreenImageViewer? = nil
    @State private var isKeyboardVisible = false

    private let groupId: String = "TeamGroobean"
    
    init(post: PostModel, viewModel: BoardListViewModel) {
        self._post = State(initialValue: post)
        self.viewModel = viewModel
        self._commentCount = State(initialValue: post.commentCount)
    }
    
    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {

                // 더보기 버튼 (게시글 작성자만 표시)
                if let currentUser = AuthManager.shared.currentUser,
                   currentUser.uid == post.ownerUid {
                    HStack {
                        Spacer()
                        
                        Button(action: {
                            showingActionSheet = true
                        }) {
                            Image(systemName: "ellipsis")
                                .font(.title2)
                                .foregroundColor(Constants.Colors.tintColor)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                }
                
                // 프로필 헤더
                HStack(alignment: .top, spacing: 12) {
                    CircularProfileImageView(profileImageUrl: post.user?.profileImageUrl, size: .medium)
                    
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text(post.user?.username ?? "Unknown User")
                                .font(.headline)
                                .fontWeight(.bold)
                                .foregroundColor(Constants.Colors.textColor)
                        }
                        
                        HStack {
                            Text(post.timestamp.timeAgoDisplay())
                                .font(.caption)
                                .foregroundColor(Constants.Colors.lightGrayColor)
                            
                            Text("조회 \(max(0, post.viewCount))")
                                .font(.caption)
                                .foregroundColor(Constants.Colors.lightGrayColor)
                        }
                    }
                    
                    Spacer()
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 16)
                
                // 본문 내용
                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 8) {
                        // 제목
                        HStack(alignment: .top, spacing: 8) {
                            // 공지사항일 때만 아이콘 표시
                            if post.category == "공지사항" {
                                Image(systemName: "megaphone")
                                    .font(.caption)
                                    .foregroundColor(Constants.Colors.backgroundColor)
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 4)
                                    .background(Constants.Colors.redColor)
                                    .cornerRadius(Constants.CornerRadius.smallButton)
                            }
                            
                            Text(post.title)
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(Constants.Colors.textColor)
                                .lineLimit(2)
                        }
                    }
                    .padding(.horizontal, 16)
                    
                    // 이미지 갤러리
                    if let imageUrls = post.imageUrls, !imageUrls.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                ForEach(imageUrls, id: \.self) { imageUrl in
                                    KFImage(URL(string: imageUrl))
                                        .placeholder {
                                            Rectangle()
                                                .fill(Constants.Colors.lightGrayColor.opacity(0.3))
                                                .frame(width: 200, height: 200)
                                                .cornerRadius(Constants.CornerRadius.block)
                                                .overlay(
                                                    ProgressView()
                                                        .progressViewStyle(CircularProgressViewStyle())
                                                        .scaleEffect(0.8)
                                                )
                                        }
                                        .resizable()
                                        .aspectRatio(contentMode: .fill)
                                        .frame(width: 200, height: 200)
                                        .clipped()
                                        .cornerRadius(Constants.CornerRadius.block)
                                        .onTapGesture {
                                            showingImageViewer = FullScreenImageViewer(
                                                imageUrls: post.imageUrls ?? [],
                                                selectedImageUrl: imageUrl
                                            )
                                        }
                                }
                            }
                            .padding(.horizontal, 16)
                        }
                        .padding(.vertical, 12)
                    }
                    
                    // 본문 내용
                    VStack(alignment: .leading, spacing: 8) {
                        Text(post.caption)
                            .font(.body)
                            .foregroundColor(Constants.Colors.textColor)
                            .lineSpacing(4)
                    }
                    .padding(.horizontal, 16)
                    
                    // 좋아요 버튼
                    HStack {
                        Button(action: {
                            viewModel.toggleLike(for: post.postID)
                        }) {
                            HStack(spacing: 8) {
                                Image(systemName: post.isLikedByAuthUser ? "heart.fill" : "heart")
                                    .foregroundColor(post.isLikedByAuthUser ? Constants.Colors.redColor : Constants.Colors.tintColor)
                                    .font(.title3)
                                
                                Text("\(post.likes)")
                                    .font(.body)
                                    .foregroundColor(Constants.Colors.textColor)
                            }
                        }
                        .disabled(isLoading)
                        
                        Spacer()
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                }
                
                // 구분선
                Divider()
                    .padding(.horizontal, 16)
                    .padding(.vertical, 16)
                
                // 댓글 헤더
                HStack {
                    Text("댓글 \(commentCount)")
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundColor(Constants.Colors.textColor)
                    Spacer()
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 8)
                    
                // 댓글 리스트
                BoardCommentListView(
                    postId: post.postID,
                    postOwnerUid: post.ownerUid,
                    groupId: groupId,
                    onCommentCountChanged: { count in
                        commentCount = count
                    },
                    scrollToBottom: {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            proxy.scrollTo("bottom", anchor: .bottom)
                        }
                    },
                    onKeyboardVisibilityChanged: { isVisible in
                        isKeyboardVisible = isVisible
                    }
                )
                .padding(.horizontal, 16)
                
                // 맨 아래 스크롤용 보이지 않는 뷰
                Color.clear
                    .frame(height: 1)
                    .id("bottom")
            }
            .padding(.bottom, isKeyboardVisible ? 0 : 80)
        }
        }
        .background(Constants.Colors.backgroundColor)
        .background(EnableSwipeBack())  // 스와이프 제스처 활성화
        .navigationBarTitleDisplayMode(.inline)
        .customBackButton()
        .onTapGesture {
            UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        }
        .actionSheet(isPresented: $showingActionSheet) {
            ActionSheet(
                title: Text("게시글 관리"),
                buttons: [
                    .default(Text("수정하기")) {
                        showingEditView = true
                    },
                    .destructive(Text("삭제하기")) {
                        deletePost()
                    },
                    .cancel()
                ]
            )
        }
        .sheet(isPresented: $showingEditView) {
            BoardEditingView(
                postToEdit: post,
                onPostCreated: { updatedPost in
                    // 게시글이 수정되면 현재 게시글 업데이트
                    post = updatedPost
                    // ViewModel의 posts도 업데이트
                    viewModel.updatePost(updatedPost)
                }
            )
        }
        .fullScreenCover(item: $showingImageViewer) { imageViewer in
            imageViewer
        }
        .onAppear {
            incrementViewCount()
            loadCommentCount()
        }
        .onChange(of: viewModel.posts) { _, posts in
            // ViewModel의 posts가 업데이트되면 현재 게시글도 업데이트
            if let updatedPost = posts.first(where: { $0.postID == post.postID }) {
                post = updatedPost
            }
        }
    }
    
    // MARK: - 헬퍼 메서드들
    private func incrementViewCount() {
        Task {
            // 조회수 증가는 실패해도 상세 페이지 표시에는 영향을 주지 않도록 함
            let result = await BoardManager.shared.incrementViewCount(groupId: groupId, postId: post.postID)
            if case .failure(let error) = result {
                print("조회수 증가 실패 (무시됨): \(error.localizedDescription)")
            }
        }
    }
    
    private func loadCommentCount() {
        Task {
            let result = await BoardManager.shared.fetchComments(groupId: groupId, postId: post.postID)
            
            await MainActor.run {
                switch result {
                case .success(let comments):
                    commentCount = comments.count
                case .failure(let error):
                    print("❌ 댓글 수 로드 실패: \(error.localizedDescription)")
                    commentCount = 0
                }
            }
        }
    }
    
    private func deletePost() {
        Task {
            isLoading = true
            
            let result = await BoardManager.shared.deletePost(groupId: groupId, postId: post.postID)
            
            await MainActor.run {
                isLoading = false
                
                switch result {
                case .success:
                    // ViewModel에서 게시글 제거
                    viewModel.removePost(postID: post.postID)
                    // 상세 페이지 닫기
                    dismiss()
                case .failure(let error):
                    print("❌ 게시글 삭제 실패: \(error.localizedDescription)")
                    // TODO: 사용자에게 에러 메시지 표시
                }
            }
        }
    }
}

#Preview {
    BoardDetailView(
        post: PostModel(
            postID: "preview",
            ownerUid: "user1",
            title: "미리보기 게시글",
            caption: "이것은 미리보기용 게시글입니다.",
            timestamp: Date(),
            likes: 5,
            user: UserModel(
                id: "user1",
                email: "test@example.com",
                username: "테스트 사용자",
                profileImageUrl: nil,
                bio: nil,
                link: nil,
                isPrivateProfile: false,
                isFollowedByAuthUser: false
            ),
            category: "일반",
            groupId: "TeamGroobean"
        ),
        viewModel: BoardListViewModel(groupId: "TeamGroobean")
    )
}

