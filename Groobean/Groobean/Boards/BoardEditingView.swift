//
//  PostEditingView.swift
//  Groobean
//
//  Created by 문주성 on 7/24/25.
//

import SwiftUI
import PhotosUI
import Kingfisher

struct BoardEditingView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = BoardEditingViewModel()
    @State private var groupManager = GroupManager.shared
    @State private var selectedCategory: String = "일반"
    @State private var selectedPhotoItems: [PhotosPickerItem] = []
    
    let onPostCreated: (PostModel) -> Void
    let postToEdit: PostModel?
    
    init(postToEdit: PostModel? = nil, onPostCreated: @escaping (PostModel) -> Void) {
        self.postToEdit = postToEdit
        self.onPostCreated = onPostCreated
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // MARK: - 헤더 오버레이
                if postToEdit != nil {
                    // 수정 모드: 모서리 라운딩 없음
                    Color.clear
                        .frame(height: 0)
                        .padding(.top, 40)
                        .padding(.bottom, 18)
                        .background(Constants.Colors.primaryColor)
                } else {
                    // 새 게시글 모드: 모서리 라운딩 적용
                    Color.clear
                        .frame(height: 0)
                        .padding(.top, 80)
                        .padding(.bottom, 36)
                        .background(Constants.Colors.primaryColor)
                        .clipShape(Constants.RoundedCornerShape(radius: Constants.CornerRadius.block, corners: [.bottomLeft, .bottomRight]))
                }

                // MARK: - 스크롤뷰 (입력 폼)
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        if groupManager.isOwner {
                            categorySelectionView
                        }
                        titleInputView
                        contentInputView
                        imageSelectionView

                        Spacer(minLength: 100)
                    }
                }
                .background(Constants.Colors.backgroundColor)
            }
            .ignoresSafeArea(edges: .top)
            .background(Constants.Colors.backgroundColor)
            .navigationTitle(postToEdit != nil ? "게시글 수정" : "새 게시글")
            .navigationBarTitleDisplayMode(.inline)
            .customBackButton()  // 커스텀 백 버튼 모디파이어 적용
            .background(EnableSwipeBack())  // 스와이프 제스처 활성화
            //탭바 숨김
            .hideFloatingTabBarStacked()
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(postToEdit != nil ? "수정" : "게시") {
                        if postToEdit != nil {
                            updatePost()
                        } else {
                            createPost()
                        }
                    }
                    .foregroundColor(viewModel.canPost ? Constants.Colors.textColor : Constants.Colors.lightGrayColor)
                    .fontWeight(viewModel.canPost ? .bold : .regular)
                    .disabled(!viewModel.canPost || viewModel.isPosting || viewModel.isCompressing)
                }
            }
        }
        .alert("오류", isPresented: $viewModel.showError) {
            Button("확인") { }
        } message: {
            Text(viewModel.errorMessage ?? "알 수 없는 오류가 발생했습니다.")
        }
        .onChange(of: selectedPhotoItems) { _, newItems in
            // 전체 이미지 수 확인 (기존 이미지 + 새로 선택된 이미지)
            let totalCount = viewModel.existingImages.count + newItems.count
            
            if totalCount > 5 {
                // 5장 제한을 초과하면 가능한 수만큼만 선택
                let availableSlots = 5 - viewModel.existingImages.count
                if availableSlots > 0 {
                    selectedPhotoItems = Array(newItems.prefix(availableSlots))
                } else {
                    selectedPhotoItems = []
                }
                
                // 사용자에게 알림
                viewModel.errorMessage = "최대 5장까지만 선택할 수 있습니다."
                viewModel.showError = true
                return
            }
            
            Task {
                await convertPhotoItemsToImages(newItems)
            }
        }
        .onAppear {
            if let postToEdit = postToEdit {
                // 기존 게시글 데이터로 초기화
                viewModel.title = postToEdit.title
                viewModel.content = postToEdit.caption
                viewModel.selectedCategory = postToEdit.category
                selectedCategory = postToEdit.category
                viewModel.existingImages = postToEdit.imageUrls ?? []
            }
        }
    }
    
    // MARK: - 카테고리 선택 뷰
    private var categorySelectionView: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("카테고리")
                .font(.headline)
                .fontWeight(.bold)
                .foregroundColor(Constants.Colors.textColor)
            
            HStack(spacing: 12) {
                ForEach(["일반", "공지사항"], id: \.self) { category in
                    CategoryButton(
                        category: category,
                        isSelected: selectedCategory == category,
                        action: {
                            selectedCategory = category
                            viewModel.selectedCategory = category
                        }
                    )
                }
            }
            .padding(.bottom, -15)
        }
        .padding(.horizontal, 16)
        .padding(.top, 16)
    }
    
    // MARK: - 제목 입력 뷰
    private var titleInputView: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("제목")
                .font(.headline)
                .fontWeight(.bold)
                .foregroundColor(Constants.Colors.textColor)

            TextField("제목을 입력하세요", text: $viewModel.title)
                .padding(12)
                .background(Constants.Colors.backgroundColor)
                .cornerRadius(Constants.CornerRadius.block)
                .overlay(
                    RoundedRectangle(cornerRadius: Constants.CornerRadius.block)
                        .stroke(Constants.Colors.primaryColor, lineWidth: Constants.Sizes.borderLineWidth)
                )
                .font(.body)
                .foregroundColor(Constants.Colors.textColor)
        }
        .padding(.horizontal, 16)
        .padding(.top, 16)
    }
    
    // MARK: - 내용 입력 뷰
    private var contentInputView: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("내용")
                .font(.headline)
                .fontWeight(.bold)
                .foregroundColor(Constants.Colors.textColor)

            TextEditor(text: $viewModel.content)
                .frame(minHeight: 200)
                .padding(8)
                .background(Constants.Colors.backgroundColor)
                .cornerRadius(Constants.CornerRadius.block)
                .overlay(
                    RoundedRectangle(cornerRadius: Constants.CornerRadius.block)
                        .stroke(Constants.Colors.primaryColor, lineWidth: Constants.Sizes.borderLineWidth)
                )
                .font(.body)
                .foregroundColor(Constants.Colors.textColor)
        }
        .padding(.horizontal, 16)
    }
    
    // MARK: - 이미지 선택 뷰
    private var imageSelectionView: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("이미지 첨부")
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(Constants.Colors.textColor)
                
                if viewModel.isCompressing {
                    Spacer()
                    HStack(spacing: 4) {
                        ProgressView()
                            .scaleEffect(0.8)
                        Text("압축 중...")
                            .font(.caption)
                            .foregroundColor(Constants.Colors.lightGrayColor)
                    }
                }
            }
            
            // 압축 진행률 표시
            if viewModel.isCompressing {
                ProgressView(value: viewModel.compressionProgress)
                    .progressViewStyle(LinearProgressViewStyle())
                    .scaleEffect(y: 0.5)
            }
            
            if viewModel.selectedImages.isEmpty && viewModel.existingImages.isEmpty {
                PhotosPicker(selection: $selectedPhotoItems, maxSelectionCount: 5, matching: .images) {
                    Text("이미지 선택")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .contentShape(Rectangle())
                }
                .floatingCapsuleStyle()
                .disabled(viewModel.isCompressing || viewModel.isPosting)
            } else {
                ImageSelectionGridView(
                    selectedImages: $viewModel.selectedImages,
                    selectedPhotoItems: $selectedPhotoItems,
                    existingImages: $viewModel.existingImages,
                    isDisabled: viewModel.isCompressing || viewModel.isPosting
                )
            }
        }
        .padding(.horizontal, 16)
    }

    // MARK: - PhotosPickerItem을 UIImage로 변환
    private func convertPhotoItemsToImages(_ items: [PhotosPickerItem]) async {
        var images: [UIImage] = []
        
        for item in items {
            if let data = try? await item.loadTransferable(type: Data.self),
               let image = UIImage(data: data) {
                images.append(image)
            }
        }
        
        await MainActor.run {
            viewModel.addImages(images)
        }
    }
    
    // MARK: - 게시글 생성
    private func createPost() {
        Task {
            let result = await viewModel.createPost()

            await MainActor.run {
                switch result {
                case .success(let post):
                    onPostCreated(post)
                    dismiss()
                case .failure(let error):
                    // validationFailed는 이미 validateForm()에서 에러 메시지를 설정했으므로 덮어쓰지 않음
                    if case .validationFailed = error {
                        return
                    }
                    viewModel.showError(error.localizedDescription)
                }
            }
        }
    }
    
    private func updatePost() {
        guard let postToEdit = postToEdit else { return }

        Task {
            let result = await viewModel.updatePost(postToEdit: postToEdit)

            await MainActor.run {
                switch result {
                case .success(let post):
                    onPostCreated(post)
                    dismiss()
                case .failure(let error):
                    // validationFailed는 이미 validateForm()에서 에러 메시지를 설정했으므로 덮어쓰지 않음
                    if case .validationFailed = error {
                        return
                    }
                    viewModel.showError(error.localizedDescription)
                }
            }
        }
    }
}

