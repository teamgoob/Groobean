//
//  FullScreenImageViewer.swift
//  Groobean
//
//  Created by Claude on 12/9/25.
//

import SwiftUI
import Kingfisher
import Photos

// MARK: - 이미지 뷰어 설정 구조체
/**
 * 전체화면 이미지 뷰어의 커스터마이징을 위한 설정 구조체
 * 
 * 주요 설정:
 * - showImageCounter: 이미지 카운터 표시 여부 (기본값: true)
 * - showMoreButton: 더보기 버튼 표시 여부 (기본값: true)
 * - backgroundColor: 배경색 (기본값: 검은색)
 */
struct ImageViewerConfiguration {
    let showImageCounter: Bool
    let showMoreButton: Bool
    let backgroundColor: Color
    let onMoreButtonTapped: (() -> Void)?
    
    init(
        showImageCounter: Bool = true,
        showMoreButton: Bool = true,
        backgroundColor: Color = .black,
        onMoreButtonTapped: (() -> Void)? = nil
    ) {
        self.showImageCounter = showImageCounter
        self.showMoreButton = showMoreButton
        self.backgroundColor = backgroundColor
        self.onMoreButtonTapped = onMoreButtonTapped
    }
    
    static let `default` = ImageViewerConfiguration()
}

// MARK: - 전체화면 이미지 뷰어
/**
 * 게시글과 댓글의 첨부 이미지를 전체화면으로 표시하는 통합 컴포넌트
 * 
 * 주요 기능:
 * - 다중 이미지 지원 (TabView 기반 페이징)
 * - 줌인/줌아웃 (1.0x ~ 5.0x)
 * - 더블탭으로 줌 토글
 * - 이미지 인덱스 표시
 * - 비동기 이미지 로딩 (Kingfisher)
 * - 커스터마이징 가능한 UI 구성
 * 
 * 사용 방법:
 * ```swift
 * .fullScreenCover(isPresented: $showingFullScreenImage) {
 *     FullScreenImageViewer(
 *         imageUrls: imageUrls,
 *         selectedImageUrl: selectedImageUrl,
 *         configuration: .default
 *     )
 * }
 * ```
 */
struct FullScreenImageViewer: View, Identifiable {
    let id = UUID()
    @Environment(\.dismiss) private var dismiss
    
    /// 표시할 이미지 URL 배열
    let imageUrls: [String]
    /// 초기 선택된 이미지 URL
    let selectedImageUrl: String
    /// 뷰어 설정
    let configuration: ImageViewerConfiguration

    /// 현재 표시 중인 이미지 인덱스
    @State private var currentImageIndex: Int
    /// 이미지 확대/축소 배율
    @State private var scale: CGFloat = 1.0
    /// 이미지 오프셋
    @State private var offset: CGSize = .zero
    /// 공유 시트 표시 상태
    @State private var showingShareSheet = false
    /// 공유할 이미지
    @State private var imageToShare: UIImage?
    /// 이미지 다운로드 중 상태 (공유용)
    @State private var isDownloadingImage = false
    /// 이미지 다운로드 중 상태 (저장용)
    @State private var isDownloadingForSave = false
    /// 저장 완료 메시지 표시 상태
    @State private var showingSaveMessage = false
    
    init(
        imageUrls: [String], 
        selectedImageUrl: String, 
        configuration: ImageViewerConfiguration = .default
    ) {
        self.imageUrls = imageUrls
        self.selectedImageUrl = selectedImageUrl
        self.configuration = configuration
        
        // 클릭한 이미지의 인덱스를 찾아서 초기값으로 설정
        // 이렇게 하면 TabView가 올바른 이미지부터 시작됨
        let initialIndex = imageUrls.firstIndex(of: selectedImageUrl) ?? 0
        self._currentImageIndex = State(initialValue: initialIndex)
    }
    
