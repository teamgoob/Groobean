//
//  BoardListView.swift
//  Groobean
//
//  Created by 문주성 on 7/23/25.
//

import SwiftUI
import PhotosUI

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
    
    // 이미지 첨부 관련 상태 변수
    @State private var selectedPhotoItems: [PhotosPickerItem] = []
    @State private var selectedImages: [UIImage] = []
    @State private var isCompressing = false
    
    private let postId: String
    private let postOwnerUid: String
    private let groupId: String
    private let onCommentCountChanged: ((Int) -> Void)?
    private let scrollToBottom: (() -> Void)?
    
    init(postId: String, postOwnerUid: String, groupId: String? = nil, onCommentCountChanged: ((Int) -> Void)? = nil, scrollToBottom: (() -> Void)? = nil) {
        self.postId = postId
        self.postOwnerUid = postOwnerUid
        self.groupId = groupId ?? AuthManager.shared.currentUserData?.selectedGroupId ?? "TeamGroobean"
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
                            // UserModel에서 UserData로 변환
                            let userData = UserData(
                                id: comment.user?.id ?? "",
                                email: comment.user?.email ?? "",
                                name: comment.user?.username ?? "",
                                bio: comment.user?.bio,
                                profileImageUrl: comment.user?.profileImageUrl,
                                groupIds: comment.user?.groupIds ?? [],
                                selectedGroupId: AuthManager.shared.currentUserData?.selectedGroupId
                            )

                            // 현재 사용자인지 확인
                            let isMyProfile: isMyProfile = (comment.user?.id == AuthManager.shared.currentUser?.uid) ? .myProfile : .notMyProfile

                            // ProfileView로 연결
                            return AnyView(
                                ProfileView(userData: .constant(userData), isMyProfile: isMyProfile)
                            )
                        }
                    )
                }
            }
            
            // 댓글 입력창
            VStack(spacing: 0) {
                // 선택된 이미지 미리보기
                if !selectedImages.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(Array(selectedImages.enumerated()), id: \.offset) { index, image in
                                ZStack(alignment: .topTrailing) {
                                    Image(uiImage: image)
                                        .resizable()
                                        .aspectRatio(contentMode: .fill)
                                        .frame(width: 60, height: 60)
                                        .clipped()
                                        .cornerRadius(Constants.CornerRadius.smallButton)
                                    
                                    Button(action: {
                                        selectedImages.remove(at: index)
                                        if index < selectedPhotoItems.count {
                                            selectedPhotoItems.remove(at: index)
                                        }
                                    }) {
                                        Image(systemName: "xmark.circle.fill")
                                            .foregroundColor(Constants.Colors.redColor)
                                            .font(.caption)
                                            .background(Constants.Colors.backgroundColor.clipShape(Circle()))
                                    }
                                    .offset(x: 4, y: -4)
                                }
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.top, 8)  // X 버튼이 잘리지 않도록 상단 여백 추가
                    }
                    .padding(.vertical, 8)
                    .background(Constants.Colors.backgroundColor)
                }
                
                // 압축 상태 표시
                if isCompressing {
                    HStack {
                        ProgressView()
                            .scaleEffect(0.8)
                        Text("이미지 압축 중...")
                            .font(.caption)
                            .foregroundColor(Constants.Colors.lightGrayColor)
                        Spacer()
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                }
                
                Divider()
                
                HStack(spacing: 12) {
                    PhotosPicker(selection: $selectedPhotoItems, maxSelectionCount: 5, matching: .images) {
                        Image(systemName: "photo")
                            .font(.title3)
                            .foregroundColor(Constants.Colors.textColor)

                    }
                    .disabled(isCompressing || isLoading)
                    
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
                .padding(.horizontal, 5)
                .padding(.vertical, 12)
                .background(Constants.Colors.backgroundColor)
            }
        }
        .onChange(of: selectedPhotoItems) { _, newItems in
            // 5장 제한 확인
            if newItems.count > 5 {
                // 5장만 유지
                selectedPhotoItems = Array(newItems.prefix(5))
                
                // 사용자에게 알림
                errorMessage = "최대 5장까지만 선택할 수 있습니다."
                showError = true
                return
            }
            
            Task {
                await convertPhotoItemsToImages(newItems)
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
        selectedImages.removeAll()
        selectedPhotoItems.removeAll()
    }
    
    // MARK: - 이미지 변환 및 압축
    private func convertPhotoItemsToImages(_ items: [PhotosPickerItem]) async {
        await MainActor.run {
            isCompressing = true
        }
        
        var images: [UIImage] = []
        
        for item in items {
            if let data = try? await item.loadTransferable(type: Data.self),
               let image = UIImage(data: data) {
                images.append(image)
            }
        }
        
        await MainActor.run {
            selectedImages = images
            isCompressing = false
        }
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
                self.comments = []
                onCommentCountChanged?(0)
            }
        }
    }
    
    // MARK: - 댓글 추가
    private func addComment() {
        Task {
            await addCommentAsync()
        }
    }
    
    private func addCommentAsync() async {
        guard !commentText.isEmpty else { return }
        guard let currentUserId = AuthManager.shared.currentUser?.uid else {
            await MainActor.run {
                errorMessage = "로그인이 필요합니다."
                showError = true
            }
            return
        }
        
        await MainActor.run {
            isLoading = true
        }
        
        // 이미지 업로드 (있는 경우)
        var imageUrls: [String] = []
        let imagesToUpload = await MainActor.run { selectedImages }
        if !imagesToUpload.isEmpty {
            do {
                imageUrls = try await uploadCommentImages(imagesToUpload)
            } catch {
                await MainActor.run {
                    errorMessage = "이미지 업로드 실패: \(error.localizedDescription)"
                    showError = true
                    isLoading = false
                }
                return
            }
        }
        
        // UI 상태 가져오기
        let (commentContent, currentReplyMode, currentReplyToComment, currentReplyToUser) = await MainActor.run {
            (commentText.trimmingCharacters(in: .whitespacesAndNewlines), 
             isReplyMode, 
             replyToComment, 
             replyToUser)
        }
        
        // 사용자 정보 생성
        let userModel = UserModel(
            id: currentUserId,
            email: AuthManager.shared.currentUser?.email ?? "",
            username: AuthManager.shared.currentUserData?.name ?? "Unknown User",
            profileImageUrl: AuthManager.shared.currentUserData?.profileImageUrl,
            bio: AuthManager.shared.currentUserData?.bio,
            link: nil,
            isPrivateProfile: false,
            isFollowedByAuthUser: false
        )
        
        let newComment = CommentModel(
            commentID: UUID().uuidString,
            postID: postId,
            ownerUid: currentUserId,
            content: commentContent,
            timestamp: Date(),
            likes: 0,
            isLikedByAuthUser: false,
            likedByUsers: [],
            user: userModel,
            isEdited: false,
            editedAt: nil,
            parentCommentID: currentReplyMode ? currentReplyToComment?.commentID : nil, // 답글인 경우 원 댓글 ID 설정
            replyCount: 0,
            replyToUsername: currentReplyMode ? currentReplyToUser?.username : nil,
            replyToUserId: currentReplyMode ? currentReplyToUser?.id : nil,
            imageUrls: imageUrls.isEmpty ? nil : imageUrls
        )
        
        let result = await BoardManager.shared.uploadComment(groupId: groupId, comment: newComment)
        
        await MainActor.run {
            switch result {
            case .success(let uploadedComment):
                // 댓글을 적절한 위치에 삽입
                insertCommentAtCorrectPosition(uploadedComment)
                commentText = ""
                showingTextField = false
                // 이미지 초기화
                selectedImages.removeAll()
                selectedPhotoItems.removeAll()
                // 답글 모드 취소
                if currentReplyMode {
                    replyToUser = nil
                    replyToComment = nil
                    isReplyMode = false
                }
                // 댓글 수 변경 콜백 호출
                onCommentCountChanged?(comments.count)
            case .failure(let error):
                errorMessage = error.localizedDescription
                showError = true
            }
            isLoading = false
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
    
    // MARK: - 이미지 업로드
    private func uploadCommentImages(_ images: [UIImage]) async throws -> [String] {
        guard !images.isEmpty else { return [] }
        
        // UIImage 배열을 FileAttachmentManager 배열로 변환
        var attachments: [FileAttachmentManager] = []
        for image in images {
            guard let imageData = image.jpegData(compressionQuality: 0.9) else { continue }
            let attachment = FileAttachmentManager(originalData: imageData)
            attachments.append(attachment)
        }
        
        // PhotoAttachmentManager를 통해 이미지 압축 및 검증
        let processedResults = PhotoAttachmentManager.processAndValidate(attachments)
        
        var uploadedUrls: [String] = []
        var failedImages: [String] = []
        
        for attachment in attachments {
            guard let result = processedResults[attachment.id] else { continue }
            
            if result.isValid {
                // 압축된 데이터를 Firebase Storage에 업로드 (comments 경로로)
                if let url = await ImageManager.uploadCompressedImageData(result.processedData, path: .post) {
                    uploadedUrls.append(url)
                } else {
                    failedImages.append("업로드 실패")
                }
            } else {
                failedImages.append("이미지 크기 초과")
            }
        }
        
        if uploadedUrls.isEmpty && !images.isEmpty {
            throw CommentError.imageUploadFailed("모든 이미지 업로드 실패")
        }
        
        return uploadedUrls
    }
}

// MARK: - 댓글 에러 타입
enum CommentError: LocalizedError {
    case imageUploadFailed(String)
    
    var errorDescription: String? {
        switch self {
        case .imageUploadFailed(let message):
            return message
        }
    }
}

#Preview {
    BoardCommentListView(
        postId: "preview_post",
        postOwnerUid: "user1"
    )
}