// MARK: - 카테고리 버튼 컴포넌트
struct CategoryButton: View {
    let category: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: category == "공지사항" ? "megaphone" : "doc.text")
                    .font(.caption)
                Text(category)
                    .font(.caption)
                    .fontWeight(.medium)
            }
            .foregroundColor(Constants.Colors.textColor)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(
                isSelected ?
                (category == "공지사항" ? Constants.Colors.redColor : Constants.Colors.primaryColor) :
                Constants.Colors.lightGrayColor.opacity(0.1)
            )
            .cornerRadius(Constants.CornerRadius.longButton)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - 이미지 선택 그리드 뷰
struct ImageSelectionGridView: View {
    @Binding var selectedImages: [UIImage]
    @Binding var selectedPhotoItems: [PhotosPickerItem]
    @Binding var existingImages: [String]
    var isDisabled: Bool = false
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                // 기존 이미지들 표시
                ForEach(Array(existingImages.enumerated()), id: \.offset) { index, imageUrl in
                    ZStack(alignment: .topTrailing) {
                        KFImage(URL(string: imageUrl))
                            .placeholder {
                                Rectangle()
                                    .fill(Constants.Colors.lightGrayColor.opacity(0.3))
                                    .overlay(
                                        ProgressView()
                                            .progressViewStyle(CircularProgressViewStyle())
                                            .scaleEffect(0.7)
                                    )
                            }
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(width: 80, height: 80)
                            .clipped()
                            .cornerRadius(Constants.CornerRadius.smallButton)
                            .shadow(color: .black.opacity(0.2), radius: 4, x: 0, y: 2)
                        
                        Button(action: {
                            existingImages.remove(at: index)
                        }) {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(Constants.Colors.redColor)
                                .background(Constants.Colors.backgroundColor.clipShape(Circle()))
                                .font(.title3)
                        }
                        .disabled(isDisabled)
                        .offset(x: 8, y: -8)
                    }
                }
                
