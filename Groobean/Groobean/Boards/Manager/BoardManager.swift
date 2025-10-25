//
//  BoardManager.swift
//  Groobean
//
//  Created by 문주성 on 8/15/25.
//

import FirebaseFirestore

// MARK: - 게시판 오류 타입
/**
 * 게시판 관련 오퍼레이션에서 발생할 수 있는 오류 타입들을 정의
 * LocalizedError를 채택하여 사용자에게 직관적인 오류 메시지 제공
 */
enum BoardError: Error, LocalizedError {
    /// 액세스 권한 부족 (비로그인 사용자, 그룹 비멤버 등)
    case permissionDenied
    
    /// JSON 디코딩/인코딩 실패 (데이터 구조 불일치)
    case decodingFailed
    
    /// 네트워크 연결 오류 (Firestore 통신 실패)
    case network
    
    /// 요청한 게시글을 찾을 수 없음 (삭제됨, ID 불일치)
    case postNotFound
    
    /// 요청한 댓글을 찾을 수 없음
    case commentNotFound
    
    /// 입력 데이터가 유효하지 않음 (빈 내용, 부적절한 형식)
    case invalidData
    
    /**
     * 사용자에게 표시될 지역화된 오류 메시지
     * UI에서 경고창이나 토스트 메시지로 활용
     */
    var errorDescription: String? {
        switch self {
        case .permissionDenied:
            return "권한이 없습니다."
        case .decodingFailed:
            return "데이터 처리에 실패했습니다."
        case .network:
            return "네트워크 오류가 발생했습니다."
        case .postNotFound:
            return "게시글을 찾을 수 없습니다."
        case .commentNotFound:
            return "댓글을 찾을 수 없습니다."
        case .invalidData:
            return "잘못된 데이터입니다."
        }
    }
}

// MARK: - 게시판 관리자
/**
 * 그룹 내 게시판 기능을 관리하는 중앙 관리자 클래스
 *
 * 주요 기능:
 * - 게시글 CRUD (생성, 조회, 수정, 삭제)
 * - 댓글 및 대댓글 관리
 * - 좋아요 및 조회수 기능
 * - 카테고리별 게시글 필터링
 * - Firestore와의 데이터 동기화
 *
 * Firestore 구조:
 * - groups/{groupId}/posts/{postId} - 게시글 데이터
 * - groups/{groupId}/comments/{commentId} - 댓글 데이터
 */
class BoardManager {
    /// 싱글톤 인스턴스 - 앱 전체에서 하나의 게시판 관리자만 사용
    static let shared = BoardManager()
    
    /// 싱글톤 구현을 위한 private 초기화 메서드
    private init() {}
    
    // MARK: - 게시글 관리 메서드
    
    /**
     * 새로운 게시글을 그룹 게시판에 업로드
     * 
     * 동작 과정:
     * 1. 사용자 정보가 누락된 경우 기본값 설정
     * 2. PostModel을 Firestore 호환 형태로 인코딩
     * 3. boards/{groupId}/posts/{postId} 경로에 저장
     * 4. 댓글 수 업데이트 (0으로 초기화)
     * 
     * - Parameters:
     *   - groupId: 게시글을 업로드할 그룹 ID
     *   - post: 업로드할 게시글 데이터 모델
     * - Returns: 성공 시 업로드된 PostModel, 실패 시 BoardError
     */
    func uploadPost(groupId: String, post: PostModel) async -> Result<PostModel, BoardError> {
        do {
            // 사용자 정보가 없으면 기본값 설정
            var postToUpload = post
            if post.user == nil {
                let defaultUser = UserModel(
                    id: post.ownerUid,
                    email: "",
                    username: "Unknown User",
                    profileImageUrl: nil,
                    bio: nil,
                    link: nil,
                    isPrivateProfile: false,
                    isFollowedByAuthUser: false
                )
                // PostModel은 struct이므로 새로운 인스턴스를 생성해야 함
                postToUpload = PostModel(
                    postID: post.postID,
                    ownerUid: post.ownerUid,
                    title: post.title,
                    caption: post.caption,
                    timestamp: post.timestamp,
                    likes: post.likes,
                    isLikedByAuthUser: post.isLikedByAuthUser,
                    likedByUsers: post.likedByUsers,
                    user: defaultUser,
                    commentCount: post.commentCount,
                    imageUrls: post.imageUrls,
                    category: post.category
                )
            }
            
            let encodedPost = try Firestore.Encoder().encode(postToUpload)
            try await Firestore.firestore()
                .collection("groups")
                .document(groupId)
                .collection("posts")
                .document(post.postID)
                .setData(encodedPost)
            
            // 댓글 수 업데이트
            try await updateCommentCount(groupId: groupId, postId: post.postID)

            // 새글 알림 전송 (비동기로 실행하여 게시글 업로드 응답 속도에 영향 없도록)
            Task {
                do {
                    // 그룹명 가져오기
                    let groupData = await GroupManager.shared.loadGroupData(for: groupId)
                    let groupName = groupData?.name ?? "그룹"

                    let _ = try await NotificationAPI.shared.sendNewPostNotification(
                        postId: postToUpload.postID,
                        postTitle: postToUpload.title,
                        authorName: postToUpload.user?.username ?? "사용자",
                        groupId: groupId,
                        groupName: groupName
                    )
                    print("✅ 새글 알림 전송 완료")
                } catch {
                    print("❌ 새글 알림 전송 실패: \(error)")
                }
            }

            return .success(postToUpload)
        } catch {
            return .failure(.network)
        }
    }
    
