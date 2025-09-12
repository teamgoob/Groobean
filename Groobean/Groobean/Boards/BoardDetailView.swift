//
//  PostDetailView.swift
//  Groobean
//
//  Created by 문주성 on 7/24/25.
//

import SwiftUI
import Kingfisher

struct BoardDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var viewModel: BoardListViewModel
    @State private var post: PostModel
    @State private var commentCount: Int = 0
    @State private var isLoading = false
    @State private var showingActionSheet = false
    @State private var showingEditView = false
    @State private var selectedImageUrl: String?
    @State private var showingFullScreenImage = false
    
    private let groupId: String = "TeamGroobean"
    
    init(post: PostModel, viewModel: BoardListViewModel) {
        self._post = State(initialValue: post)
        self.viewModel = viewModel
        self._commentCount = State(initialValue: post.commentCount)
    }
    
    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {

                // 더보기 버튼 (게시글 작성자만 표시)
                if let currentUser = AuthManager.shared.currentUser,
                   currentUser.uid == post.ownerUid {
                    HStack {
                        Spacer()
                        
                        Button(action: {
                            showingActionSheet = true
                        }) {
                            Image(systemName: "ellipsis")
                                .font(.title2)
                                .foregroundColor(Constants.Colors.tintColor)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                }
                
                // 프로필 헤더
                HStack(alignment: .top, spacing: 12) {
                    CircularProfileImageView(profileImageUrl: post.user?.profileImageUrl, size: .medium)
                    
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text(post.user?.username ?? "Unknown User")
                                .font(.headline)
                                .fontWeight(.bold)
                                .foregroundColor(Constants.Colors.textColor)
                        }
                        
                        HStack {
                            Text(post.timestamp.timeAgoDisplay())
                                .font(.caption)
                                .foregroundColor(Constants.Colors.lightGrayColor)
                            
                            Text("조회 \(max(0, post.viewCount))")
                                .font(.caption)
                                .foregroundColor(Constants.Colors.lightGrayColor)
                        }
                    }
                    
                    Spacer()
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 16)
                
                // 본문 내용
                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 8) {
                        // 제목
                        HStack(alignment: .top, spacing: 8) {
                            // 공지사항일 때만 아이콘 표시
                            if post.category == "공지사항" {
                                Image(systemName: "megaphone")
                                    .font(.caption)
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 4)
                                    .background(Constants.Colors.redColor)
                                    .cornerRadius(6)
                            }
                            
                            Text(post.title)
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(Constants.Colors.textColor)
                                .lineLimit(2)
                        }
                    }
                    .padding(.horizontal, 16)
                    
                    // 이미지 갤러리
                    if let imageUrls = post.imageUrls, !imageUrls.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                ForEach(imageUrls, id: \.self) { imageUrl in
                                    KFImage(URL(string: imageUrl))
                                        .placeholder {
                                            Rectangle()
                                                .fill(Constants.Colors.lightGrayColor.opacity(0.3))
                                                .frame(width: 200, height: 200)
                                                .cornerRadius(12)
                                                .overlay(
                                                    ProgressView()
                                                        .progressViewStyle(CircularProgressViewStyle())
                                                        .scaleEffect(0.8)
                                                )
                                        }
                                        .resizable()
                                        .aspectRatio(contentMode: .fill)
                                        .frame(width: 200, height: 200)
                                        .clipped()
                                        .cornerRadius(12)
                                        .onTapGesture {
                                            selectedImageUrl = imageUrl
                                            showingFullScreenImage = true
                                        }
                                }
                            }
                            .padding(.horizontal, 16)
                        }
                        .padding(.vertical, 12)
                    }
                    
                    // 본문 내용
                    VStack(alignment: .leading, spacing: 8) {
                        Text(post.caption)
                            .font(.body)
                            .foregroundColor(Constants.Colors.textColor)
                            .lineSpacing(4)
                    }
                    .padding(.horizontal, 16)
                    
                    // 좋아요 버튼
                    HStack {
                        Button(action: {
                            viewModel.toggleLike(for: post.postID)
                        }) {
                            HStack(spacing: 8) {
                                Image(systemName: post.isLikedByAuthUser ? "heart.fill" : "heart")
                                    .foregroundColor(post.isLikedByAuthUser ? Constants.Colors.redColor : Constants.Colors.tintColor)
                                    .font(.title3)
                                
                                Text("\(post.likes)")
                                    .font(.body)
                                    .foregroundColor(Constants.Colors.textColor)
                            }
                        }
                        .disabled(isLoading)
                        
                        Spacer()
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                }
                
                // 구분선
                Divider()
                    .padding(.horizontal, 16)
                    .padding(.vertical, 16)
                
                // 댓글 헤더
                HStack {
                    Text("댓글 \(commentCount)")
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundColor(Constants.Colors.textColor)
                    Spacer()
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 8)
                    
                // 댓글 리스트
                BoardCommentListView(
                    postId: post.postID, 
                    postOwnerUid: post.ownerUid, 
                    groupId: groupId,
                    onCommentCountChanged: { count in
                        commentCount = count
                    },
                    scrollToBottom: {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            proxy.scrollTo("bottom", anchor: .bottom)
                        }
                    }
                )
                .padding(.horizontal, 16)
                
                // 맨 아래 스크롤용 보이지 않는 뷰
                Color.clear
                    .frame(height: 1)
                    .id("bottom")
            }
        }
        }
        .background(Constants.Colors.backgroundColor)
        .navigationBarTitleDisplayMode(.inline)
        .customBackButton()
        .onTapGesture {
            UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        }
        .actionSheet(isPresented: $showingActionSheet) {
            ActionSheet(
                title: Text("게시글 관리"),
                buttons: [
                    .default(Text("수정하기")) {
                        showingEditView = true
                    },
                    .destructive(Text("삭제하기")) {
                        deletePost()
                    },
                    .cancel()
                ]
            )
        }
        .sheet(isPresented: $showingEditView) {
            BoardEditingView(
                postToEdit: post,
                onPostCreated: { updatedPost in
                    // 게시글이 수정되면 현재 게시글 업데이트
                    post = updatedPost
                    // ViewModel의 posts도 업데이트
                    viewModel.updatePost(updatedPost)
                }
            )
        }
        .fullScreenCover(isPresented: $showingFullScreenImage) {
            FullScreenImageView(
                imageUrls: post.imageUrls ?? [],
                selectedImageUrl: selectedImageUrl ?? ""
            )
        }
        .onAppear {
            incrementViewCount()
            loadCommentCount()
        }
        .onChange(of: viewModel.posts) { _, posts in
            // ViewModel의 posts가 업데이트되면 현재 게시글도 업데이트
            if let updatedPost = posts.first(where: { $0.postID == post.postID }) {
                post = updatedPost
            }
        }
    }
    
    // MARK: - 헬퍼 메서드들
    private func incrementViewCount() {
        Task {
            // 조회수 증가는 실패해도 상세 페이지 표시에는 영향을 주지 않도록 함
            let result = await BoardManager.shared.incrementViewCount(groupId: groupId, postId: post.postID)
            if case .failure(let error) = result {
                print("조회수 증가 실패 (무시됨): \(error.localizedDescription)")
            }
        }
    }
    
    private func loadCommentCount() {
        Task {
            let result = await BoardManager.shared.fetchComments(groupId: groupId, postId: post.postID)
            
            await MainActor.run {
                switch result {
                case .success(let comments):
                    commentCount = comments.count
                case .failure(let error):
                    print("❌ 댓글 수 로드 실패: \(error.localizedDescription)")
                    commentCount = 0
                }
            }
        }
    }
    
    private func deletePost() {
        Task {
            isLoading = true
            
            let result = await BoardManager.shared.deletePost(groupId: groupId, postId: post.postID)
            
            await MainActor.run {
                isLoading = false
                
                switch result {
                case .success:
                    // ViewModel에서 게시글 제거
                    viewModel.removePost(postID: post.postID)
                    // 상세 페이지 닫기
                    dismiss()
                case .failure(let error):
                    print("❌ 게시글 삭제 실패: \(error.localizedDescription)")
                    // TODO: 사용자에게 에러 메시지 표시
                }
            }
        }
    }
}

