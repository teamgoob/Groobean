//
//  PostEditingView.swift
//  Groobean
//
//  Created by 문주성 on 7/24/25.
//

import SwiftUI
import PhotosUI

struct PostEditingView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = PostEditingViewModel()
    @State private var selectedPhotos: [PhotosPickerItem] = []
    var onPostCreated: ((PostModel) -> Void)?
    private let headerHeight: CGFloat = 130
    
    var body: some View {
        NavigationStack {
            ZStack {
                // 배경색
                Constants.Colors.backgroundColor
                    .ignoresSafeArea()
                
                ZStack(alignment: .top) {
                    // 메인 콘텐츠 (헤더 높이만큼 상단 패딩을 줘 초기 위치 확보)
                    ScrollView {
                        VStack(spacing: 20) {
                            // 제목 입력
                            titleInputSection
                            
                            // 내용 입력
                            contentInputSection
                            
                            // 이미지 첨부
                            imageAttachmentSection
                            
                            Spacer(minLength: 100)
                        }
                        .padding(.horizontal, 16)
                        .padding(.top, 100)
                    }
                }
                .overlay(alignment: .top) {
                    // 상단 초록색 헤더 영역 (PostListView 스타일) - 전체 너비/안전영역 덮기
                    ZStack {
                        Constants.Colors.primaryColor
                        headerView
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: headerHeight)
                    .clipShape(Constants.RoundedCornerShape(radius: Constants.CornerRadius.block, corners: [.bottomLeft, .bottomRight]))
                    .ignoresSafeArea(edges: .top)
                }
            }
        }
        .navigationBarHidden(true)
        .customBackButton()
        .alert("오류", isPresented: $viewModel.showError) {
            Button("확인") { }
        } message: {
            Text(viewModel.errorMessage ?? "알 수 없는 오류가 발생했습니다.")
        }
    }
    
    // MARK: - 헤더 뷰
    private var headerView: some View {
        VStack {
            Spacer().frame(height: 45)
            
            HStack {
                Button(action: {
                    dismiss()
                }) {
                    Image(systemName: "xmark")
                        .font(.title3)
                        .fontWeight(.semibold)
                        .foregroundColor(Constants.Colors.textColor)
                }
                
                Spacer()
                
                Text("새 글 작성")
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(Constants.Colors.textColor)
                
                Spacer()
                
                Button(action: {
                    Task {
                        await postArticle()
                    }
                }) {
                    HStack(spacing: 8) {
                        if viewModel.isPosting {
                            ProgressView()
                                .scaleEffect(0.8)
                                .progressViewStyle(CircularProgressViewStyle(tint: Constants.Colors.textColor))
                        }
                        Text(viewModel.isPosting ? "게시 중..." : "게시")
                            .font(.headline)
                            .fontWeight(.semibold)
                    }
                    .foregroundColor(viewModel.canPost ? Constants.Colors.textColor : Constants.Colors.lightGrayColor)
                }
                .disabled(!viewModel.canPost || viewModel.isPosting)
            }
            .padding(.horizontal, 20)
        }
    }
    
    // MARK: - 제목 입력 섹션
    private var titleInputSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("제목")
                .font(.headline)
                .fontWeight(.semibold)
                .foregroundColor(Constants.Colors.textColor)
            
            TextField("제목을 입력하세요", text: $viewModel.title)
                .font(.body)
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(Constants.CornerRadius.textField)
                .overlay(
                    RoundedRectangle(cornerRadius: Constants.CornerRadius.textField)
                        .stroke(Constants.Colors.lightGrayColor, lineWidth: 1)
                )
            
            HStack {
                Spacer()
                Text("\(viewModel.titleCharacterCount)/100")
                    .font(.caption)
                    .foregroundColor(Constants.Colors.lightGrayColor)
            }
        }
    }
    
    // MARK: - 내용 입력 섹션
    private var contentInputSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("내용")
                .font(.headline)
                .fontWeight(.semibold)
                .foregroundColor(Constants.Colors.textColor)
            
            TextEditor(text: $viewModel.content)
                .font(.body)
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(Constants.CornerRadius.textField)
                .overlay(
                    RoundedRectangle(cornerRadius: Constants.CornerRadius.textField)
                        .stroke(Constants.Colors.lightGrayColor, lineWidth: 1)
                )
                .frame(minHeight: 200)
            
            HStack {
                Spacer()
                Text("\(viewModel.contentCharacterCount)/2000")
                    .font(.caption)
                    .foregroundColor(Constants.Colors.lightGrayColor)
            }
        }
    }
    
    // MARK: - 이미지 첨부 섹션
    private var imageAttachmentSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("이미지 첨부")
                .font(.headline)
                .fontWeight(.semibold)
                .foregroundColor(Constants.Colors.textColor)
            
            // 선택된 이미지들 표시
            if !viewModel.selectedImages.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(Array(viewModel.selectedImages.enumerated()), id: \.offset) { index, image in
                            ZStack(alignment: .topTrailing) {
                                Image(uiImage: image)
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                                    .frame(width: 80, height: 80)
                                    .clipped()
                                    .cornerRadius(8)
                                
                                Button(action: {
                                    viewModel.removeImage(at: index)
                                    selectedPhotos.remove(at: index)
                                }) {
                                    Image(systemName: "xmark.circle.fill")
                                        .foregroundColor(.white)
                                        .background(Color.black.opacity(0.6))
                                        .clipShape(Circle())
                                }
                                .offset(x: 5, y: -5)
                            }
                        }
                    }
                    .padding(.horizontal, 4)
                }
            }
            
            // 이미지 첨부 버튼
            if viewModel.canAddMoreImages {
                PhotosPicker(selection: $selectedPhotos, maxSelectionCount: 5 - viewModel.selectedImages.count, matching: .images) {
                    HStack {
                        Image(systemName: "photo")
                            .font(.title2)
                        Text("이미지 추가")
                            .font(.body)
                    }
                    .foregroundColor(Constants.Colors.textColor)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color(.systemGray6))
                    .cornerRadius(Constants.CornerRadius.textField)
                    .overlay(
                        RoundedRectangle(cornerRadius: Constants.CornerRadius.textField)
                            .stroke(Constants.Colors.lightGrayColor, lineWidth: 1)
                    )
                }
                .onChange(of: selectedPhotos) { newItems in
                    Task {
                        var newImages: [UIImage] = []
                        
                        for item in newItems {
                            if let data = try? await item.loadTransferable(type: Data.self),
                               let image = UIImage(data: data) {
                                newImages.append(image)
                            }
                        }
                        
                        viewModel.addImages(newImages)
                    }
                }
            }
            
            if !viewModel.canAddMoreImages {
                Text("최대 5개까지 이미지를 첨부할 수 있습니다.")
                    .font(.caption)
                    .foregroundColor(Constants.Colors.lightGrayColor)
            }
        }
    }
    
    // MARK: - 게시 기능
    private func postArticle() async {
        let result = await viewModel.createPost()
        
        switch result {
        case .success(let post):
            // 성공적으로 게시됨
            viewModel.resetForm()
            onPostCreated?(post)
            dismiss()
        case .failure(let error):
            // 오류 발생
            viewModel.showError(error.localizedDescription)
        }
    }
}

#Preview {
    PostEditingView(onPostCreated: { _ in })
}