    /**
     * 그룹의 게시글 목록을 최신 순으로 조회 (페이지네이션 지원)
     *
     * 특징:
     * - 공지사항 우선 로딩 후 일반글 로딩
     * - 인덱스 불필요 (category 필터를 서버가 아닌 클라이언트에서 처리)
     * - 사용자별 좋아요 상태 자동 계산
     *
     * 📌 로딩 전략:
     * 1. 공지사항: whereField("category", isEqualTo: "공지사항") 사용 (인덱스 불필요)
     * 2. 일반글: timestamp만으로 조회 후 클라이언트에서 공지사항 제외 (인덱스 불필요)
     * 3. 초기 로딩: 공지사항 먼저, 부족하면 일반글로 채움
     * 4. 추가 로딩: 남은 공지사항 먼저, 부족하면 일반글로 채움
     *
     * - Parameters:
     *   - groupId: 게시글을 조회할 그룹 ID
     *   - limit: 최대 조회 개수 (기본값: 40)
     *   - lastNoticeDocument: 마지막 공지사항 스냅샷
     *   - lastGeneralDocument: 마지막 일반글 스냅샷
     * - Returns: (게시글 배열, 마지막 공지 스냅샷, 마지막 일반 스냅샷, 공지 완료 여부)
     */
    func fetchPosts(
        groupId: String,
        limit: Int = 40,
        lastNoticeDocument: DocumentSnapshot? = nil,
        lastGeneralDocument: DocumentSnapshot? = nil
    ) async -> Result<([PostModel], DocumentSnapshot?, DocumentSnapshot?, Bool), BoardError> {
        do {
            let currentUserId = AuthManager.shared.currentUser?.uid
            var allPosts: [PostModel] = []
            var newLastNoticeDoc: DocumentSnapshot? = lastNoticeDocument
            var newLastGeneralDoc: DocumentSnapshot? = lastGeneralDocument
            var noticesCompleted = false

            // 📌 STEP 1: 공지사항 로딩
            if lastNoticeDocument != nil {
                // 추가 로딩: 남은 공지사항
                var noticeQuery = Firestore.firestore()
                    .collection("groups")
                    .document(groupId)
                    .collection("posts")
                    .whereField("category", isEqualTo: "공지사항")
                    .order(by: "timestamp", descending: true)
                    .limit(to: limit)
                    .start(afterDocument: lastNoticeDocument!)

                let noticeDocuments = try await noticeQuery.getDocuments().documents

                for document in noticeDocuments {
                    if let post = try? await processPost(document: document, currentUserId: currentUserId, groupId: groupId) {
                        allPosts.append(post)
                    }
                }

                if noticeDocuments.count < limit {
                    noticesCompleted = true
                    newLastNoticeDoc = nil
                } else {
                    newLastNoticeDoc = noticeDocuments.last
                }
            } else if lastNoticeDocument == nil && lastGeneralDocument == nil {
                // 📌 초기 로딩: 공지사항 먼저
                let noticeQuery = Firestore.firestore()
                    .collection("groups")
                    .document(groupId)
                    .collection("posts")
                    .whereField("category", isEqualTo: "공지사항")
                    .order(by: "timestamp", descending: true)
                    .limit(to: limit)

                let noticeDocuments = try await noticeQuery.getDocuments().documents

                for document in noticeDocuments {
                    if let post = try? await processPost(document: document, currentUserId: currentUserId, groupId: groupId) {
                        allPosts.append(post)
                    }
                }

                if noticeDocuments.count < limit {
                    noticesCompleted = true
                    newLastNoticeDoc = nil
                } else {
                    newLastNoticeDoc = noticeDocuments.last
                }
            } else {
                noticesCompleted = true
            }

            // 📌 STEP 2: 일반글로 채우기 (인덱스 불필요)
            let remainingCount = limit - allPosts.count
            if remainingCount > 0 {
                // 일반글은 timestamp로만 조회 (인덱스 불필요!)
                var generalQuery = Firestore.firestore()
                    .collection("groups")
                    .document(groupId)
                    .collection("posts")
                    .order(by: "timestamp", descending: true)
                    .limit(to: remainingCount * 2) // 여유있게 조회 (공지사항 제외 위해)

                if let lastGeneralDocument = lastGeneralDocument {
                    generalQuery = generalQuery.start(afterDocument: lastGeneralDocument)
                }

                let generalDocuments = try await generalQuery.getDocuments().documents
                var generalPostsAdded = 0

                for document in generalDocuments {
                    if generalPostsAdded >= remainingCount { break }

                    if let post = try? await processPost(document: document, currentUserId: currentUserId, groupId: groupId) {
                        // 📌 클라이언트에서 공지사항 제외
                        if post.category != "공지사항" {
                            allPosts.append(post)
                            generalPostsAdded += 1
                            newLastGeneralDoc = document
                        }
                    }
                }
            }

            return .success((allPosts, newLastNoticeDoc, newLastGeneralDoc, noticesCompleted))
        } catch {
            return .failure(.network)
        }
    }

