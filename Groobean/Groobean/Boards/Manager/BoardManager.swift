//
//  BoardManager.swift
//  Groobean
//
//  Created by 문주성 on 8/15/25.
//

import FirebaseFirestore

enum BoardError: Error, LocalizedError {
    case permissionDenied
    case decodingFailed
    case network
    case postNotFound
    case commentNotFound
    case invalidData
    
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

class BoardManager {
    static let shared = BoardManager()
    private init() {}
    
    // MARK: - 게시글 관련 메서드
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
                    category: post.category,
                    groupId: post.groupId
                )
            }
            
            let encodedPost = try Firestore.Encoder().encode(postToUpload)
            try await Firestore.firestore()
                .collection("boards")
                .document(groupId)
                .collection("posts")
                .document(post.postID)
                .setData(encodedPost)
            
            // 댓글 수 업데이트
            try await updateCommentCount(groupId: groupId, postId: post.postID)
            
            print("✅ 게시글 업로드 성공: \(post.postID)")
            return .success(postToUpload)
        } catch {
            print("❌ 게시글 업로드 실패: \(error.localizedDescription)")
            return .failure(.network)
        }
    }
    
    func fetchPosts(groupId: String, limit: Int = 20) async -> Result<[PostModel], BoardError> {
        do {
            let documents = try await Firestore.firestore()
                .collection("boards")
                .document(groupId)
                .collection("posts")
                .order(by: "timestamp", descending: true)
                .limit(to: limit)
                .getDocuments()
                .documents
            
            var posts: [PostModel] = []
            let currentUserId = AuthManager.shared.currentUser?.uid
            
            for document in documents {
                do {
                    var post = try document.data(as: PostModel.self)
                    
                    // 현재 사용자의 좋아요 상태 초기화
                    if let userId = currentUserId {
                        post.isLikedByAuthUser = post.likedByUsers.contains(userId)
                    } else {
                        post.isLikedByAuthUser = false
                    }
                    
                    posts.append(post)
                } catch {
                    print("❌ 게시글 디코딩 실패 (문서 ID: \(document.documentID)): \(error.localizedDescription)")
                    print("❌ 문서 데이터: \(document.data())")
                    // 개별 게시글 디코딩 실패는 전체 실패로 처리하지 않고 해당 게시글만 건너뜀
                    continue
                }
            }
            
            print("✅ 게시글 목록 조회 성공: \(posts.count)개")
            return .success(posts)
        } catch {
            print("❌ 게시글 목록 조회 실패: \(error.localizedDescription)")
            return .failure(.network)
        }
    }
    
    func fetchPost(groupId: String, postId: String) async -> Result<PostModel, BoardError> {
        do {
            let document = try await Firestore.firestore()
                .collection("boards")
                .document(groupId)
                .collection("posts")
                .document(postId)
                .getDocument()
            
            guard document.exists else {
                print("❌ 게시글을 찾을 수 없음: \(postId)")
                return .failure(.postNotFound)
            }
            
            do {
                let post = try document.data(as: PostModel.self)
                print("✅ 게시글 조회 성공: \(postId)")
                return .success(post)
            } catch {
                print("❌ 게시글 디코딩 실패 (문서 ID: \(postId)): \(error.localizedDescription)")
                return .failure(.decodingFailed)
            }
        } catch {
            print("❌ 게시글 조회 실패: \(error.localizedDescription)")
            return .failure(.network)
        }
    }
    
    func deletePost(groupId: String, postId: String) async -> Result<Void, BoardError> {
        do {
            try await Firestore.firestore()
                .collection("boards")
                .document(groupId)
                .collection("posts")
                .document(postId)
                .delete()
            
            // 관련 댓글들도 삭제
            try await deleteCommentsForPost(groupId: groupId, postId: postId)
            
            print("✅ 게시글 삭제 성공: \(postId)")
            return .success(())
        } catch {
            print("❌ 게시글 삭제 실패: \(error.localizedDescription)")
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
                .collection("boards")
                .document(groupId)
                .collection("posts")
                .document(post.postID)
                .setData(encodedPost)
            
            print("✅ 게시글 수정 성공: \(post.postID)")
            return .success(updatedPost)
        } catch {
            print("❌ 게시글 수정 실패: \(error.localizedDescription)")
            return .failure(.network)
        }
    }
    
    // MARK: - 댓글 관련 메서드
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
                    groupId: comment.groupId,
                    replyToUsername: comment.replyToUsername,
                    replyToUserId: comment.replyToUserId
                )
            }
            
            let encodedComment = try Firestore.Encoder().encode(commentToUpload)
            
            try await Firestore.firestore()
                .collection("boards")
                .document(groupId)
                .collection("comments")
                .document(comment.commentID)
                .setData(encodedComment)
            
            // 게시글의 댓글 수 업데이트
            try await updateCommentCount(groupId: groupId, postId: comment.postID)
            
            print("✅ 댓글 업로드 성공: \(comment.commentID)")
            return .success(commentToUpload)
        } catch {
            print("❌ 댓글 업로드 실패: \(error.localizedDescription)")
            return .failure(.network)
        }
    }
    
    func fetchComments(groupId: String, postId: String) async -> Result<[CommentModel], BoardError> {
        do {
            let documents = try await Firestore.firestore()
                .collection("boards")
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
                    
                    // 현재 사용자의 좋아요 상태 초기화
                    if let userId = currentUserId {
                        comment.isLikedByAuthUser = comment.likedByUsers.contains(userId)
                    } else {
                        comment.isLikedByAuthUser = false
                    }
                    
                    comments.append(comment)
                } catch {
                    print("❌ 댓글 디코딩 실패 (문서 ID: \(document.documentID)): \(error.localizedDescription)")
                    // 개별 댓글 디코딩 실패는 전체 실패로 처리하지 않고 해당 댓글만 건너뜀
                    continue
                }
            }
            
            print("✅ 댓글 목록 조회 성공: \(comments.count)개")
            return .success(comments)
        } catch {
            print("❌ 댓글 목록 조회 실패: \(error.localizedDescription)")
            return .failure(.network)
        }
    }
    
    func deleteComment(groupId: String, commentId: String, postId: String) async -> Result<Void, BoardError> {
        do {
            try await Firestore.firestore()
                .collection("boards")
                .document(groupId)
                .collection("comments")
                .document(commentId)
                .delete()
            
            // 게시글의 댓글 수 업데이트
            try await updateCommentCount(groupId: groupId, postId: postId)
            
            print("✅ 댓글 삭제 성공: \(commentId)")
            return .success(())
        } catch {
            print("❌ 댓글 삭제 실패: \(error.localizedDescription)")
            return .failure(.network)
        }
    }
    
    // MARK: - 좋아요 관련 메서드
    func toggleLike(groupId: String, postId: String, userId: String) async -> Result<PostModel, BoardError> {
        do {
            let postRef = Firestore.firestore()
                .collection("boards")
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
            
            print("✅ 좋아요 토글 성공: \(postId)")
            return .success(updatedPost)
        } catch {
            print("❌ 좋아요 토글 실패: \(error.localizedDescription)")
            return .failure(.network)
        }
    }
    
    // MARK: - 댓글 좋아요 토글
    func toggleCommentLike(groupId: String, commentId: String, userId: String) async -> Result<CommentModel, BoardError> {
        do {
            let commentRef = Firestore.firestore()
                .collection("boards")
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
            
            print("✅ 댓글 좋아요 토글 성공: \(commentId)")
            return .success(updatedComment)
        } catch {
            print("❌ 댓글 좋아요 토글 실패: \(error.localizedDescription)")
            return .failure(.network)
        }
    }
    
    // MARK: - 조회수 업데이트
    func incrementViewCount(groupId: String, postId: String) async -> Result<Void, BoardError> {
        do {
            // 먼저 현재 조회수를 가져옴
            let document = try await Firestore.firestore()
                .collection("boards")
                .document(groupId)
                .collection("posts")
                .document(postId)
                .getDocument()
            
            guard let data = document.data(),
                  let currentViewCount = data["viewCount"] as? Int else {
                // viewCount가 없으면 1로 설정
                try await Firestore.firestore()
                    .collection("boards")
                    .document(groupId)
                    .collection("posts")
                    .document(postId)
                    .updateData([
                        "viewCount": 1
                    ])
                return .success(())
            }
            
            // 조회수를 1 증가시킴
            try await Firestore.firestore()
                .collection("boards")
                .document(groupId)
                .collection("posts")
                .document(postId)
                .updateData([
                    "viewCount": currentViewCount + 1
                ])
            
            print("✅ 조회수 증가 성공: \(postId)")
            return .success(())
        } catch {
            print("❌ 조회수 증가 실패: \(error.localizedDescription)")
            return .failure(.network)
        }
    }
    
    // MARK: - 카테고리별 게시글 조회
    func fetchPostsByCategory(groupId: String, category: String, limit: Int = 20) async -> Result<[PostModel], BoardError> {
        do {
            // 먼저 모든 게시글을 가져온 후 클라이언트에서 필터링
            let documents = try await Firestore.firestore()
                .collection("boards")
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
                    
                    // 현재 사용자의 좋아요 상태 초기화
                    if let userId = currentUserId {
                        post.isLikedByAuthUser = post.likedByUsers.contains(userId)
                    } else {
                        post.isLikedByAuthUser = false
                    }
                    
                    // 클라이언트에서 카테고리 필터링
                    if post.category == category {
                        posts.append(post)
                    }
                } catch {
                    print("❌ 카테고리별 게시글 디코딩 실패 (문서 ID: \(document.documentID)): \(error.localizedDescription)")
                    print("❌ 문서 데이터: \(document.data())")
                    // 개별 게시글 디코딩 실패는 전체 실패로 처리하지 않고 해당 게시글만 건너뜀
                    continue
                }
            }
            
            // limit 적용
            let limitedPosts = Array(posts.prefix(limit))
            
            print("✅ 카테고리별 게시글 조회 성공: \(category) - \(limitedPosts.count)개")
            return .success(limitedPosts)
        } catch {
            print("❌ 카테고리별 게시글 조회 실패: \(error.localizedDescription)")
            return .failure(.network)
        }
    }
    
    // MARK: - 다중 카테고리별 게시글 조회
    func fetchPostsByCategories(groupId: String, categories: [String], limit: Int = 20) async -> Result<[PostModel], BoardError> {
        do {
            // 먼저 모든 게시글을 가져온 후 클라이언트에서 필터링
            let documents = try await Firestore.firestore()
                .collection("boards")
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
                    
                    // 현재 사용자의 좋아요 상태 초기화
                    if let userId = currentUserId {
                        post.isLikedByAuthUser = post.likedByUsers.contains(userId)
                    } else {
                        post.isLikedByAuthUser = false
                    }
                    
                    // 클라이언트에서 다중 카테고리 필터링
                    if categories.contains(post.category) {
                        posts.append(post)
                    }
                } catch {
                    print("❌ 다중 카테고리별 게시글 디코딩 실패 (문서 ID: \(document.documentID)): \(error.localizedDescription)")
                    print("❌ 문서 데이터: \(document.data())")
                    // 개별 게시글 디코딩 실패는 전체 실패로 처리하지 않고 해당 게시글만 건너뜀
                    continue
                }
            }
            
            // limit 적용
            let limitedPosts = Array(posts.prefix(limit))
            
            print("✅ 다중 카테고리별 게시글 조회 성공: \(categories) - \(limitedPosts.count)개")
            return .success(limitedPosts)
        } catch {
            print("❌ 다중 카테고리별 게시글 조회 실패: \(error.localizedDescription)")
            return .failure(.network)
        }
    }
    
    // MARK: - 헬퍼 메서드들
    private func updateCommentCount(groupId: String, postId: String) async throws {
        let comments = try await Firestore.firestore()
            .collection("boards")
            .document(groupId)
            .collection("comments")
            .whereField("postID", isEqualTo: postId)
            .getDocuments()
            .documents
        
        try await Firestore.firestore()
            .collection("boards")
            .document(groupId)
            .collection("posts")
            .document(postId)
            .updateData([
                "commentCount": comments.count
            ])
    }
    
    private func deleteCommentsForPost(groupId: String, postId: String) async throws {
        let comments = try await Firestore.firestore()
            .collection("boards")
            .document(groupId)
            .collection("comments")
            .whereField("postID", isEqualTo: postId)
            .getDocuments()
            .documents
        
        for comment in comments {
            try await comment.reference.delete()
        }
        
        print("✅ 게시글 관련 댓글 삭제 완료: \(comments.count)개")
    }
}
