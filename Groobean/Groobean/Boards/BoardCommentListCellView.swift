//
//  BoardListCellView.swift
//  Groobean
//
//  Created by 문주성 on 7/24/25.
//

import SwiftUI
import Kingfisher

struct BoardCommentListCellView: View {
    let thread: CommentModel
    let isAuthor: Bool
    let isPostAuthor: Bool
    
    var onLikeTapped: (() -> Void)?
    var onReplyTapped: ((CommentModel) -> Void)? // 전체 댓글 객체 전달
    var onDeleteTapped: (() -> Void)?
    var onProfileImageTapped: (() -> AnyView)?
    
    @State private var selectedImageUrl: String?
    @State private var showingFullScreenImage = false
    
    var body: some View {
        
        VStack(spacing: 12) {
            HStack(alignment: .top, spacing: 12) {
                // 답글인 경우 들여쓰기용 공간
                if thread.replyToUsername != nil {
                    Rectangle()
                        .fill(Color.clear)
                        .frame(width: 20)
                }
                
                if let destination = onProfileImageTapped {
                    NavigationLink(destination: destination()) {
                        CircularProfileImageView(profileImageUrl: thread.user?.profileImageUrl, size: .small)
                            .shadow(radius: 1)
                    }
                } else {
                    CircularProfileImageView(profileImageUrl: thread.user?.profileImageUrl, size: .small)
                        .shadow(radius: 1)
                }
                
                
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        // Username and author badge
                        HStack(spacing: 6) {
                            Text(thread.user?.username ?? "Unknown User")
                                .font(.subheadline)
                                .fontWeight(.semibold)
                                .foregroundColor(Constants.Colors.textColor)
                            
                            // 게시글 작성자 배지
                            if isPostAuthor {
                                Text("작성자")
                                    .font(.caption2)
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 2)
                                    .background(Constants.Colors.redColor)
                                    .cornerRadius(Constants.CornerRadius.smallButton)
                            }
                        }
                        
                        Spacer()
                        
                        // 삭제 버튼 (댓글 작성자만 표시)
                        if isAuthor {
                            Button(action: {
                                onDeleteTapped?()
                            }) {
                                Image(systemName: "trash")
                                    .font(.caption)
                                    .foregroundColor(Constants.Colors.redColor)
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                    
                    // 댓글 이미지 (작성자 정보와 텍스트 사이에 위치)
                    if let imageUrls = thread.imageUrls, !imageUrls.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(imageUrls, id: \.self) { imageUrl in
                                    KFImage(URL(string: imageUrl))
                                        .placeholder {
                                            Rectangle()
                                                .fill(Constants.Colors.lightGrayColor.opacity(0.3))
                                                .frame(width: 120, height: 120)
                                                .cornerRadius(8)
                                                .overlay(
                                                    ProgressView()
                                                        .progressViewStyle(CircularProgressViewStyle())
                                                        .scaleEffect(0.7)
                                                )
                                        }
                                        .resizable()
                                        .aspectRatio(contentMode: .fill)
                                        .frame(width: 120, height: 120)
                                        .clipped()
                                        .cornerRadius(8)
                                        .onTapGesture {
                                            selectedImageUrl = imageUrl
                                            showingFullScreenImage = true
                                        }
                                }
                            }
                        }
                        .padding(.bottom, 8)
                    }
                    
                    // Thread content (답글인 경우 @username 포함)
                    HStack(alignment: .top, spacing: 0) {
                        if let replyToUsername = thread.replyToUsername {
                            Text("@\(replyToUsername) ")
                                .font(.subheadline)
                                .bold()
                                .foregroundColor(.blue)
                        }
                        
                        Text(thread.content)
                            .font(.subheadline)
                            .foregroundColor(Constants.Colors.textColor)
                            .multilineTextAlignment(.leading)
                        
                        Spacer()
                    }
                    .padding(.bottom, 2)
                    
                    // Actions (like, comment, repost, share)
                    HStack(spacing: 10) {
                        Text(thread.timestamp.timeAgoDisplay())
                            .font(.caption)
                            .foregroundColor(Constants.Colors.lightGrayColor)
                        
                        Button(action: {
                            onLikeTapped?()
                        }) {
                            HStack(spacing: 2) {
                                Image(systemName: thread.isLikedByAuthUser ? "heart.fill" : "heart")
                                    .foregroundColor(Constants.Colors.redColor)
                                    .font(.body)
                                
                                // Display number of likes
                                if thread.likes > 0 {
                                    Text("\(thread.likes)")
                                        .font(.caption)
                                        .foregroundColor(Constants.Colors.lightGrayColor)
                                }
                            }
                        }
                        
                        // Reply button
                        Button(action: {
                            onReplyTapped?(thread)
                        }) {
                            HStack(spacing: 4) {
                                Image(systemName: "bubble.right")
                                    .foregroundColor(Constants.Colors.tintColor)
                                    .font(.body)
                                
                                Text("답글쓰기")
                                    .font(.caption)
                                    .foregroundColor(Constants.Colors.tintColor)
                            }
                        }
                        
                    }
                    .foregroundColor(Constants.Colors.tintColor)
                    .font(.system(size: 20))
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 8)
            .background(Constants.Colors.backgroundColor)
        }
        .padding(.vertical, 8)
        .fullScreenCover(isPresented: $showingFullScreenImage) {
            CommentFullScreenImageView(
                imageUrls: thread.imageUrls ?? [],
                selectedImageUrl: selectedImageUrl ?? ""
            )
        }
    }
    
}



struct BoardListCellView_Previews: PreviewProvider {
    static var previews: some View {
        BoardCommentListCellView(
            thread: CommentModel(
                commentID: "preview",
                postID: "preview_post",
                ownerUid: "user1",
                content: "미리보기 댓글입니다.",
                timestamp: Date(),
                likes: 0,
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
                groupId: "TeamGroobean"
            ),
            isAuthor: false,
            isPostAuthor: false
        )
        .previewLayout(.sizeThatFits)
        .padding()
    }
}

// MARK: - 댓글 전체화면 이미지 뷰
struct CommentFullScreenImageView: View {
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
                        CommentZoomableImageView(imageUrl: imageUrl, 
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
                CommentZoomableImageView(imageUrl: imageUrls.first ?? selectedImageUrl, 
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

// MARK: - 댓글용 UIKit 기반 줌 가능한 이미지 뷰
struct CommentZoomableImageView: UIViewRepresentable {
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
        let parent: CommentZoomableImageView
        
        init(_ parent: CommentZoomableImageView) {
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