    /**
     * 📌 게시글 문서를 PostModel로 변환하는 헬퍼 메서드
     * - 사용자 정보 로드 및 좋아요 상태 계산 포함
     */
    private func processPost(document: DocumentSnapshot, currentUserId: String?, groupId: String? = nil) async throws -> PostModel {
        let post = try document.data(as: PostModel.self)

        // 사용자 정보를 users 컬렉션에서 가져와서 업데이트
        var updatedUser: UserModel? = post.user
        if let userDoc = try? await Firestore.firestore()
            .collection("users")
            .document(post.ownerUid)
            .getDocument(),
           let userData = try? userDoc.data(as: UserData.self) {

            // 그룹 별명 가져오기
            var displayName = userData.name // 기본값: 본명
            if let gId = groupId,
               let groupDoc = try? await Firestore.firestore()
                .collection("groups")
                .document(gId)
                .getDocument(),
               let groupData = try? groupDoc.data(as: GroupData.self),
               let nickname = groupData.members[post.ownerUid] {
                displayName = nickname // 별명이 있으면 별명 사용
            }

            updatedUser = UserModel(
                id: userData.id,
                email: userData.email,
                username: displayName,
                profileImageUrl: userData.profileImageUrl,
                bio: userData.bio,
                link: nil,
                isPrivateProfile: false,
                isFollowedByAuthUser: false,
                groupIds: userData.groupIds
            )
        }

        // 현재 사용자의 좋아요 상태 초기화
        var isLiked = false
        if let userId = currentUserId {
            isLiked = post.likedByUsers.contains(userId)
        }

        return PostModel(
            postID: post.postID,
            ownerUid: post.ownerUid,
            title: post.title,
            caption: post.caption,
            timestamp: post.timestamp,
            likes: post.likes,
            isLikedByAuthUser: isLiked,
            likedByUsers: post.likedByUsers,
            user: updatedUser,
            commentCount: post.commentCount,
            viewCount: post.viewCount,
            imageUrls: post.imageUrls,
            category: post.category
        )
    }

    func fetchPost(groupId: String, postId: String) async -> Result<PostModel, BoardError> {
        do {
            let document = try await Firestore.firestore()
                .collection("groups")
                .document(groupId)
                .collection("posts")
                .document(postId)
                .getDocument()
            
            guard document.exists else {
                return .failure(.postNotFound)
            }
            
            do {
                let post = try document.data(as: PostModel.self)
                return .success(post)
            } catch {
                return .failure(.decodingFailed)
            }
        } catch {
            return .failure(.network)
        }
    }
    
    func deletePost(groupId: String, postId: String) async -> Result<Void, BoardError> {
        do {
            try await Firestore.firestore()
                .collection("groups")
                .document(groupId)
                .collection("posts")
                .document(postId)
                .delete()
            
            // 관련 댓글들도 삭제
            try await deleteCommentsForPost(groupId: groupId, postId: postId)
            
            return .success(())
        } catch {
            return .failure(.network)
        }
    }
    
    func updatePost(groupId: String, post: PostModel) async -> Result<PostModel, BoardError> {
        do {
            var updatedPost = post
            updatedPost.isEdited = true
            updatedPost.editedAt = Date()
            
            let encodedPost = try Firestore.Encoder().encode(updatedPost)
            try await Firestore.firestore()
                .collection("groups")
                .document(groupId)
                .collection("posts")
                .document(post.postID)
                .setData(encodedPost)
            
            return .success(updatedPost)
        } catch {
            return .failure(.network)
        }
    }
    
    // MARK: - 댓글 관리 메서드
    
