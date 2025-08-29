//
//  BoardListView.swift
//  Groobean
//
//  Created by 문주성 on 7/23/25.
//

import SwiftUI

struct BoardCommentListView: View {
    @State private var comments: [CommentModel] = []
    @State private var showingTextField = false
    @State private var commentText = ""
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var showError = false
    @State private var showDeleteAlert = false
    @State private var commentToDelete: CommentModel?
    @FocusState private var isTextFieldFocused: Bool
    
    // 답글 관련 상태 변수
    @State private var replyToUser: (id: String, username: String)? = nil
    @State private var replyToComment: CommentModel? = nil
    @State private var isReplyMode: Bool = false
    
    private let postId: String
    private let postOwnerUid: String
    private let groupId: String
    private let onCommentCountChanged: ((Int) -> Void)?
    private let scrollToBottom: (() -> Void)?
    
    init(postId: String, postOwnerUid: String, groupId: String = "TeamGroobean", onCommentCountChanged: ((Int) -> Void)? = nil, scrollToBottom: (() -> Void)? = nil) {
        self.postId = postId
        self.postOwnerUid = postOwnerUid
        self.groupId = groupId
        self.onCommentCountChanged = onCommentCountChanged
        self.scrollToBottom = scrollToBottom
    }
    
    var body: some View {

        VStack(alignment: .leading, spacing: 0) {

            
            // 댓글 리스트
            LazyVStack(spacing: 0) {
                ForEach(comments) { comment in
                    BoardCommentListCellView(
                        thread: comment,
                        isAuthor: comment.ownerUid == AuthManager.shared.currentUser?.uid,
                        isPostAuthor: comment.ownerUid == postOwnerUid,
                        onLikeTapped: {
                            toggleCommentLike(comment)
                        },
                        onReplyTapped: { comment in
                            startReplyMode(to: comment)
                        },
                        onDeleteTapped: {
                            deleteComment(comment)
                        },
                        onProfileImageTapped: {
                            // 프로필 뷰로 이동 (나중에 구현)
                            AnyView(Text("프로필 뷰"))
                        }
                    )
                }
            }
            
            // 댓글 입력창
            VStack(spacing: 0) {
                Divider()
                
                HStack(spacing: 12) {
                    Button(action: {
                        // 이미지 첨부 액션
                    }) {
                        Image(systemName: "photo")
                            .font(.title3)
                            .foregroundColor(Constants.Colors.lightGrayColor)
                    }
                    
                    HStack {
                        HStack(spacing: 0) {
                            // 답글 모드일 때 닉네임 표시
                            if isReplyMode, let replyUser = replyToUser {
                                HStack(spacing: 4) {
                                    Text(replyUser.username)
                                        .font(.body)
                                        .fontWeight(.bold)
                                        .foregroundColor(Constants.Colors.textColor)
                                        .padding(.horizontal, 0)
                                        .padding(.vertical, 0)
//                                        .background(Constants.Colors.primaryColor.opacity(0.2))
//                                        .cornerRadius(5)
                                        .onTapGesture {
                                            // 닉네임 탭하면 답글 모드 취소
                                            cancelReplyMode()
                                        }
                                    
                                    Button(action: {
                                        cancelReplyMode()
                                    }) {
                                        Image(systemName: "xmark.circle.fill")
                                            .font(.caption)
                                            .foregroundColor(Constants.Colors.lightGrayColor)
                                    }
                                }
                                .padding(.trailing, 8)
                            }
                            
                            // 텍스트 입력 영역
                            ZStack(alignment: .leading) {
                                if commentText.isEmpty && !isReplyMode {
                                    Text("댓글을 입력해주세요")
                                        .font(.body)
                                        .foregroundColor(Constants.Colors.lightGrayColor.opacity(0.6))
                                        .padding(.leading, 4)
                                } else if commentText.isEmpty && isReplyMode {
                                    Text("답글을 입력해주세요")
                                        .font(.body)
                                        .foregroundColor(Constants.Colors.lightGrayColor.opacity(0.6))
                                        .padding(.leading, 4)
                                }
                                
                                TextField("", text: $commentText)
                                    .font(.body)
                                    .foregroundColor(Constants.Colors.textColor)
                                    .accentColor(Constants.Colors.tintColor)
                                    .focused($isTextFieldFocused)
                                    .disableAutocorrection(true)
                                    .textInputAutocapitalization(.never)
                                    .onChange(of: isTextFieldFocused) { _, isFocused in
                                        if isFocused {
                                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                                                scrollToBottom?()
                                            }
                                        }
                                    }
                                    .onSubmit {
                                        if !commentText.isEmpty {
                                            addComment()
                                        }
                                    }
                            }
                        }
                        
                        if !commentText.isEmpty {
                            Button(action: {
                                addComment()
                            }) {
                                if isLoading {
                                    ProgressView()
                                        .scaleEffect(0.8)
                                        .foregroundColor(Constants.Colors.primaryColor)
                                } else {
                                    Image(systemName: "paperplane.fill")
                                        .font(.title3)
                                        .foregroundColor(Constants.Colors.primaryColor)
                                        .overlay(
                                            Image(systemName: "paperplane.fill")
                                                .font(.title3)
                                                .foregroundColor(.clear)
                                                .background(
                                                    Image(systemName: "paperplane")
                                                        .font(.title3)
                                                        .foregroundColor(Constants.Colors.lightGrayColor.opacity(0.5))
                                                )
                                        )
                                }
                            }
                            .disabled(isLoading)
                        }
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Constants.Colors.backgroundColor)
                    .cornerRadius(Constants.CornerRadius.textField)
                    .overlay(
                        RoundedRectangle(cornerRadius: Constants.CornerRadius.textField)
                            .stroke(Constants.Colors.lightGrayColor.opacity(0.3), lineWidth: Constants.Sizes.borderLineWidth)
                    )
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Constants.Colors.backgroundColor)
            }
        }
        .onAppear {
            // 댓글 목록을 강제로 다시 로드
            comments = [] // 기존 댓글 목록 초기화
            loadComments()
        }
        .alert("오류", isPresented: $showError) {
            Button("확인") { }
        } message: {
            Text(errorMessage ?? "알 수 없는 오류가 발생했습니다.")
        }
        .alert("댓글 삭제", isPresented: $showDeleteAlert) {
            Button("취소", role: .cancel) { }
            Button("삭제", role: .destructive) {
                if let comment = commentToDelete {
                    performDeleteComment(comment)
                }
            }
        } message: {
            Text("이 댓글을 삭제하시겠습니까?\n삭제된 댓글은 복구할 수 없습니다.")
        }
    }
    
    // MARK: - 답글 모드 관련 메서드
    private func startReplyMode(to comment: CommentModel) {
        replyToComment = comment
        replyToUser = (id: comment.ownerUid, username: comment.user?.username ?? "Unknown User")
        isReplyMode = true
        showingTextField = true
        
        // 키보드를 바로 올리기 위해 TextField에 포커스
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            isTextFieldFocused = true
        }
        
        // 맨 아래로 스크롤
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            scrollToBottom?()
        }
    }
    
    private func cancelReplyMode() {
        replyToUser = nil
        replyToComment = nil
        isReplyMode = false
        commentText = ""
    }
    
    // MARK: - 댓글 정렬 및 삽입 메서드
    private func organizeComments(_ comments: [CommentModel]) -> [CommentModel] {
        var organized: [CommentModel] = []
        
        // 원 댓글들 (parentCommentID가 nil인 것들)
        let parentComments = comments.filter { $0.parentCommentID == nil }
            .sorted { $0.timestamp < $1.timestamp }
        
        // 각 원 댓글과 그에 대한 모든 답글 체인을 재귀적으로 추가
        for parent in parentComments {
            organized.append(parent)
            // 해당 댓글 체인의 모든 답글들을 재귀적으로 추가
            organized.append(contentsOf: getReplyChain(for: parent.commentID, from: comments))
        }
        
        return organized
    }
    
    private func getReplyChain(for parentId: String, from comments: [CommentModel]) -> [CommentModel] {
        var chain: [CommentModel] = []
        
        // 직접 답글들 찾기
        let directReplies = comments.filter { $0.parentCommentID == parentId }
            .sorted { $0.timestamp < $1.timestamp }
        
        for reply in directReplies {
            chain.append(reply)
            // 이 답글의 답글들도 재귀적으로 추가
            chain.append(contentsOf: getReplyChain(for: reply.commentID, from: comments))
        }
        
        return chain
    }
    
    private func insertCommentAtCorrectPosition(_ newComment: CommentModel) {
        comments.append(newComment)
        comments = organizeComments(comments)
    }
    
    // MARK: - 댓글 로드
    private func loadComments() {
        Task {
            await loadCommentsAsync()
        }
    }
    
    private func loadCommentsAsync() async {
        let result = await BoardManager.shared.fetchComments(groupId: groupId, postId: postId)
        
        await MainActor.run {
            switch result {
            case .success(let fetchedComments):
                self.comments = organizeComments(fetchedComments)
                // 댓글 수 변경 콜백 호출
                onCommentCountChanged?(fetchedComments.count)
            case .failure(let error):
                // 댓글 로드 실패는 사용자에게 알리지 않고 로그만 출력
                print("❌ 댓글 로드 실패: \(error.localizedDescription)")
                self.comments = []
                onCommentCountChanged?(0)
            }
        }
    }
    
    // MARK: - 댓글 추가
    private func addComment() {
        guard !commentText.isEmpty else { return }
        guard let currentUserId = AuthManager.shared.currentUser?.uid else {
            errorMessage = "로그인이 필요합니다."
            showError = true
            return
        }
        
        isLoading = true
        
        // 사용자 정보 생성
        let userModel = UserModel(
            id: currentUserId,
            email: AuthManager.shared.currentUser?.email ?? "",
            username: AuthManager.shared.currentUserData?.name ?? "Unknown User",
            profileImageUrl: nil,
            bio: nil,
            link: nil,
            isPrivateProfile: false,
            isFollowedByAuthUser: false
        )
        
        let newComment = CommentModel(
            commentID: UUID().uuidString,
            postID: postId,
            ownerUid: currentUserId,
            content: commentText.trimmingCharacters(in: .whitespacesAndNewlines),
            timestamp: Date(),
            likes: 0,
            isLikedByAuthUser: false,
            likedByUsers: [],
            user: userModel,
            isEdited: false,
            editedAt: nil,
            parentCommentID: isReplyMode ? replyToComment?.commentID : nil, // 답글인 경우 원 댓글 ID 설정
            replyCount: 0,
            groupId: groupId,
            replyToUsername: isReplyMode ? replyToUser?.username : nil,
            replyToUserId: isReplyMode ? replyToUser?.id : nil
        )
        
        Task {
            let result = await BoardManager.shared.uploadComment(groupId: groupId, comment: newComment)
            
            await MainActor.run {
                switch result {
                case .success(let uploadedComment):
                    // 댓글을 적절한 위치에 삽입
                    insertCommentAtCorrectPosition(uploadedComment)
                    commentText = ""
                    showingTextField = false
                    // 답글 모드 취소
                    if isReplyMode {
                        cancelReplyMode()
                    }
                    // 댓글 수 변경 콜백 호출
                    onCommentCountChanged?(comments.count)
                case .failure(let error):
                    print("❌ 댓글 업로드 실패: \(error.localizedDescription)")
                    errorMessage = error.localizedDescription
                    showError = true
                }
                isLoading = false
            }
        }
    }
    
    // MARK: - 댓글 삭제 확인
    private func deleteComment(_ comment: CommentModel) {
        guard let currentUserId = AuthManager.shared.currentUser?.uid else {
            errorMessage = "로그인이 필요합니다."
            showError = true
            return
        }
        
        // 댓글 작성자만 삭제 가능
        guard comment.ownerUid == currentUserId else {
            errorMessage = "댓글을 삭제할 권한이 없습니다."
            showError = true
            return
        }
        
        // 삭제 확인 알림 표시
        commentToDelete = comment
        showDeleteAlert = true
    }
    
    // MARK: - 댓글 삭제 실행
    private func performDeleteComment(_ comment: CommentModel) {
        Task {
            let result = await BoardManager.shared.deleteComment(groupId: groupId, commentId: comment.commentID, postId: postId)
            
            await MainActor.run {
                switch result {
                case .success:
                    // 로컬 상태에서 즉시 제거
                    comments.removeAll { $0.commentID == comment.commentID }
                    // 정렬된 상태 유지
                    comments = organizeComments(comments)
                    // 댓글 수 변경 콜백 호출
                    onCommentCountChanged?(comments.count)
                case .failure(let error):
                    errorMessage = error.localizedDescription
                    showError = true
                }
            }
        }
    }
    
    // MARK: - 댓글 좋아요 토글
    private func toggleCommentLike(_ comment: CommentModel) {
        guard let currentUserId = AuthManager.shared.currentUser?.uid else {
            errorMessage = "로그인이 필요합니다."
            showError = true
            return
        }
        
        Task {
            let result = await BoardManager.shared.toggleCommentLike(groupId: groupId, commentId: comment.commentID, userId: currentUserId)
            
            await MainActor.run {
                switch result {
                case .success(let updatedComment):
                    // 서버에서 받은 업데이트된 댓글 정보로 로컬 상태 업데이트
                    if let index = comments.firstIndex(where: { $0.commentID == comment.commentID }) {
                        comments[index] = updatedComment
                    }
                case .failure(let error):
                    errorMessage = error.localizedDescription
                    showError = true
                }
            }
        }
    }
}

#Preview {
    BoardCommentListView(
        postId: "preview_post",
        postOwnerUid: "user1",
        groupId: "TeamGroobean"
    )
}