                // 새로 선택된 이미지들 표시
                ForEach(Array(selectedImages.enumerated()), id: \.offset) { index, image in
                    ZStack(alignment: .topTrailing) {
                        Image(uiImage: image)
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(width: 80, height: 80)
                            .clipped()
                            .cornerRadius(Constants.CornerRadius.smallButton)
                            .shadow(color: .black.opacity(0.2), radius: 4, x: 0, y: 2)
                        
                        Button(action: {
                            selectedImages.remove(at: index)
                            if index < selectedPhotoItems.count {
                                selectedPhotoItems.remove(at: index)
                            }
                        }) {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(Constants.Colors.redColor)
                                .background(Constants.Colors.backgroundColor.clipShape(Circle()))
                                .font(.title3)
                        }
                        .disabled(isDisabled)
                        .offset(x: 8, y: -8)
                    }
                }
                
                // 이미지 추가 버튼 (최대 개수 제한)
                if (existingImages.count + selectedImages.count) < 5 {
                    PhotosPicker(selection: $selectedPhotoItems, maxSelectionCount: max(1, 5 - existingImages.count - selectedImages.count), matching: .images) {
                        VStack(spacing: 4) {
                            Image(systemName: "plus")
                                .font(.title3)
                                .fontWeight(.semibold)
                            Text("추가")
                                .font(.caption)
                                .fontWeight(.medium)
                        }
                        .foregroundColor(Constants.Colors.primaryColor)
                        .frame(width: 80, height: 80)
                        .background(
                            RoundedRectangle(cornerRadius: Constants.CornerRadius.smallButton, style: .continuous)
                                .fill(Constants.Colors.tintColor)
                        )
                        .cornerRadius(Constants.CornerRadius.smallButton)
                        .shadow(color: .black.opacity(0.2), radius: 12, x: 0, y: 6)
                        .shadow(color: .black.opacity(0.08), radius: 2, x: 0, y: 1)
                        .contentShape(Rectangle())
                    }
                    .disabled(isDisabled)
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 16)  // X 버튼이 잘리지 않도록 상단 여백 추가
            .padding(.bottom, 40)  // 그림자가 잘리지 않도록 하단 여백 추가
        }
    }
}

#Preview("PostEditingView") {
    BoardEditingView { post in
    }
}