    /**
     * 게시글에 댓글을 작성하고 Firestore에 저장
     * 
     * 동작 과정:
     * 1. 사용자 정보 누락 시 기본값 설정
     * 2. CommentModel을 Firestore 호환 형식으로 인코딩
     * 3. boards/{groupId}/comments/{commentId} 경로에 저장
     * 4. 댓글이 속한 게시글의 댓글 수 자동 업데이트
     * 
     * - Parameters:
     *   - groupId: 댓글을 작성할 그룹 ID
     *   - comment: 작성할 댓글 데이터 모델
     * - Returns: 성공 시 업로드된 CommentModel, 실패 시 BoardError
     */
    func uploadComment(groupId: String, comment: CommentModel) async -> Result<CommentModel, BoardError> {
        do {
            // 사용자 정보가 없으면 기본값 설정
            var commentToUpload = comment
            if comment.user == nil {
                let defaultUser = UserModel(
                    id: comment.ownerUid,
                    email: "",
                    username: "Unknown User",
                    profileImageUrl: nil,
                    bio: nil,
                    link: nil,
                    isPrivateProfile: false,
                    isFollowedByAuthUser: false
                )
                // CommentModel은 struct이므로 새로운 인스턴스를 생성해야 함
                commentToUpload = CommentModel(
                    commentID: comment.commentID,
                    postID: comment.postID,
                    ownerUid: comment.ownerUid,
                    content: comment.content,
                    timestamp: comment.timestamp,
                    likes: comment.likes,
                    isLikedByAuthUser: comment.isLikedByAuthUser,
                    likedByUsers: comment.likedByUsers,
                    user: defaultUser,
                    isEdited: comment.isEdited,
                    editedAt: comment.editedAt,
                    parentCommentID: comment.parentCommentID,
                    replyCount: comment.replyCount,
                    replyToUsername: comment.replyToUsername,
                    replyToUserId: comment.replyToUserId
                )
            }
            
            let encodedComment = try Firestore.Encoder().encode(commentToUpload)
            
            try await Firestore.firestore()
                .collection("groups")
                .document(groupId)
                .collection("comments")
                .document(comment.commentID)
                .setData(encodedComment)
            
            // 게시글의 댓글 수 업데이트
            try await updateCommentCount(groupId: groupId, postId: comment.postID)

            // 댓글 알림 전송 (비동기로 실행하여 댓글 업로드 응답 속도에 영향 없도록)
            Task {
                // 게시글 정보 가져오기
                let postResult = await fetchPost(groupId: groupId, postId: comment.postID)

                switch postResult {
                case .success(let post):
                    // 게시글 작성자와 댓글 작성자가 다를 때만 알림 전송 (본인 댓글 제외)
                    if post.ownerUid != commentToUpload.ownerUid {
                        do {
                            // 그룹명 가져오기
                            let groupData = await GroupManager.shared.loadGroupData(for: groupId)
                            let groupName = groupData?.name ?? "그룹"

                            let _ = try await NotificationAPI.shared.sendCommentNotification(
                                postId: comment.postID,
                                postTitle: post.title,
                                commentContent: commentToUpload.content,
                                commenterName: commentToUpload.user?.username ?? "사용자",
                                postAuthorId: post.ownerUid,
                                groupId: groupId,
                                groupName: groupName
                            )
                            print("✅ 댓글 알림 전송 완료")
                        } catch {
                            print("❌ 댓글 알림 전송 실패: \(error)")
                        }
                    }
                case .failure(let error):
                    print("❌ 게시글 정보 조회 실패로 댓글 알림 전송 불가: \(error)")
                }
            }

            return .success(commentToUpload)
        } catch {
            return .failure(.network)
        }
    }
    
    func fetchComments(groupId: String, postId: String) async -> Result<[CommentModel], BoardError> {
        do {
            let documents = try await Firestore.firestore()
                .collection("groups")
                .document(groupId)
                .collection("comments")
                .whereField("postID", isEqualTo: postId)
                .order(by: "timestamp", descending: false)
                .getDocuments()
                .documents
            
            var comments: [CommentModel] = []
            let currentUserId = AuthManager.shared.currentUser?.uid
            
            for document in documents {
                do {
                    var comment = try document.data(as: CommentModel.self)

                    // 사용자 정보를 users 컬렉션에서 가져와서 업데이트
                    var updatedUser: UserModel? = comment.user
                    if let userDoc = try? await Firestore.firestore()
                        .collection("users")
                        .document(comment.ownerUid)
                        .getDocument(),
                       let userData = try? userDoc.data(as: UserData.self) {

                        // 그룹 별명 가져오기
                        var displayName = userData.name // 기본값: 본명
                        if let groupDoc = try? await Firestore.firestore()
                            .collection("groups")
                            .document(groupId)
                            .getDocument(),
                           let groupData = try? groupDoc.data(as: GroupData.self),
                           let nickname = groupData.members[comment.ownerUid] {
                            displayName = nickname // 별명이 있으면 별명 사용
                        }

                        // UserData를 UserModel로 변환
                        updatedUser = UserModel(
                            id: userData.id,
                            email: userData.email,
                            username: displayName,
                            profileImageUrl: userData.profileImageUrl,
                            bio: userData.bio,
                            link: nil,
                            isPrivateProfile: false,
                            isFollowedByAuthUser: false,
                            groupIds: userData.groupIds
                        )
                    }

                    // 현재 사용자의 좋아요 상태 초기화
                    var isLiked = false
                    if let userId = currentUserId {
                        isLiked = comment.likedByUsers.contains(userId)
                    }

                    // 업데이트된 정보로 새 CommentModel 생성
                    let updatedComment = CommentModel(
                        commentID: comment.commentID,
                        postID: comment.postID,
                        ownerUid: comment.ownerUid,
                        content: comment.content,
                        timestamp: comment.timestamp,
                        likes: comment.likes,
                        isLikedByAuthUser: isLiked,
                        likedByUsers: comment.likedByUsers,
                        user: updatedUser,
                        isEdited: comment.isEdited,
                        editedAt: comment.editedAt,
                        parentCommentID: comment.parentCommentID,
                        replyCount: comment.replyCount,
                        replyToUsername: comment.replyToUsername,
                        replyToUserId: comment.replyToUserId,
                        imageUrls: comment.imageUrls
                    )

                    comments.append(updatedComment)
                } catch {
                    // 개별 댓글 디코딩 실패는 전체 실패로 처리하지 않고 해당 댓글만 건너뜀
                    continue
                }
            }
            
            return .success(comments)
        } catch {
            return .failure(.network)
        }
    }
    