    var body: some View {
        ZStack {
            // 배경색
            configuration.backgroundColor
                .ignoresSafeArea()
            
            // 이미지 콘텐츠
            imageContentView
            
            // 상단 컨트롤 바
            topControlBarView
            
            // 저장 완료 메시지
            if showingSaveMessage {
                VStack {
                    Spacer()
                    Text("저장했습니다.")
                        .font(.body)
                        .fontWeight(.medium)
                        .foregroundColor(Constants.Colors.backgroundColor)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 12)
                        .background(Constants.Colors.textColor.opacity(0.8))
                        .cornerRadius(Constants.CornerRadius.smallButton)
                        .transition(.opacity)
                    Spacer()
                        .frame(height: 150)
                }
            }
        }
        .statusBarHidden(false)
        .sheet(isPresented: $showingShareSheet) {
            if let imageToShare = imageToShare {
                ActivityViewController(activityItems: [imageToShare])
            }
        }
    }
    
    // MARK: - 이미지 콘텐츠 뷰
    @ViewBuilder
    private var imageContentView: some View {
        if imageUrls.count > 1 {
            // 다중 이미지 - TabView 페이징
            TabView(selection: $currentImageIndex) {
                ForEach(Array(imageUrls.enumerated()), id: \.offset) { index, imageUrl in
                    ZoomableImageView(
                        imageUrl: imageUrl, 
                        scale: $scale, 
                        offset: $offset,
                        backgroundColor: configuration.backgroundColor
                    )
                    .tag(index)
                }
            }
            .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
            .onChange(of: currentImageIndex) { _, _ in
                resetZoom()
            }
        } else {
            // 단일 이미지
            ZoomableImageView(
                imageUrl: imageUrls.first ?? selectedImageUrl, 
                scale: $scale, 
                offset: $offset,
                backgroundColor: configuration.backgroundColor
            )
        }
    }
    
    // MARK: - 상단 컨트롤 바
    private var topControlBarView: some View {
        VStack {
            HStack {
                Spacer()
                
                // X 닫기 버튼 (우측)
                Button(action: {
                    dismiss()
                }) {
                    Image(systemName: "xmark")
                        .font(.title2)
                        .fontWeight(.medium)
                        .foregroundColor(Constants.Colors.backgroundColor)
                        .frame(width: 44, height: 44)
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
            
            // 이미지 인덱스 표시 (위쪽 중앙, 다중 이미지이고 설정이 활성화된 경우)
            if configuration.showImageCounter && imageUrls.count > 1 {
                Text("\(currentImageIndex + 1) / \(imageUrls.count)")
                    .font(.body)
                    .fontWeight(.medium)
                    .foregroundColor(Constants.Colors.backgroundColor)
                    .padding(.top, 4)
            }
            
            Spacer()
            
            // 하단 버튼들 (다운로드 & 공유)
            HStack {
                // 다운로드 버튼 (좌측)
                Button(action: {
                    downloadCurrentImage()
                }) {
                    Image(systemName: "arrow.down.to.line")
                        .font(.title2)
                        .fontWeight(.medium)
                        .foregroundColor(Constants.Colors.backgroundColor)
                        .frame(width: 44, height: 44)
                        .background(Constants.Colors.textColor.opacity(0.3))
                        .clipShape(Circle())
                }
                .disabled(isDownloadingForSave)
                
                Spacer()
                
                // 공유 버튼 (우측, 설정이 활성화된 경우)
                if configuration.showMoreButton {
                    Button(action: {
                        shareCurrentImage()
                    }) {
                        Image(systemName: "square.and.arrow.up")
                            .font(.title2)
                            .fontWeight(.medium)
                            .foregroundColor(Constants.Colors.backgroundColor)
                            .frame(width: 44, height: 44)
                            .background(Constants.Colors.textColor.opacity(0.3))
                            .clipShape(Circle())
                    }
                    .disabled(isDownloadingImage)
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 50)
        }
    }
    
    // MARK: - 헬퍼 메서드들
    
    /// 현재 이미지 다운로드 (저장용)
    private func downloadCurrentImage() {
        let currentImageUrl = imageUrls[currentImageIndex]
        downloadAndSaveImage(from: currentImageUrl)
    }
    
    /// 현재 이미지 공유
    private func shareCurrentImage() {
        let currentImageUrl = imageUrls[currentImageIndex]
        downloadAndShareImage(from: currentImageUrl)
    }
    
    /// 이미지 다운로드 및 공유
    private func downloadAndShareImage(from urlString: String) {
        guard let url = URL(string: urlString) else { return }
        
        isDownloadingImage = true
        
        // Kingfisher를 사용해 이미지 다운로드
        KingfisherManager.shared.retrieveImage(with: url) { result in
            DispatchQueue.main.async {
                isDownloadingImage = false
                
                switch result {
                case .success(let value):
                    imageToShare = value.image
                    showingShareSheet = true
                case .failure(_):
                    // 다운로드 실패 시 에러 처리 (선택적으로 알림 표시)
                    break
                }
            }
        }
    }
    
    /// 이미지 다운로드 및 Photos 라이브러리에 저장
    private func downloadAndSaveImage(from urlString: String) {
        guard let url = URL(string: urlString) else { return }
        
        isDownloadingForSave = true
        
        // Kingfisher를 사용해 이미지 다운로드
        KingfisherManager.shared.retrieveImage(with: url) { result in
            DispatchQueue.main.async {
                isDownloadingForSave = false
                
                switch result {
                case .success(let value):
                    saveImageToPhotoLibrary(value.image)
                case .failure(_):
                    // 다운로드 실패 시 에러 처리
                    break
                }
            }
        }
    }
    
    /// Photos 라이브러리에 이미지 저장
    private func saveImageToPhotoLibrary(_ image: UIImage) {
        PHPhotoLibrary.requestAuthorization { status in
            DispatchQueue.main.async {
                switch status {
                case .authorized, .limited:
                    // 권한이 있는 경우 저장 진행
                    PHPhotoLibrary.shared().performChanges({
                        PHAssetChangeRequest.creationRequestForAsset(from: image)
                    }) { success, error in
                        DispatchQueue.main.async {
                            if success {
                                // 저장 성공 - 메시지 표시
                                showSaveMessage()
                            } else {
                                // 저장 실패 처리
                                print("이미지 저장 실패: \(error?.localizedDescription ?? "Unknown error")")
                            }
                        }
                    }
                case .denied, .restricted:
                    // 권한이 거부된 경우 - 설정으로 안내하거나 에러 메시지 표시
                    print("Photos 라이브러리 접근 권한이 거부되었습니다.")
                case .notDetermined:
                    // 권한 상태가 결정되지 않은 경우
                    break
                @unknown default:
                    break
                }
            }
        }
    }
    
    /// 저장 완료 메시지 표시 및 자동 숨김
    private func showSaveMessage() {
        withAnimation(.easeInOut(duration: 0.3)) {
            showingSaveMessage = true
        }
        
        // 2초 후 메시지 숨김
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            withAnimation(.easeInOut(duration: 0.3)) {
                showingSaveMessage = false
            }
        }
    }
    
    /// 줌 상태 초기화
    private func resetZoom() {
        scale = 1.0
        offset = .zero
    }
}

// MARK: - UIKit 기반 줌 가능한 이미지 뷰
/**
 * UIScrollView를 활용한 줌 가능한 이미지 뷰 컴포넌트
 * 
 * 주요 기능:
 * - 핀치 줌 (1.0x ~ 5.0x)
 * - 더블탭 줌 토글
 * - 이미지 중앙 정렬
 * - 비동기 이미지 로딩
 * - AspectFit 모드로 화면에 맞춤
 */
struct ZoomableImageView: UIViewRepresentable {
    /// 표시할 이미지 URL
    let imageUrl: String
    /// 현재 줌 배율 (바인딩)
    @Binding var scale: CGFloat
    /// 현재 이미지 오프셋 (바인딩)
    @Binding var offset: CGSize
    /// 배경색
    let backgroundColor: Color
    
    func makeUIView(context: Context) -> UIScrollView {
        let scrollView = createScrollView(context: context)
        let imageView = createImageView()
        
        scrollView.addSubview(imageView)
        loadImage(imageView: imageView, scrollView: scrollView, context: context)
        addDoubleTapGesture(scrollView: scrollView, context: context)
        
        return scrollView
    }
    
    func updateUIView(_ uiView: UIScrollView, context: Context) {
        // 필요시 업데이트 로직
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    // MARK: - UIScrollView 생성
    private func createScrollView(context: Context) -> UIScrollView {
        let scrollView = UIScrollView()
        scrollView.delegate = context.coordinator
        scrollView.minimumZoomScale = 1.0
        scrollView.maximumZoomScale = 5.0
        scrollView.bouncesZoom = true
        scrollView.showsVerticalScrollIndicator = false
        scrollView.showsHorizontalScrollIndicator = false
        scrollView.backgroundColor = UIColor(backgroundColor)
        return scrollView
    }
    
    // MARK: - UIImageView 생성
    private func createImageView() -> UIImageView {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.tag = 100
        return imageView
    }
    
    // MARK: - 이미지 로딩
    private func loadImage(imageView: UIImageView, scrollView: UIScrollView, context: Context) {
        guard let url = URL(string: imageUrl) else { return }
        
        imageView.kf.setImage(with: url) { result in
            switch result {
            case .success(let value):
                DispatchQueue.main.async {
                    context.coordinator.setupImageView(
                        scrollView: scrollView, 
                        imageView: imageView, 
                        image: value.image
                    )
                }
            case .failure(_):
                break
            }
        }
    }
    
    // MARK: - 더블탭 제스처 추가
    private func addDoubleTapGesture(scrollView: UIScrollView, context: Context) {
        let doubleTap = UITapGestureRecognizer(
            target: context.coordinator, 
            action: #selector(Coordinator.handleDoubleTap(_:))
        )
        doubleTap.numberOfTapsRequired = 2
        scrollView.addGestureRecognizer(doubleTap)
    }
    
    // MARK: - Coordinator 클래스
    class Coordinator: NSObject, UIScrollViewDelegate {
        let parent: ZoomableImageView
        
        init(_ parent: ZoomableImageView) {
            self.parent = parent
        }
        
        /// 줌 대상 뷰 반환
        func viewForZooming(in scrollView: UIScrollView) -> UIView? {
            return scrollView.viewWithTag(100)
        }
        
        /// 줌 변경 시 이미지 중앙 정렬 및 상태 업데이트
        func scrollViewDidZoom(_ scrollView: UIScrollView) {
            centerImage(in: scrollView)
            parent.scale = scrollView.zoomScale
        }
        
        /// 이미지 뷰 설정 (크기 및 위치)
        func setupImageView(scrollView: UIScrollView, imageView: UIImageView, image: UIImage) {
            let scrollViewSize = scrollView.bounds.size
            let imageSize = image.size
            
            // 스크롤뷰 크기가 유효하지 않으면 지연 후 재시도
            guard scrollViewSize.width > 0 && scrollViewSize.height > 0 else {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    self.setupImageView(scrollView: scrollView, imageView: imageView, image: image)
                }
                return
            }
            
            // AspectFit으로 화면에 맞는 크기 계산
            let widthRatio = scrollViewSize.width / imageSize.width
            let heightRatio = scrollViewSize.height / imageSize.height
            let minRatio = min(widthRatio, heightRatio)
            
            // 이미지 표시 크기 설정
            let displaySize = CGSize(
                width: imageSize.width * minRatio,
                height: imageSize.height * minRatio
            )
            
            // 이미지뷰 프레임 설정
            imageView.frame = CGRect(origin: .zero, size: displaySize)
            
            // 스크롤뷰 콘텐츠 크기 및 줌 설정
            scrollView.contentSize = displaySize
            scrollView.minimumZoomScale = 1.0
            scrollView.maximumZoomScale = 5.0
            scrollView.zoomScale = 1.0
            
            // 이미지 중앙 배치
            centerImage(in: scrollView)
        }
        
        /// 이미지를 스크롤뷰 중앙에 배치
        func centerImage(in scrollView: UIScrollView) {
            guard let imageView = scrollView.viewWithTag(100) else { return }
            
            let boundsSize = scrollView.bounds.size
            var frameToCenter = imageView.frame
            
            // 수평 중앙 정렬
            if frameToCenter.size.width < boundsSize.width {
                frameToCenter.origin.x = (boundsSize.width - frameToCenter.size.width) / 2
            } else {
                frameToCenter.origin.x = 0
            }
            
            // 수직 중앙 정렬
            if frameToCenter.size.height < boundsSize.height {
                frameToCenter.origin.y = (boundsSize.height - frameToCenter.size.height) / 2
            } else {
                frameToCenter.origin.y = 0
            }
            
            imageView.frame = frameToCenter
        }
        
        /// 더블탭 제스처 처리 - 줌 토글
        @objc func handleDoubleTap(_ gesture: UITapGestureRecognizer) {
            guard let scrollView = gesture.view as? UIScrollView else { return }
            
            if scrollView.zoomScale > scrollView.minimumZoomScale {
                // 현재 확대 상태이면 원래 크기로
                scrollView.setZoomScale(scrollView.minimumZoomScale, animated: true)
            } else {
                // 현재 원래 크기이면 확대
                let location = gesture.location(in: scrollView)
                let zoomRect = zoomRect(
                    for: scrollView.maximumZoomScale / 2, 
                    withCenter: location, 
                    in: scrollView
                )
                scrollView.zoom(to: zoomRect, animated: true)
            }
        }
        
        /// 줌 영역 계산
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

// MARK: - UIActivityViewController 래퍼
/**
 * iOS 네이티브 공유 기능을 SwiftUI에서 사용하기 위한 래퍼
 * 
 * 제공하는 공유 옵션:
 * - 이미지 저장 (사진 라이브러리)
 * - 메시지, 메일로 공유
 * - SNS 앱으로 공유 (Instagram, Twitter 등)
 * - AirDrop 공유
 * - 다른 앱으로 공유
 */
struct ActivityViewController: UIViewControllerRepresentable {
    let activityItems: [Any]
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(
            activityItems: activityItems,
            applicationActivities: nil
        )
        
        // iPad에서 팝오버로 표시하기 위한 설정
        if let popover = controller.popoverPresentationController {
            popover.sourceView = UIApplication.shared.connectedScenes
                .compactMap { $0 as? UIWindowScene }
                .first?.windows
                .first { $0.isKeyWindow }
            popover.sourceRect = CGRect(x: UIScreen.main.bounds.width - 50, y: 50, width: 44, height: 44)
        }
        
        return controller
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

// MARK: - 미리보기
#Preview {
    FullScreenImageViewer(
        imageUrls: [
            "https://example.com/image1.jpg",
            "https://example.com/image2.jpg"
        ],
        selectedImageUrl: "https://example.com/image1.jpg"
    )
}
