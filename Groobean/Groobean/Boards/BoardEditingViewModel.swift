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
class BoardEditingViewModel: ObservableObject, ProfanityValidatable {
    @Published var title: String = ""
    @Published var content: String = ""
    @Published var selectedImages: [UIImage] = []
    @Published var selectedCategory: String = "일반"
    @Published var isPosting = false
    @Published var errorMessage: String?
    @Published var showError = false
    @Published var existingImages: [String] = []
    @Published var isCompressing = false
    @Published var compressionProgress: Double = 0.0
    
    // 글자 수 제한
    private let maxTitleLength = 100
    private let maxContentLength = 2000
    private let maxImageCount = 5
    private var groupId: String

    // Combine cancellables
    private var cancellables = Set<AnyCancellable>()

    init(groupId: String? = nil) {
        self.groupId = groupId ?? AuthManager.shared.currentUserData?.selectedGroupId ?? "TeamGroobean"
        setupValidation()
        setupGroupChangeObserver()
    }

    private func setupGroupChangeObserver() {
        NotificationCenter.default.publisher(for: NSNotification.Name("SelectedGroupIdChanged"))
            .sink { [weak self] _ in
                Task { @MainActor in
                    self?.updateGroupId()
                }
            }
            .store(in: &cancellables)
    }

    private func updateGroupId() {
        let newGroupId = AuthManager.shared.currentUserData?.selectedGroupId ?? "TeamGroobean"
        if newGroupId != groupId {
            groupId = newGroupId
        }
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
        // 기존 selectedImages를 초기화하고 새로운 이미지들로 완전히 교체
        // 이렇게 하면 onChange 이벤트로 인한 중복 추가 문제가 해결됨
        let imagesToSet = Array(images.prefix(maxImageCount))
        selectedImages = imagesToSet
    }
    
    func removeImage(at index: Int) {
        guard index < selectedImages.count else { return }
        selectedImages.remove(at: index)
    }
    
    func clearImages() {
        selectedImages.removeAll()
    }
    
    // MARK: - Validation
    func validateForm() async -> Bool {
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedContent = content.trimmingCharacters(in: .whitespacesAndNewlines)

        // 기본 검증
        guard !trimmedTitle.isEmpty && trimmedTitle.count <= maxTitleLength else {
            await MainActor.run {
                errorMessage = "제목을 \(maxTitleLength)자 이내로 입력해주세요."
                showError = true
            }
            return false
        }

        guard !trimmedContent.isEmpty && trimmedContent.count <= maxContentLength else {
            await MainActor.run {
                errorMessage = "내용을 \(maxContentLength)자 이내로 입력해주세요."
                showError = true
            }
            return false
        }

        // 비속어 검증 (백그라운드에서 수행)
        return await validateMultipleProfanity([
            (trimmedTitle, "제목"),
            (trimmedContent, "내용")
        ])
    }
    
    // MARK: - Post Creation
    func createPost() async -> Result<PostModel, PostError> {
        guard await validateForm() else {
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
                profileImageUrl: AuthManager.shared.currentUserData?.profileImageUrl,
                bio: AuthManager.shared.currentUserData?.bio,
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
                category: selectedCategory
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
        guard await validateForm() else {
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
                profileImageUrl: AuthManager.shared.currentUserData?.profileImageUrl,
                bio: AuthManager.shared.currentUserData?.bio,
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
                category: selectedCategory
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
        guard !images.isEmpty else { return [] }
        
        // 이미지 개수 검증
        if images.count > PhotoAttachmentManager.maxCount {
            throw PostError.tooManyImages
        }
        
        await MainActor.run {
            isCompressing = true
            compressionProgress = 0.0
        }
        
        defer {
            Task { @MainActor in
                isCompressing = false
                compressionProgress = 0.0
            }
        }
        
        // UIImage 배열을 FileAttachmentManager 배열로 변환
        var attachments: [FileAttachmentManager] = []
        for (index, image) in images.enumerated() {
            guard let imageData = image.jpegData(compressionQuality: 0.9) else { 
                await MainActor.run {
                    showError("이미지 \(index + 1) 변환 실패")
                }
                continue 
            }
            let attachment = FileAttachmentManager(originalData: imageData)
            attachments.append(attachment)
            
            // 압축 진행률 업데이트
            await MainActor.run {
                compressionProgress = Double(index + 1) / Double(images.count) * 0.3 // 압축은 전체 진행률의 30%
            }
        }
        
        // PhotoAttachmentManager를 통해 이미지 압축 및 검증
        let processedResults = PhotoAttachmentManager.processAndValidate(attachments)
        
        await MainActor.run {
            compressionProgress = 0.5 // 압축 완료
        }
        
        var uploadedUrls: [String] = []
        var failedImages: [String] = []
        var validResults: [(UUID, Data)] = []
        
        // 유효한 결과만 필터링
        for attachment in attachments {
            guard let result = processedResults[attachment.id] else { continue }
            
            if result.isValid {
                validResults.append((attachment.id, result.processedData))
            } else {
                failedImages.append("이미지 크기가 너무 큽니다 (2MB 초과)")
            }
        }
        
        // 압축 실패한 이미지가 있으면 에러 발생
        if !failedImages.isEmpty && validResults.isEmpty {
            throw PostError.imageSizeExceeded
        }
        
        // 업로드 진행
        for (index, (_, processedData)) in validResults.enumerated() {
            if let url = await ImageManager.uploadCompressedImageData(processedData, path: .post) {
                uploadedUrls.append(url)
            } else {
                failedImages.append("업로드 실패 \(index + 1)")
            }
            
            // 업로드 진행률 업데이트
            await MainActor.run {
                compressionProgress = 0.5 + Double(index + 1) / Double(validResults.count) * 0.5
            }
        }
        
        // 일부 이미지 실패 시 경고 메시지 표시
        if !failedImages.isEmpty && !uploadedUrls.isEmpty {
            let errorMessage = failedImages.joined(separator: ", ")
            await MainActor.run {
                showError("일부 이미지 처리 실패: \(errorMessage)")
            }
        } else if uploadedUrls.isEmpty && !images.isEmpty {
            throw PostError.uploadFailed("모든 이미지 업로드 실패")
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
        isCompressing = false
        compressionProgress = 0.0
        existingImages.removeAll()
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
    case imageCompressionFailed
    case imageSizeExceeded
    case tooManyImages
    case networkError
    case unknown
    
    var errorDescription: String? {
        switch self {
        case .validationFailed:
            return "입력 내용을 확인해주세요."
        case .uploadFailed(let message):
            return "업로드 실패: \(message)"
        case .imageCompressionFailed:
            return "이미지 압축에 실패했습니다."
        case .imageSizeExceeded:
            return "이미지 크기가 너무 큽니다. (최대 2MB)"
        case .tooManyImages:
            return "이미지는 최대 5개까지만 첨부할 수 있습니다."
        case .networkError:
            return "네트워크 연결을 확인해주세요."
        case .unknown:
            return "알 수 없는 오류가 발생했습니다."
        }
    }
}