    func deleteComment(groupId: String, commentId: String, postId: String) async -> Result<Void, BoardError> {
        do {
            try await Firestore.firestore()
                .collection("groups")
                .document(groupId)
                .collection("comments")
                .document(commentId)
                .delete()
            
            // 게시글의 댓글 수 업데이트
            try await updateCommentCount(groupId: groupId, postId: postId)
            
            return .success(())
        } catch {
            return .failure(.network)
        }
    }
    
    // MARK: - 좋아요 및 상호작용 기능
    
    /**
     * 게시글에 대한 좋아요 상태를 토글 (좋아요 ↔ 좋아요 취소)
     * 
     * 동작 로직:
     * - 이미 좋아요를 누른 경우: 좋아요 취소 (likedByUsers에서 제거, likes 감소)
     * - 좋아요를 누르지 않은 경우: 좋아요 추가 (likedByUsers에 추가, likes 증가)
     * - 좋아요 수는 0 아래로 내려가지 않도록 보장
     * 
     * - Parameters:
     *   - groupId: 게시글이 속한 그룹 ID
     *   - postId: 좋아요를 토글할 게시글 ID
     *   - userId: 좋아요를 누르는 사용자 ID
     * - Returns: 성공 시 업데이트된 PostModel, 실패 시 BoardError
     */
    func toggleLike(groupId: String, postId: String, userId: String) async -> Result<PostModel, BoardError> {
        do {
            let postRef = Firestore.firestore()
                .collection("groups")
                .document(groupId)
                .collection("posts")
                .document(postId)
            
            // 현재 게시글 정보 가져오기
            let document = try await postRef.getDocument()
            guard let post = try? document.data(as: PostModel.self) else {
                return .failure(.decodingFailed)
            }
            
            var likedByUsers = post.likedByUsers
            var likes = post.likes
            var isLikedByAuthUser = post.isLikedByAuthUser
            
            if likedByUsers.contains(userId) {
                // 좋아요 취소
                likedByUsers.removeAll { $0 == userId }
                likes = max(0, likes - 1)
                isLikedByAuthUser = false
            } else {
                // 좋아요 추가
                likedByUsers.append(userId)
                likes += 1
                isLikedByAuthUser = true
            }
            
            try await postRef.updateData([
                "likes": likes,
                "likedByUsers": likedByUsers,
                "isLikedByAuthUser": isLikedByAuthUser
            ])
            
            // 업데이트된 게시글 정보 반환
            var updatedPost = post
            updatedPost.likes = likes
            updatedPost.likedByUsers = likedByUsers
            updatedPost.isLikedByAuthUser = isLikedByAuthUser
            
            return .success(updatedPost)
        } catch {
            return .failure(.network)
        }
    }
    
    // MARK: - 댓글 좋아요 토글
    func toggleCommentLike(groupId: String, commentId: String, userId: String) async -> Result<CommentModel, BoardError> {
        do {
            let commentRef = Firestore.firestore()
                .collection("groups")
                .document(groupId)
                .collection("comments")
                .document(commentId)
            
            // 현재 댓글 정보 가져오기
            let document = try await commentRef.getDocument()
            guard let comment = try? document.data(as: CommentModel.self) else {
                return .failure(.decodingFailed)
            }
            
            var likedByUsers = comment.likedByUsers
            var likes = comment.likes
            var isLikedByAuthUser = comment.isLikedByAuthUser
            
            if likedByUsers.contains(userId) {
                // 좋아요 취소
                likedByUsers.removeAll { $0 == userId }
                likes = max(0, likes - 1)
                isLikedByAuthUser = false
            } else {
                // 좋아요 추가
                likedByUsers.append(userId)
                likes += 1
                isLikedByAuthUser = true
            }
            
            try await commentRef.updateData([
                "likes": likes,
                "likedByUsers": likedByUsers,
                "isLikedByAuthUser": isLikedByAuthUser
            ])
            
            // 업데이트된 댓글 정보 반환
            var updatedComment = comment
            updatedComment.likes = likes
            updatedComment.likedByUsers = likedByUsers
            updatedComment.isLikedByAuthUser = isLikedByAuthUser
            
            return .success(updatedComment)
        } catch {
            return .failure(.network)
        }
    }
    
