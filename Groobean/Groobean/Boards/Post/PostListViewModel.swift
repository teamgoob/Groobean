//
//  PostListViewModel.swift
//  Groobean
//
//  Created by 문주성 on 7/24/25.
//

import Foundation
import Combine

@MainActor
class PostListViewModel: ObservableObject {
    @Published var posts: [PostModel] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var showError = false
    
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        loadPosts()
    }
    
    // MARK: - Load Posts
    func loadPosts() {
        isLoading = true
        
        // 실제 구현에서는 Firebase Firestore에서 데이터를 가져옴
        // 현재는 샘플 데이터 사용
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            self.posts = BoardViewPreviewData.sampleGrooBeanPosts
            self.isLoading = false
        }
    }
    
    // MARK: - Add New Post
    func addNewPost(_ post: PostModel) {
        // 새 게시글을 목록 맨 앞에 추가
        posts.insert(post, at: 0)
    }
    
    // MARK: - Update Post
    func updatePost(_ updatedPost: PostModel) {
        if let index = posts.firstIndex(where: { $0.postID == updatedPost.postID }) {
            posts[index] = updatedPost
        }
    }
    
    // MARK: - Delete Post
    func deletePost(postID: String) {
        posts.removeAll { $0.postID == postID }
    }
    
    // MARK: - Toggle Like
    func toggleLike(for postID: String) {
        if let index = posts.firstIndex(where: { $0.postID == postID }) {
            posts[index].isLikedByAuthUser.toggle()
            
            if posts[index].isLikedByAuthUser {
                posts[index].likes += 1
                if !posts[index].likedByUsers.contains("currentUser") {
                    posts[index].likedByUsers.append("currentUser")
                }
            } else {
                posts[index].likes = max(0, posts[index].likes - 1)
                posts[index].likedByUsers.removeAll { $0 == "currentUser" }
            }
        }
    }
    
    // MARK: - Get Comment Count
    func getCommentCount(for postID: String) -> Int {
        return BoardViewPreviewData.getCommentCountForPost(postId: postID)
    }
    
    // MARK: - Get View Count
    func getViewCount(for postID: String) -> Int {
        switch postID {
        case "post1": return 23
        case "post2": return 423
        case "post3": return 1052
        default: return Int.random(in: 10...1000)
        }
    }
    
    // MARK: - Refresh Posts
    func refreshPosts() {
        loadPosts()
    }
    
    // MARK: - Error Handling
    func showError(_ message: String) {
        errorMessage = message
        showError = true
    }
}
