//
//  PostDetailView.swift
//  Groobean
//
//  Created by 문주성 on 7/24/25.
//

import SwiftUI
import Kingfisher
import PhotosUI

struct BoardDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var viewModel: BoardListViewModel
    @State private var post: PostModel
    @State private var commentCount: Int = 0
    @State private var isLoading = false
    @State private var showingActionSheet = false
    @State private var showingEditView = false
    @State private var showingImageViewer: FullScreenImageViewer? = nil
    @State private var showingReportConfirmation = false
    @State private var showingReportView = false
    @StateObject private var commentViewModel: BoardCommentListViewModel

    private let groupId: String

    init(post: PostModel, viewModel: BoardListViewModel, groupId: String? = nil) {
        self._post = State(initialValue: post)
        self.viewModel = viewModel
        self._commentCount = State(initialValue: post.commentCount)
        let gId = groupId ?? AuthManager.shared.currentUserData?.selectedGroupId ?? "TeamGroobean"
        self.groupId = gId

        // commentViewModel 초기화
        self._commentViewModel = StateObject(wrappedValue: BoardCommentListViewModel(
            postId: post.postID,
            postOwnerUid: post.ownerUid,
            groupId: gId,
            onCommentCountChanged: nil,  // 나중에 설정
            scrollToBottom: nil  // 나중에 설정
        ))
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // MARK: - 헤더 오버레이
            Color.clear
                .frame(height: 0)
                .padding(.top, 80)
                .padding(.bottom, 36)
                .background(Constants.Colors.primaryColor)
                .clipShape(Constants.RoundedCornerShape(radius: Constants.CornerRadius.block, corners: [.bottomLeft, .bottomRight]))

            // MARK: - 스크롤뷰 (게시글 상세)
            ScrollViewReader { proxy in
                ScrollView {
                        VStack(alignment: .leading, spacing: 0) {

                        // scrollToBottom 클로저 설정 (onAppear에서 한 번만 호출되도록)
                        Color.clear
                            .frame(height: 0)
                            .onAppear {
                                // ScrollViewReader proxy 접근 가능한 곳에서 설정
                                commentViewModel.scrollToBottom = {
                                    withAnimation(.easeInOut(duration: 0.3)) {
                                        proxy.scrollTo("bottom", anchor: .bottom)
                                    }
                                }
                            }

                        // 프로필 헤더
                        HStack(alignment: .top, spacing: 12) {
                            // 프로필 이미지 - 클릭 시 프로필 뷰로 이동
                            NavigationLink(destination:
                                ProfileView(
                                    userData: .constant(createUserData()),
                                    isMyProfile: isMyProfile
                                )
                            ) {
                                CircularProfileImageView(profileImageUrl: post.user?.profileImageUrl, size: .medium)
                            }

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
                                                        .frame(width: 150, height: 150)
                                                        .cornerRadius(Constants.CornerRadius.block)
                                                        .overlay(
                                                            ProgressView()
                                                                .progressViewStyle(CircularProgressViewStyle())
                                                                .scaleEffect(0.8)
                                                        )
                                                }
                                                .resizable()
                                                .aspectRatio(contentMode: .fill)
                                                .frame(width: 150, height: 150)
                                                .clipped()
                                                .cornerRadius(Constants.CornerRadius.block)
                                                .shadow(color: .black.opacity(0.2), radius: 4, x: 0, y: 2)
                                                .onTapGesture {
                                                    showingImageViewer = FullScreenImageViewer(
                                                        imageUrls: post.imageUrls ?? [],
                                                        selectedImageUrl: imageUrl
                                                    )
                                                }
                                        }
                                    }
                                    .padding(.horizontal, 16)
                                    .padding(.top, 12)
                                    .padding(.bottom, 20)
                                }
                                .padding(.vertical, 8)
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
                        BoardCommentListView(viewModel: commentViewModel)
                            .padding(.horizontal, 16)

                        // 맨 아래 스크롤용 보이지 않는 뷰
                        Color.clear
                            .frame(height: 1)
                            .id("bottom")
                    }
                }
                .background(Constants.Colors.backgroundColor)
            }

            Spacer()
                .frame(height: 30)

            // 댓글 입력창 - 하단 고정
            BoardCommentListView(viewModel: commentViewModel)
                .commentInputView
        }
        .ignoresSafeArea(edges: .top)
        .background(Constants.Colors.backgroundColor)
        .background(EnableSwipeBack())  // 스와이프 제스처 활성화
        .navigationBarTitleDisplayMode(.inline)
        .customBackButton()
        //탭바 숨김
        .hideFloatingTabBarStacked()
        .toolbar {
            // 더보기 버튼 (모든 사용자에게 표시)
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: {
                    showingActionSheet = true
                }) {
                    Image(systemName: "ellipsis")
                        .font(.title3)
                        .foregroundColor(Constants.Colors.textColor)
                }
            }
        }
        .onTapGesture {
            UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        }
        .confirmationDialog("게시글 관리", isPresented: $showingActionSheet) {
            if let currentUser = AuthManager.shared.currentUser,
               currentUser.uid == post.ownerUid {
                // 자신의 게시글인 경우
                Button("수정하기") {
                    showingEditView = true
                }
                Button("삭제하기", role: .destructive) {
                    deletePost()
                }
            } else {
                // 타인의 게시글인 경우
                Button("신고하기", role: .destructive) {
                    showingReportConfirmation = true
                }
            }
            Button("취소", role: .cancel) { }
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
        .alert("신고하기", isPresented: $showingReportConfirmation) {
            Button("아니오", role: .cancel) { }
            Button("예") {
                showingReportView = true
            }
        } message: {
            Text("신고하시겠습니까?")
        }
        .sheet(isPresented: $showingReportView) {
            ReportView(
                groupId: groupId,
                targetType: .post,
                targetID: post.postID,
                postID: post.postID,
                targetOwnerUid: post.ownerUid
            )
        }
        .onAppear {
            incrementViewCount()
            loadCommentCount()

            // commentViewModel 콜백 설정
            commentViewModel.onCommentCountChanged = { count in
                commentCount = count
            }
        }
        .onDisappear {
            // 메모리 누수 방지: 클로저 참조 해제
            commentViewModel.onCommentCountChanged = nil
            // 화면이 사라질 때 ViewModel의 조회수만 업데이트 (효율적)
            viewModel.updateViewCount(for: post.postID, newViewCount: post.viewCount)
        }
        .onChange(of: viewModel.posts) { _, posts in
            // ViewModel의 posts가 업데이트되면 현재 게시글도 업데이트
            if let updatedPost = posts.first(where: { $0.postID == post.postID }) {
                post = updatedPost
            }
        }
    }
    
    // MARK: - 헬퍼 메서드들
    private func createUserData() -> UserData {
        return UserData(
            id: post.user?.id ?? "",
            email: post.user?.email ?? "",
            name: post.user?.username ?? "",
            bio: post.user?.bio,
            profileImageUrl: post.user?.profileImageUrl,
            groupIds: post.user?.groupIds ?? [],
            selectedGroupId: AuthManager.shared.currentUserData?.selectedGroupId
        )
    }

    private var isMyProfile: isMyProfile {
        (post.user?.id == AuthManager.shared.currentUser?.uid) ? .myProfile : .notMyProfile
    }

    private func incrementViewCount() {
        Task {
            // 낙관적 UI 업데이트: 즉시 조회수 증가
            await MainActor.run {
                post.viewCount = post.viewCount + 1
            }

            // 조회수 증가는 실패해도 상세 페이지 표시에는 영향을 주지 않도록 함
            let result = await BoardManager.shared.incrementViewCount(groupId: groupId, postId: post.postID)

            await MainActor.run {
                switch result {
                case .success(let newViewCount):
                    // 서버에서 받은 실제 조회수로 업데이트
                    post.viewCount = newViewCount
                case .failure:
                    // 실패 시 낙관적 업데이트를 되돌림
                    post.viewCount = max(0, post.viewCount - 1)
                }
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
                    // 댓글 수 로드 실패 시 0으로 설정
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
                    // TODO: 사용자에게 에러 메시지 표시
                    break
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
            category: "일반"
        ),
        viewModel: BoardListViewModel()
    )
}