    // MARK: - 조회수 업데이트
    func incrementViewCount(groupId: String, postId: String) async -> Result<Int, BoardError> {
        do {
            // 먼저 현재 조회수를 가져옴
            let document = try await Firestore.firestore()
                .collection("groups")
                .document(groupId)
                .collection("posts")
                .document(postId)
                .getDocument()

            guard let data = document.data(),
                  let currentViewCount = data["viewCount"] as? Int else {
                // viewCount가 없으면 1로 설정
                try await Firestore.firestore()
                    .collection("groups")
                    .document(groupId)
                    .collection("posts")
                    .document(postId)
                    .updateData([
                        "viewCount": 1
                    ])
                return .success(1)
            }

            // 조회수를 1 증가시킴
            let newViewCount = currentViewCount + 1
            try await Firestore.firestore()
                .collection("groups")
                .document(groupId)
                .collection("posts")
                .document(postId)
                .updateData([
                    "viewCount": newViewCount
                ])

            return .success(newViewCount)
        } catch {
            return .failure(.network)
        }
    }
    
    // MARK: - 카테고리별 게시글 조회
    func fetchPostsByCategory(groupId: String, category: String, limit: Int = 20) async -> Result<[PostModel], BoardError> {
        do {
            // 먼저 모든 게시글을 가져온 후 클라이언트에서 필터링
            let documents = try await Firestore.firestore()
                .collection("groups")
                .document(groupId)
                .collection("posts")
                .order(by: "timestamp", descending: true)
                .limit(to: 100) // 더 많은 게시글을 가져와서 필터링
                .getDocuments()
                .documents
            
            var posts: [PostModel] = []
            let currentUserId = AuthManager.shared.currentUser?.uid
            
            for document in documents {
                do {
                    var post = try document.data(as: PostModel.self)

                    // 사용자 정보를 users 컬렉션에서 가져와서 업데이트
                    var updatedUser: UserModel? = post.user
                    if let userDoc = try? await Firestore.firestore()
                        .collection("users")
                        .document(post.ownerUid)
                        .getDocument(),
                       let userData = try? userDoc.data(as: UserData.self) {

                        // 그룹 별명 가져오기
                        var displayName = userData.name // 기본값: 본명
                        if let groupDoc = try? await Firestore.firestore()
                            .collection("groups")
                            .document(groupId)
                            .getDocument(),
                           let groupData = try? groupDoc.data(as: GroupData.self),
                           let nickname = groupData.members[post.ownerUid] {
                            displayName = nickname // 별명이 있으면 별명 사용
                        }

                        // UserData를 UserModel로 변환
                        updatedUser = UserModel(
                            id: userData.id,
                            email: userData.email,
                            username: displayName,
                            profileImageUrl: userData.profileImageUrl,
                            bio: userData.bio,
                            link: nil,
                            isPrivateProfile: false,
                            isFollowedByAuthUser: false,
                            groupIds: userData.groupIds
                        )
                    }

                    // 현재 사용자의 좋아요 상태 초기화
                    var isLiked = false
                    if let userId = currentUserId {
                        isLiked = post.likedByUsers.contains(userId)
                    }

                    // 클라이언트에서 카테고리 필터링
                    if post.category == category {
                        // 업데이트된 정보로 새 PostModel 생성
                        let updatedPost = PostModel(
                            postID: post.postID,
                            ownerUid: post.ownerUid,
                            title: post.title,
                            caption: post.caption,
                            timestamp: post.timestamp,
                            likes: post.likes,
                            isLikedByAuthUser: isLiked,
                            likedByUsers: post.likedByUsers,
                            user: updatedUser,
                            commentCount: post.commentCount,
                            viewCount: post.viewCount,
                            imageUrls: post.imageUrls,
                            category: post.category
                        )
                        posts.append(updatedPost)
                    }
                } catch {
                    // 개별 게시글 디코딩 실패는 전체 실패로 처리하지 않고 해당 게시글만 건너뜀
                    continue
                }
            }
            
            // 공지사항과 일반글을 분리하여 정렬
            let sortedPosts = sortPostsByCategory(posts)

            // limit 적용
            let limitedPosts = Array(sortedPosts.prefix(limit))

            return .success(limitedPosts)
        } catch {
            return .failure(.network)
        }
    }
    
