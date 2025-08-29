//
//  PostEditingView.swift
//  Groobean
//
//  Created by 문주성 on 7/24/25.
//

import SwiftUI
import PhotosUI

struct BoardEditingView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = BoardEditingViewModel()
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
            ZStack {
                // 배경색
                Constants.Colors.backgroundColor
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        categorySelectionView
                        titleInputView
                        contentInputView
                        imageSelectionView
                        
                        Spacer(minLength: 100)
                    }
                }
            }
            .navigationTitle(postToEdit != nil ? "게시글 수정" : "새 게시글")
            .navigationBarTitleDisplayMode(.inline)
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
                    .disabled(!viewModel.canPost || viewModel.isPosting)
                }
            }
        }
        .alert("오류", isPresented: $viewModel.showError) {
            Button("확인") { }
        } message: {
            Text(viewModel.errorMessage ?? "알 수 없는 오류가 발생했습니다.")
        }
        .onChange(of: selectedPhotoItems) { _, newItems in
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
        VStack(alignment: .leading, spacing: 12) {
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
                
                Spacer()
            }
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
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .font(.body)
                .foregroundColor(Constants.Colors.textColor)
        }
        .padding(.horizontal, 16)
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
                .cornerRadius(8)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Constants.Colors.lightGrayColor.opacity(0.3), lineWidth: 1)
                )
                .font(.body)
                .foregroundColor(Constants.Colors.textColor)
        }
        .padding(.horizontal, 16)
    }
    
    // MARK: - 이미지 선택 뷰
    private var imageSelectionView: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("이미지 첨부")
                .font(.headline)
                .fontWeight(.bold)
                .foregroundColor(Constants.Colors.textColor)
            
            if viewModel.selectedImages.isEmpty && viewModel.existingImages.isEmpty {
                PhotosPicker(selection: $selectedPhotoItems, matching: .images) {
                    HStack {
                        Image(systemName: "photo")
                            .font(.title2)
                        Text("이미지 선택")
                            .font(.body)
                    }
                    .foregroundColor(Constants.Colors.textColor)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Constants.Colors.lightGrayColor.opacity(0.3))
                    .cornerRadius(8)
                }
            } else {
                ImageSelectionGridView(
                    selectedImages: $viewModel.selectedImages,
                    selectedPhotoItems: $selectedPhotoItems,
                    existingImages: $viewModel.existingImages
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
                Constants.Colors.lightGrayColor.opacity(0.3)
            )
            .cornerRadius(16)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - 이미지 선택 그리드 뷰
struct ImageSelectionGridView: View {
    @Binding var selectedImages: [UIImage]
    @Binding var selectedPhotoItems: [PhotosPickerItem]
    @Binding var existingImages: [String]
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                // 기존 이미지들 표시
                ForEach(Array(existingImages.enumerated()), id: \.offset) { index, imageUrl in
                    VStack {
                        AsyncImage(url: URL(string: imageUrl)) { image in
                            image
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                        } placeholder: {
                            Rectangle()
                                .fill(Constants.Colors.lightGrayColor.opacity(0.3))
                        }
                        .frame(width: 80, height: 80)
                        .clipped()
                        .cornerRadius(8)
                        
                        Button(action: {
                            existingImages.remove(at: index)
                        }) {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(.red)
                                .font(.title3)
                        }
                    }
                }
                
                // 새로 선택된 이미지들 표시
                ForEach(Array(selectedImages.enumerated()), id: \.offset) { index, image in
                    VStack {
                        Image(uiImage: image)
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(width: 80, height: 80)
                            .clipped()
                            .cornerRadius(8)
                        
                        Button(action: {
                            selectedImages.remove(at: index)
                            if index < selectedPhotoItems.count {
                                selectedPhotoItems.remove(at: index)
                            }
                        }) {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(.red)
                                .font(.title3)
                        }
                    }
                }
                
                // 이미지 추가 버튼 (최대 개수 제한)
                if (existingImages.count + selectedImages.count) < 5 {
                    PhotosPicker(selection: $selectedPhotoItems, matching: .images) {
                        VStack {
                            Image(systemName: "plus")
                                .font(.title2)
                            Text("추가")
                                .font(.caption)
                        }
                        .foregroundColor(Constants.Colors.primaryColor)
                        .frame(width: 80, height: 80)
                        .background(Constants.Colors.lightGrayColor.opacity(0.3))
                        .cornerRadius(8)
                    }
                }
            }
            .padding(.horizontal, 16)
        }
    }
}

#Preview("PostEditingView") {
    BoardEditingView { post in
        print("게시글 생성됨: \(post.title)")
    }
}
