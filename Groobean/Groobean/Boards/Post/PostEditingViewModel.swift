//
//  PostEditingViewModel.swift
//  Groobean
//
//  Created by 문주성 on 7/24/25.
//

import Foundation
import UIKit
import Combine

@MainActor
class PostEditingViewModel: ObservableObject {
    @Published var title: String = ""
    @Published var content: String = ""
    @Published var selectedImages: [UIImage] = []
    @Published var isPosting = false
    @Published var errorMessage: String?
    @Published var showError = false
    
    // 글자 수 제한
    private let maxTitleLength = 100
    private let maxContentLength = 2000
    private let maxImageCount = 5
    
    // Combine cancellables
    private var cancellables = Set<AnyCancellable>()
    
    init() {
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
        
        isPosting = true
        defer { isPosting = false }
        
        do {
            // 이미지 업로드 (실제 구현에서는 Firebase Storage 등 사용)
            let imageUrls = try await uploadImages(selectedImages)
            
            // 새 게시글 생성
            let newPost = PostModel(
                postID: UUID().uuidString,
                ownerUid: "currentUser", // 실제로는 AuthManager에서 가져옴
                title: title.trimmingCharacters(in: .whitespacesAndNewlines),
                caption: content.trimmingCharacters(in: .whitespacesAndNewlines),
                timestamp: Date(),
                likes: 0,
                isLikedByAuthUser: false,
                likedByUsers: [],
                user: BoardViewPreviewData.sampleUsers.first { $0.id == "currentUser" },
                commentCount: 0
            )
            
            // 실제 구현에서는 Firebase Firestore에 저장
            // await savePostToFirestore(newPost, imageUrls: imageUrls)
            
            return .success(newPost)
        } catch {
            return .failure(.uploadFailed(error.localizedDescription))
        }
    }
    
    // MARK: - Image Upload (Mock Implementation)
    private func uploadImages(_ images: [UIImage]) async throws -> [String] {
        // 실제 구현에서는 Firebase Storage를 사용
        // 현재는 Mock 구현
        try await Task.sleep(nanoseconds: 1_000_000_000) // 1초 딜레이
        
        return images.enumerated().map { index, _ in
            "https://example.com/image_\(index).jpg"
        }
    }
    
    // MARK: - Form Reset
    func resetForm() {
        title = ""
        content = ""
        selectedImages.removeAll()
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