    // MARK: - 검색 기능
    /**
     * 키워드와 검색 옵션으로 게시글 검색
     *
     * - Parameters:
     *   - groupId: 검색할 그룹 ID
     *   - keyword: 검색 키워드
     *   - option: 검색 옵션 (제목, 제목+내용, 내용)
     *   - categories: 검색할 카테고리 목록
     *   - limit: 최대 검색 결과 수
     * - Returns: 검색된 게시글 배열
     */
    func searchPosts(groupId: String, keyword: String, option: SearchOption, categories: [String], limit: Int = 100) async -> Result<[PostModel], BoardError> {
        do {
            // 모든 게시글을 가져온 후 클라이언트에서 필터링
            let documents = try await Firestore.firestore()
                .collection("groups")
                .document(groupId)
                .collection("posts")
                .order(by: "timestamp", descending: true)
                .limit(to: limit)
                .getDocuments()
                .documents

            var posts: [PostModel] = []
            let currentUserId = AuthManager.shared.currentUser?.uid
            let lowercasedKeyword = keyword.lowercased()

            for document in documents {
                do {
                    var post = try document.data(as: PostModel.self)

                    // 카테고리 필터링
                    guard categories.contains(post.category) else {
                        continue
                    }

                    // 검색 옵션에 따른 필터링
                    var shouldInclude = false

                    switch option {
                    case .title:
                        shouldInclude = post.title.lowercased().contains(lowercasedKeyword)
                    case .titleAndContent:
                        shouldInclude = post.title.lowercased().contains(lowercasedKeyword) ||
                                       post.caption.lowercased().contains(lowercasedKeyword)
                    case .content:
                        shouldInclude = post.caption.lowercased().contains(lowercasedKeyword)
                    }

                    if !shouldInclude {
                        continue
                    }

                    // 사용자 정보를 users 컬렉션에서 가져와서 업데이트
                    var updatedUser: UserModel? = post.user
                    if let userDoc = try? await Firestore.firestore()
                        .collection("users")
                        .document(post.ownerUid)
                        .getDocument(),
                       let userData = try? userDoc.data(as: UserData.self) {

                        // 그룹 별명 가져오기
                        var displayName = userData.name // 기본값: 본명
                        if let groupDoc = try? await Firestore.firestore()
                            .collection("groups")
                            .document(groupId)
                            .getDocument(),
                           let groupData = try? groupDoc.data(as: GroupData.self),
                           let nickname = groupData.members[post.ownerUid] {
                            displayName = nickname // 별명이 있으면 별명 사용
                        }

                        // UserData를 UserModel로 변환
                        updatedUser = UserModel(
                            id: userData.id,
                            email: userData.email,
                            username: displayName,
                            profileImageUrl: userData.profileImageUrl,
                            bio: userData.bio,
                            link: nil,
                            isPrivateProfile: false,
                            isFollowedByAuthUser: false,
                            groupIds: userData.groupIds
                        )
                    }

                    // 현재 사용자의 좋아요 상태 초기화
                    var isLiked = false
                    if let userId = currentUserId {
                        isLiked = post.likedByUsers.contains(userId)
                    }

                    // 업데이트된 정보로 새 PostModel 생성
                    let updatedPost = PostModel(
                        postID: post.postID,
                        ownerUid: post.ownerUid,
                        title: post.title,
                        caption: post.caption,
                        timestamp: post.timestamp,
                        likes: post.likes,
                        isLikedByAuthUser: isLiked,
                        likedByUsers: post.likedByUsers,
                        user: updatedUser,
                        commentCount: post.commentCount,
                        viewCount: post.viewCount,
                        imageUrls: post.imageUrls,
                        category: post.category
                    )
                    posts.append(updatedPost)
                } catch {
                    continue
                }
            }

            // 공지사항과 일반글을 분리하여 정렬
            let sortedPosts = sortPostsByCategory(posts)

            return .success(sortedPosts)
        } catch {
            return .failure(.network)
        }
    }

