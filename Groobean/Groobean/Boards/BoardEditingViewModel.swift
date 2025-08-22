//
//  PostEditingViewModel.swift
//  Groobean
//
//  Created by 문주성 on 7/24/25.
//

import Foundation
import UIKit
import Combine
import SwiftUI

@MainActor
class BoardEditingViewModel: ObservableObject {
    @Published var title: String = ""
    @Published var content: String = ""
    @Published var selectedImages: [UIImage] = []
    @Published var selectedCategory: String = "일반"
    @Published var isPosting = false
    @Published var errorMessage: String?
    @Published var showError = false
    @Published var existingImages: [String] = []
    
    // 글자 수 제한
    private let maxTitleLength = 100
    private let maxContentLength = 2000
    private let maxImageCount = 5
    private let groupId: String
    
    // Combine cancellables
    private var cancellables = Set<AnyCancellable>()
    
    init(groupId: String = "TeamGroobean") {
        self.groupId = groupId
        setupValidation()
    }
    
    // MARK: - Validation Setup
    private func setupValidation() {
        // 제목과 내용이 변경될 때마다 유효성 검사
        Publishers.CombineLatest($title, $content)
            .map { title, content in
                !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
                !content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            }
            .assign(to: \.canPost, on: self)
            .store(in: &cancellables)
    }
    
    // MARK: - Computed Properties
    var canPost: Bool = false
    
    var titleCharacterCount: Int {
        title.count
    }
    
    var contentCharacterCount: Int {
        content.count
    }
    
    var remainingTitleCharacters: Int {
        maxTitleLength - titleCharacterCount
    }
    
    var remainingContentCharacters: Int {
        maxContentLength - contentCharacterCount
    }
    
    var canAddMoreImages: Bool {
        selectedImages.count < maxImageCount
    }
    
    // MARK: - Image Management
    func addImages(_ images: [UIImage]) {
        let availableSlots = maxImageCount - selectedImages.count
        let imagesToAdd = Array(images.prefix(availableSlots))
        selectedImages.append(contentsOf: imagesToAdd)
    }
    
    func removeImage(at index: Int) {
        guard index < selectedImages.count else { return }
        selectedImages.remove(at: index)
    }
    
    func clearImages() {
        selectedImages.removeAll()
    }
    
    // MARK: - Validation
    func validateTitle() -> Bool {
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        return !trimmedTitle.isEmpty && trimmedTitle.count <= maxTitleLength
    }
    
    func validateContent() -> Bool {
        let trimmedContent = content.trimmingCharacters(in: .whitespacesAndNewlines)
        return !trimmedContent.isEmpty && trimmedContent.count <= maxContentLength
    }
    
    func validateForm() -> Bool {
        return validateTitle() && validateContent()
    }
    
    // MARK: - Post Creation
    func createPost() async -> Result<PostModel, PostError> {
        guard validateForm() else {
            return .failure(.validationFailed)
        }
        
        guard let currentUser = AuthManager.shared.currentUser else {
            return .failure(.validationFailed)
        }
        
        isPosting = true
        defer { isPosting = false }
        
        do {
            // 이미지 업로드
            let imageUrls = try await uploadImages(selectedImages)
            
            // 사용자 정보 생성
            let userModel = UserModel(
                id: currentUser.uid,
                email: currentUser.email ?? "",
                username: AuthManager.shared.currentUserData?.name ?? "Unknown User",
                profileImageUrl: nil,
                bio: nil,
                link: nil,
                isPrivateProfile: false,
                isFollowedByAuthUser: false
            )
            
            // 새 게시글 생성
            let newPost = PostModel(
                postID: UUID().uuidString,
                ownerUid: currentUser.uid,
                title: title.trimmingCharacters(in: .whitespacesAndNewlines),
                caption: content.trimmingCharacters(in: .whitespacesAndNewlines),
                timestamp: Date(),
                likes: 0,
                isLikedByAuthUser: false,
                likedByUsers: [],
                user: userModel,
                commentCount: 0,
                imageUrls: imageUrls,
                category: selectedCategory,
                groupId: groupId
            )
            
            // Firestore에 저장
            let result = await BoardManager.shared.uploadPost(groupId: groupId, post: newPost)
            
            switch result {
            case .success(let post):
                return .success(post)
            case .failure(let error):
                return .failure(.uploadFailed(error.localizedDescription))
            }
        } catch {
            return .failure(.uploadFailed(error.localizedDescription))
        }
    }
    
    // MARK: - Post Update
    func updatePost(postToEdit: PostModel) async -> Result<PostModel, PostError> {
        guard validateForm() else {
            return .failure(.validationFailed)
        }
        
        guard let currentUser = AuthManager.shared.currentUser else {
            return .failure(.validationFailed)
        }
        
        isPosting = true
        defer { isPosting = false }
        
        do {
            // 새로 추가된 이미지들 업로드
            let newImageUrls = try await uploadImages(selectedImages)
            
            // 기존 이미지와 새 이미지 합치기
            let allImageUrls = existingImages + newImageUrls
            
            // 사용자 정보 생성
            let userModel = UserModel(
                id: currentUser.uid,
                email: currentUser.email ?? "",
                username: AuthManager.shared.currentUserData?.name ?? "Unknown User",
                profileImageUrl: nil,
                bio: nil,
                link: nil,
                isPrivateProfile: false,
                isFollowedByAuthUser: false
            )
            
            // 업데이트된 게시글 생성
            let updatedPost = PostModel(
                postID: postToEdit.postID,
                ownerUid: currentUser.uid,
                title: title.trimmingCharacters(in: .whitespacesAndNewlines),
                caption: content.trimmingCharacters(in: .whitespacesAndNewlines),
                timestamp: postToEdit.timestamp, // 원래 타임스탬프 유지
                likes: postToEdit.likes,
                isLikedByAuthUser: postToEdit.isLikedByAuthUser,
                likedByUsers: postToEdit.likedByUsers,
                user: userModel,
                commentCount: postToEdit.commentCount,
                imageUrls: allImageUrls,
                category: selectedCategory,
                groupId: groupId
            )
            
            // Firestore에 업데이트
            let result = await BoardManager.shared.updatePost(groupId: groupId, post: updatedPost)
            
            switch result {
            case .success(let post):
                return .success(post)
            case .failure(let error):
                return .failure(.uploadFailed(error.localizedDescription))
            }
        } catch {
            return .failure(.uploadFailed(error.localizedDescription))
        }
    }
    
    // MARK: - Image Upload
    private func uploadImages(_ images: [UIImage]) async throws -> [String] {
        var uploadedUrls: [String] = []
        
        for image in images {
            if let url = await ImageManager.uploadImage(uiImage: image, path: .post) {
                uploadedUrls.append(url)
            }
        }
        
        return uploadedUrls
    }
    
    // MARK: - Form Reset
    func resetForm() {
        title = ""
        content = ""
        selectedImages.removeAll()
        selectedCategory = "일반"
        errorMessage = nil
        showError = false
    }
    
    // MARK: - Error Handling
    func showError(_ message: String) {
        errorMessage = message
        showError = true
    }
}

// MARK: - Post Error Types
enum PostError: LocalizedError {
    case validationFailed
    case uploadFailed(String)
    case networkError
    case unknown
    
    var errorDescription: String? {
        switch self {
        case .validationFailed:
            return "입력 내용을 확인해주세요."
        case .uploadFailed(let message):
            return "업로드 실패: \(message)"
        case .networkError:
            return "네트워크 연결을 확인해주세요."
        case .unknown:
            return "알 수 없는 오류가 발생했습니다."
        }
    }
}