#Preview {
    BoardDetailView(
        post: PostModel(
            postID: "preview",
            ownerUid: "user1",
            title: "미리보기 게시글",
            caption: "이것은 미리보기용 게시글입니다.",
            timestamp: Date(),
            likes: 5,
            user: UserModel(
                id: "user1",
                email: "test@example.com",
                username: "테스트 사용자",
                profileImageUrl: nil,
                bio: nil,
                link: nil,
                isPrivateProfile: false,
                isFollowedByAuthUser: false
            ),
            category: "일반",
            groupId: "TeamGroobean"
        ),
        viewModel: BoardListViewModel(groupId: "TeamGroobean")
    )
}

// MARK: - 전체화면 이미지 뷰
struct FullScreenImageView: View {
    @Environment(\.dismiss) private var dismiss
    let imageUrls: [String]
    let selectedImageUrl: String
    
    @State private var currentImageIndex: Int = 0
    @State private var scale: CGFloat = 1.0
    @State private var offset: CGSize = .zero
    
    var body: some View {
        ZStack {
            Color.black
                .ignoresSafeArea()
            
            // 이미지 페이저
            if imageUrls.count > 1 {
                TabView(selection: $currentImageIndex) {
                    ForEach(Array(imageUrls.enumerated()), id: \.offset) { index, imageUrl in
                        ZoomableImageView(imageUrl: imageUrl, 
                                        scale: $scale, 
                                        offset: $offset)
                        .tag(index)
                    }
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                .onChange(of: currentImageIndex) { _, _ in
                    resetZoom()
                }
            } else {
                // 단일 이미지
                ZoomableImageView(imageUrl: imageUrls.first ?? selectedImageUrl, 
                                scale: $scale, 
                                offset: $offset)
            }
            
            // 상단 컨트롤 바
            VStack {
                HStack {
                    // X 닫기 버튼
                    Button(action: {
                        dismiss()
                    }) {
                        Image(systemName: "xmark")
                            .font(.title2)
                            .fontWeight(.medium)
                            .foregroundColor(.white)
                            .frame(width: 44, height: 44)
                    }
                    
                    Spacer()
                    
                    // 이미지 인덱스 표시 (여러 이미지인 경우)
                    if imageUrls.count > 1 {
                        Text("\(currentImageIndex + 1) / \(imageUrls.count)")
                            .font(.body)
                            .fontWeight(.medium)
                            .foregroundColor(.white)
                    }
                    
                    Spacer()
                    
                    // 더보기 버튼
                    Button(action: {
                        // TODO: 더보기 기능 구현
                    }) {
                        Image(systemName: "ellipsis")
                            .font(.title2)
                            .fontWeight(.medium)
                            .foregroundColor(.white)
                            .frame(width: 44, height: 44)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                
                Spacer()
            }
        }
        .statusBarHidden(false)
        .onAppear {
            // 초기 선택된 이미지 인덱스 설정
            if let index = imageUrls.firstIndex(of: selectedImageUrl) {
                currentImageIndex = index
            }
        }
    }
    
    private func resetZoom() {
        scale = 1.0
        offset = .zero
    }
}

// MARK: - UIKit 기반 줌 가능한 이미지 뷰
struct ZoomableImageView: UIViewRepresentable {
    let imageUrl: String
    @Binding var scale: CGFloat
    @Binding var offset: CGSize
    
    func makeUIView(context: Context) -> UIScrollView {
        let scrollView = UIScrollView()
        scrollView.delegate = context.coordinator
        scrollView.minimumZoomScale = 1.0
        scrollView.maximumZoomScale = 5.0
        scrollView.bouncesZoom = true
        scrollView.showsVerticalScrollIndicator = false
        scrollView.showsHorizontalScrollIndicator = false
        scrollView.backgroundColor = UIColor.black
        
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.tag = 100
        scrollView.addSubview(imageView)
        
        // Kingfisher로 이미지 로드
        if let url = URL(string: imageUrl) {
            imageView.kf.setImage(with: url) { result in
                switch result {
                case .success(let value):
                    DispatchQueue.main.async {
                        context.coordinator.setupImageView(scrollView: scrollView, imageView: imageView, image: value.image)
                    }
                case .failure(_):
                    break
                }
            }
        }
        
        // 더블탭 제스처 추가
        let doubleTap = UITapGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handleDoubleTap(_:)))
        doubleTap.numberOfTapsRequired = 2
        scrollView.addGestureRecognizer(doubleTap)
        
        return scrollView
    }
    
    func updateUIView(_ uiView: UIScrollView, context: Context) {
        // 필요시 업데이트 로직
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, UIScrollViewDelegate {
        let parent: ZoomableImageView
        
        init(_ parent: ZoomableImageView) {
            self.parent = parent
        }
        
        func viewForZooming(in scrollView: UIScrollView) -> UIView? {
            return scrollView.viewWithTag(100)
        }
        
        func scrollViewDidZoom(_ scrollView: UIScrollView) {
            centerImage(in: scrollView)
            parent.scale = scrollView.zoomScale
        }
        
        func setupImageView(scrollView: UIScrollView, imageView: UIImageView, image: UIImage) {
            let scrollViewSize = scrollView.bounds.size
            let imageSize = image.size
            
            // 스크롤뷰 크기가 유효하지 않으면 나중에 다시 설정
            guard scrollViewSize.width > 0 && scrollViewSize.height > 0 else {
                // 레이아웃이 완료된 후 다시 시도
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    self.setupImageView(scrollView: scrollView, imageView: imageView, image: image)
                }
                return
            }
            
            // AspectFit으로 화면에 맞는 크기 계산
            let widthRatio = scrollViewSize.width / imageSize.width
            let heightRatio = scrollViewSize.height / imageSize.height
            let minRatio = min(widthRatio, heightRatio)
            
            // 이미지 크기 설정
            let displaySize = CGSize(
                width: imageSize.width * minRatio,
                height: imageSize.height * minRatio
            )
            
            // 이미지뷰 프레임 설정
            imageView.frame = CGRect(origin: .zero, size: displaySize)
            
            // 스크롤뷰 설정
            scrollView.contentSize = displaySize
            scrollView.minimumZoomScale = 1.0
            scrollView.maximumZoomScale = 5.0
            scrollView.zoomScale = 1.0
            
            // 이미지를 중앙에 배치
            centerImage(in: scrollView)
        }
        
        func centerImage(in scrollView: UIScrollView) {
            guard let imageView = scrollView.viewWithTag(100) else { return }
            
            let boundsSize = scrollView.bounds.size
            var frameToCenter = imageView.frame
            
            if frameToCenter.size.width < boundsSize.width {
                frameToCenter.origin.x = (boundsSize.width - frameToCenter.size.width) / 2
            } else {
                frameToCenter.origin.x = 0
            }
            
            if frameToCenter.size.height < boundsSize.height {
                frameToCenter.origin.y = (boundsSize.height - frameToCenter.size.height) / 2
            } else {
                frameToCenter.origin.y = 0
            }
            
            imageView.frame = frameToCenter
        }
        
        @objc func handleDoubleTap(_ gesture: UITapGestureRecognizer) {
            guard let scrollView = gesture.view as? UIScrollView else { return }
            
            if scrollView.zoomScale > scrollView.minimumZoomScale {
                scrollView.setZoomScale(scrollView.minimumZoomScale, animated: true)
            } else {
                let location = gesture.location(in: scrollView)
                let zoomRect = zoomRect(for: scrollView.maximumZoomScale / 2, withCenter: location, in: scrollView)
                scrollView.zoom(to: zoomRect, animated: true)
            }
        }
        
        func zoomRect(for scale: CGFloat, withCenter center: CGPoint, in scrollView: UIScrollView) -> CGRect {
            let size = CGSize(
                width: scrollView.bounds.size.width / scale,
                height: scrollView.bounds.size.height / scale
            )
            let origin = CGPoint(
                x: center.x - size.width / 2,
                y: center.y - size.height / 2
            )
            return CGRect(origin: origin, size: size)
        }
    }
}