    // MARK: - 다중 카테고리별 게시글 조회
    func fetchPostsByCategories(groupId: String, categories: [String], limit: Int = 20) async -> Result<[PostModel], BoardError> {
        do {
            // 먼저 모든 게시글을 가져온 후 클라이언트에서 필터링
            let documents = try await Firestore.firestore()
                .collection("groups")
                .document(groupId)
                .collection("posts")
                .order(by: "timestamp", descending: true)
                .limit(to: 100) // 더 많은 게시글을 가져와서 필터링
                .getDocuments()
                .documents
            
            var posts: [PostModel] = []
            let currentUserId = AuthManager.shared.currentUser?.uid
            
            for document in documents {
                do {
                    var post = try document.data(as: PostModel.self)

                    // 클라이언트에서 다중 카테고리 필터링
                    if !categories.contains(post.category) {
                        continue
                    }

                    // 사용자 정보를 users 컬렉션에서 가져와서 업데이트
                    var updatedUser: UserModel? = post.user
                    if let userDoc = try? await Firestore.firestore()
                        .collection("users")
                        .document(post.ownerUid)
                        .getDocument(),
                       let userData = try? userDoc.data(as: UserData.self) {

                        // 그룹 별명 가져오기
                        var displayName = userData.name // 기본값: 본명
                        if let groupDoc = try? await Firestore.firestore()
                            .collection("groups")
                            .document(groupId)
                            .getDocument(),
                           let groupData = try? groupDoc.data(as: GroupData.self),
                           let nickname = groupData.members[post.ownerUid] {
                            displayName = nickname // 별명이 있으면 별명 사용
                        }

                        // UserData를 UserModel로 변환
                        updatedUser = UserModel(
                            id: userData.id,
                            email: userData.email,
                            username: displayName,
                            profileImageUrl: userData.profileImageUrl,
                            bio: userData.bio,
                            link: nil,
                            isPrivateProfile: false,
                            isFollowedByAuthUser: false,
                            groupIds: userData.groupIds
                        )
                    }

                    // 현재 사용자의 좋아요 상태 초기화
                    var isLiked = false
                    if let userId = currentUserId {
                        isLiked = post.likedByUsers.contains(userId)
                    }

                    // 업데이트된 정보로 새 PostModel 생성
                    let updatedPost = PostModel(
                        postID: post.postID,
                        ownerUid: post.ownerUid,
                        title: post.title,
                        caption: post.caption,
                        timestamp: post.timestamp,
                        likes: post.likes,
                        isLikedByAuthUser: isLiked,
                        likedByUsers: post.likedByUsers,
                        user: updatedUser,
                        commentCount: post.commentCount,
                        viewCount: post.viewCount,
                        imageUrls: post.imageUrls,
                        category: post.category
                    )
                    posts.append(updatedPost)
                } catch {
                    // 개별 게시글 디코딩 실패는 전체 실패로 처리하지 않고 해당 게시글만 건너뜀
                    continue
                }
            }

            // 공지사항과 일반글을 분리하여 정렬
            let sortedPosts = sortPostsByCategory(posts)

            // limit 적용
            let limitedPosts = Array(sortedPosts.prefix(limit))

            return .success(limitedPosts)
        } catch {
            return .failure(.network)
        }
    }

    // MARK: - 내부 헬퍼 메서드들
    
    /**
     * 특정 게시글의 댓글 수를 실시간으로 업데이트
     * 댓글 추가/삭제 시 호출되어 게시글의 commentCount 필드를 정확하게 유지
     * 
     * - Parameters:
     *   - groupId: 그룹 ID
     *   - postId: 댓글 수를 업데이트할 게시글 ID
     * - Throws: Firestore 조회/업데이트 실패 시 에러
     */
    private func updateCommentCount(groupId: String, postId: String) async throws {
        let comments = try await Firestore.firestore()
            .collection("groups")
            .document(groupId)
            .collection("comments")
            .whereField("postID", isEqualTo: postId)
            .getDocuments()
            .documents
        
        try await Firestore.firestore()
            .collection("groups")
            .document(groupId)
            .collection("posts")
            .document(postId)
            .updateData([
                "commentCount": comments.count
            ])
    }
    
    /**
     * 게시글 삭제 시 연관된 모든 댓글들을 일괄 삭제
     * 게시글과 댓글 간 데이터 무결성 유지를 위한 캐스케이드 삭제 기능
     * 
     * - Parameters:
     *   - groupId: 그룹 ID
     *   - postId: 삭제된 게시글 ID
     * - Throws: Firestore 조회/삭제 실패 시 에러
     */
    private func deleteCommentsForPost(groupId: String, postId: String) async throws {
        let comments = try await Firestore.firestore()
            .collection("groups")
            .document(groupId)
            .collection("comments")
            .whereField("postID", isEqualTo: postId)
            .getDocuments()
            .documents
        
        for comment in comments {
            try await comment.reference.delete()
        }
        
    }

    /**
     * 게시글을 카테고리별로 정렬하는 헬퍼 메서드
     * 공지사항을 상단에 고정하고, 그 아래 일반글을 시간순으로 배치
     *
     * - Parameter posts: 정렬할 게시글 배열
     * - Returns: 정렬된 게시글 배열 (공지사항 -> 일반글 순)
     */
    private func sortPostsByCategory(_ posts: [PostModel]) -> [PostModel] {
        // 공지사항과 일반글 분리
        let noticePosts = posts.filter { $0.category == "공지사항" }
            .sorted { $0.timestamp > $1.timestamp } // 공지사항도 시간순 정렬

        let generalPosts = posts.filter { $0.category != "공지사항" }
            .sorted { $0.timestamp > $1.timestamp } // 일반글 시간순 정렬

        // 공지사항을 먼저, 그 다음 일반글 순으로 배치
        return noticePosts + generalPosts
    }
}
