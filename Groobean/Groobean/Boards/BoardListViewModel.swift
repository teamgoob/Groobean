//
//  BoardListViewModel.swift
//  Groobean
//
//  Created by 문주성 on 7/24/25.
//

import Foundation
import Combine
import FirebaseFirestore

// MARK: - 검색 옵션 열거형
/**
 * 게시글 검색 시 검색 범위를 지정하는 옵션
 */
enum SearchOption: String, CaseIterable {
    case title = "제목"
    case titleAndContent = "제목+내용"
    case content = "내용"
}

// MARK: - 게시판 리스트 뷰모델
/**
 * BoardListView의 데이터와 비즈니스 로직을 관리하는 ViewModel
 *
 * 주요 책임:
 * - 게시글 목록 데이터 관리 및 상태 추적
 * - 카테고리별 게시글 필터링 로직
 * - 검색 기능 및 검색 옵션 관리
 * - BoardManager와의 통신을 통한 데이터 CRUD
 * - UI 상태 (로딩, 에러) 관리
 * - 게시글 좋아요, 댓글 등 상호작용 처리
 *
 * @MainActor 적용으로 UI 업데이트를 메인 스레드에서 안전하게 처리
 */
@MainActor
class BoardListViewModel: ObservableObject {
    // MARK: - Published Properties (UI 바인딩용)
    
    /// 현재 표시 중인 게시글 목록 (카테고리 필터 적용됨)
    @Published var posts: [PostModel] = []
    
    /// 데이터 로딩 상태 (스피너 표시용)
    @Published var isLoading = false
    
    /// 에러 메시지 내용
    @Published var errorMessage: String?
    
    /// 에러 알림창 표시 여부
    @Published var showError = false

    /// 검색어 입력 텍스트
    @Published var searchText: String = ""

    /// 검색 옵션 (제목, 제목+내용, 내용)
    @Published var searchOption: SearchOption = .titleAndContent

    /// 검색 중인지 여부
    var isSearching: Bool {
        return !searchText.trimmingCharacters(in: .whitespaces).isEmpty
    }

    // MARK: - Pagination Properties (페이지네이션 관련)

    /// 추가 데이터 로딩 중 상태 (스피너 표시용)
    @Published var isLoadingMore = false

    /// 더 로드할 게시글이 있는지 여부 (false면 "더 보기" 안내 숨김)
    @Published var hasMorePosts = true

    /// 마지막으로 로드한 공지사항 문서 스냅샷
    private var lastNoticeDocumentSnapshot: DocumentSnapshot?

    /// 마지막으로 로드한 일반글 문서 스냅샷
    private var lastGeneralDocumentSnapshot: DocumentSnapshot?

    /// 모든 공지사항 로드 완료 여부
    private var allNoticesLoaded = false

    /// 📌 페이지 크기 설정
    /// 초기 로딩 및 추가 로딩 시 가져올 게시글 개수 (40개)
    private let pageSize = 40

    // MARK: - Private Properties

    /// 현재 조회 중인 그룹 ID (게시글이 속한 그룹)
    private var groupId: String

    /// Combine 구독 관리용 (메모리 누수 방지)
    private var cancellables = Set<AnyCancellable>()

    /// 좋아요 토글 작업 관리 (동시성 제어용)
    private var likeOperations: [String: Task<Void, Never>] = [:]
    
    // MARK: - Initialization
    
    /**
     * ViewModel 초기화
     *
     * 현재 사용자가 선택한 그룹의 게시글을 조회
     * 초기화 시 자동으로 선택된 카테고리의 게시글들을 로드
     */
    init() {
        self.groupId = AuthManager.shared.currentUserData?.selectedGroupId ?? "TeamGroobean"
        loadPosts()
        setupGroupChangeObserver()
        setupSearchDebounce()
    }

    /**
     * 그룹 변경 감지를 위한 옵저버 설정
     * 사용자가 다른 그룹을 선택하면 자동으로 해당 그룹의 게시글을 로드
     */
    private func setupGroupChangeObserver() {
        // AuthManager의 selectedGroupId 변경을 감지
        NotificationCenter.default.publisher(for: NSNotification.Name("SelectedGroupIdChanged"))
            .sink { [weak self] _ in
                Task { @MainActor in
                    self?.updateGroupId()
                }
            }
            .store(in: &cancellables)
    }

    /**
     * 그룹 ID 업데이트 및 게시글 새로고침
     */
    private func updateGroupId() {
        let newGroupId = AuthManager.shared.currentUserData?.selectedGroupId ?? "TeamGroobean"
        if newGroupId != groupId {
            groupId = newGroupId
            loadPosts()
        }
    }

    /**
     * 검색어 입력 시 디바운스 설정 (0.3초 딜레이)
     * 사용자가 타이핑을 멈춘 후 0.3초 뒤에 검색 실행
     */
    private func setupSearchDebounce() {
        $searchText
            .debounce(for: .milliseconds(300), scheduler: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.performSearch()
            }
            .store(in: &cancellables)

        // 검색 옵션 변경 시에도 즉시 재검색
        $searchOption
            .sink { [weak self] _ in
                self?.performSearch()
            }
            .store(in: &cancellables)
    }

    /**
     * 검색 실행 메서드
     * 검색어가 있으면 검색, 없으면 전체 게시글 로드
     */
    private func performSearch() {
        if isSearching {
            searchPosts()
        } else {
            loadPosts()
        }
    }
    
    // MARK: - Load Posts
    /**
     * 📌 초기 게시글 로딩 (페이지네이션 리셋)
     * - 페이지네이션 상태를 초기화하고 처음부터 게시글을 로드합니다
     * - pageSize 만큼 게시글을 가져옵니다 (현재: 40개)
     */
    func loadPosts() {
        isLoading = true
        // 페이지네이션 상태 초기화
        lastNoticeDocumentSnapshot = nil
        lastGeneralDocumentSnapshot = nil
        allNoticesLoaded = false
        hasMorePosts = true

        Task {
            let result = await BoardManager.shared.fetchPosts(
                groupId: groupId,
                limit: pageSize,
                lastNoticeDocument: nil,
                lastGeneralDocument: nil
            )

            await MainActor.run {
                switch result {
                case .success(let (fetchedPosts, lastNoticeDoc, lastGeneralDoc, noticesCompleted)):
                    self.posts = fetchedPosts
                    self.lastNoticeDocumentSnapshot = lastNoticeDoc
                    self.lastGeneralDocumentSnapshot = lastGeneralDoc
                    self.allNoticesLoaded = noticesCompleted

                    // 📌 가져온 게시글 수가 페이지 크기보다 작으면 더 이상 로드할 게시글이 없음
                    if fetchedPosts.count < self.pageSize {
                        self.hasMorePosts = false
                    }
                case .failure(let error):
                    self.showError(error.localizedDescription)
                }
                self.isLoading = false
            }
        }
    }

    /**
     * 📌 추가 게시글 로딩 (무한 스크롤)
     * - 사용자가 스크롤을 끝까지 내리면 호출됩니다
     * - pageSize 만큼 게시글을 추가로 가져옵니다 (현재: 40개)
     */
    func loadMorePosts() {
        // 이미 로딩 중이거나, 더 이상 로드할 게시글이 없거나, 검색 중이면 리턴
        guard !isLoadingMore, hasMorePosts, !isSearching else { return }

        isLoadingMore = true

        Task {
            let result = await BoardManager.shared.fetchPosts(
                groupId: groupId,
                limit: pageSize,
                lastNoticeDocument: allNoticesLoaded ? nil : lastNoticeDocumentSnapshot,
                lastGeneralDocument: lastGeneralDocumentSnapshot
            )

            await MainActor.run {
                switch result {
                case .success(let (fetchedPosts, lastNoticeDoc, lastGeneralDoc, noticesCompleted)):
                    // 📌 기존 게시글에 새로운 게시글을 추가
                    self.posts.append(contentsOf: fetchedPosts)
                    self.lastNoticeDocumentSnapshot = lastNoticeDoc
                    self.lastGeneralDocumentSnapshot = lastGeneralDoc
                    self.allNoticesLoaded = noticesCompleted

                    // 📌 가져온 게시글 수가 페이지 크기보다 작으면 더 이상 로드할 게시글이 없음
                    if fetchedPosts.count < self.pageSize {
                        self.hasMorePosts = false
                    }
                case .failure(let error):
                    self.showError(error.localizedDescription)
                }
                self.isLoadingMore = false
            }
        }
    }
    
    
    // MARK: - Add New Post
    func addNewPost(_ post: PostModel) {
        // 새 게시글을 추가하고 전체 리스트를 정렬
        posts.append(post)
        posts = sortPostsByCategory(posts)
    }
    
    // MARK: - Update Post
    func updatePost(_ updatedPost: PostModel) {
        Task {
            let result = await BoardManager.shared.updatePost(groupId: groupId, post: updatedPost)
            
            await MainActor.run {
                switch result {
                case .success(let post):
                    if let index = self.posts.firstIndex(where: { $0.postID == post.postID }) {
                        self.posts[index] = post
                    }
                case .failure(let error):
                    self.showError(error.localizedDescription)
                }
            }
        }
    }
    
    // MARK: - Update Post in List
    func updatePostInList(_ updatedPost: PostModel) {
        if let index = self.posts.firstIndex(where: { $0.postID == updatedPost.postID }) {
            self.posts[index] = updatedPost
            // 업데이트 후 전체 리스트를 정렬
            self.posts = sortPostsByCategory(self.posts)
        } else {
            // 게시글이 목록에 없으면 추가하고 정렬
            self.posts.append(updatedPost)
            self.posts = sortPostsByCategory(self.posts)
        }
    }
    
    // MARK: - Delete Post
    func deletePost(postID: String) {
        Task {
            let result = await BoardManager.shared.deletePost(groupId: groupId, postId: postID)
            
            await MainActor.run {
                switch result {
                case .success:
                    self.posts.removeAll { $0.postID == postID }
                case .failure(let error):
                    self.showError(error.localizedDescription)
                }
            }
        }
    }
    
    // MARK: - Remove Post from List (UI only)
    func removePost(postID: String) {
        self.posts.removeAll { $0.postID == postID }
    }
    
    // MARK: - Toggle Like
    func toggleLike(for postID: String) {
        guard let userId = AuthManager.shared.currentUser?.uid else {
            showError("로그인이 필요합니다.")
            return
        }

        // 이전 작업 취소 (동시성 제어)
        likeOperations[postID]?.cancel()

        // 즉시 UI 업데이트 (낙관적 업데이트)
        if let index = self.posts.firstIndex(where: { $0.postID == postID }) {
            self.posts[index].isLikedByAuthUser.toggle()
            if self.posts[index].isLikedByAuthUser {
                self.posts[index].likes += 1
                if !self.posts[index].likedByUsers.contains(userId) {
                    self.posts[index].likedByUsers.append(userId)
                }
            } else {
                self.posts[index].likes = max(0, self.posts[index].likes - 1)
                self.posts[index].likedByUsers.removeAll { $0 == userId }
            }
        }

        // 새로운 작업 생성 및 저장
        likeOperations[postID] = Task {
            let result = await BoardManager.shared.toggleLike(groupId: groupId, postId: postID, userId: userId)

            await MainActor.run {
                // Task가 취소되었으면 상태 업데이트 하지 않음
                guard !Task.isCancelled else { return }

                switch result {
                case .success(let updatedPost):
                    // 서버에서 받은 업데이트된 게시글 정보로 로컬 상태 업데이트
                    if let index = self.posts.firstIndex(where: { $0.postID == postID }) {
                        self.posts[index] = updatedPost
                    }
                case .failure(let error):
                    // 실패 시 원래 상태로 되돌리기
                    if let index = self.posts.firstIndex(where: { $0.postID == postID }) {
                        self.posts[index].isLikedByAuthUser.toggle()
                        if self.posts[index].isLikedByAuthUser {
                            self.posts[index].likes += 1
                            if !self.posts[index].likedByUsers.contains(userId) {
                                self.posts[index].likedByUsers.append(userId)
                            }
                        } else {
                            self.posts[index].likes = max(0, self.posts[index].likes - 1)
                            self.posts[index].likedByUsers.removeAll { $0 == userId }
                        }
                    }
                    self.showError(error.localizedDescription)
                }

                // 작업 완료 후 딕셔너리에서 제거
                self.likeOperations[postID] = nil
            }
        }
    }
    
    // MARK: - Increment View Count
    func incrementViewCount(for postID: String) {
        Task {
            _ = await BoardManager.shared.incrementViewCount(groupId: groupId, postId: postID)
        }
    }
    
    // MARK: - Get Comment Count
    func getCommentCount(for postID: String) -> Int {
        return posts.first { $0.postID == postID }?.commentCount ?? 0
    }
    
    // MARK: - Get View Count
    func getViewCount(for postID: String) -> Int {
        return posts.first { $0.postID == postID }?.viewCount ?? 0
    }

    // MARK: - Update View Count
    func updateViewCount(for postID: String, newViewCount: Int) {
        if let index = posts.firstIndex(where: { $0.postID == postID }) {
            posts[index].viewCount = newViewCount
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

    // MARK: - Search Posts
    /**
     * 선택된 검색 옵션과 검색어로 게시글 검색
     */
    func searchPosts() {
        isLoading = true

        Task {
            let result = await BoardManager.shared.searchPosts(
                groupId: groupId,
                keyword: searchText,
                option: searchOption,
                categories: ["일반", "공지사항"]
            )

            await MainActor.run {
                switch result {
                case .success(let fetchedPosts):
                    self.posts = fetchedPosts
                case .failure(let error):
                    self.showError(error.localizedDescription)
                }
                self.isLoading = false
            }
        }
    }

    /**
     * 검색어 초기화
     */
    func clearSearch() {
        searchText = ""
    }

    // MARK: - Sort Posts by Category Helper
    /**
     * 게시글을 카테고리별로 정렬하는 헬퍼 메서드
     * 공지사항을 상단에 고정하고, 그 아래 일반글을 시간순으로 배치
     *
     * - Parameter posts: 정렬할 게시글 배열
     * - Returns: 정렬된 게시글 배열 (공지사항 -> 일반글 순)
     */
    private func sortPostsByCategory(_ posts: [PostModel]) -> [PostModel] {
        // 공지사항과 일반글 분리
        let noticePosts = posts.filter { $0.category == "공지사항" }
            .sorted { $0.timestamp > $1.timestamp } // 공지사항도 시간순 정렬

        let generalPosts = posts.filter { $0.category != "공지사항" }
            .sorted { $0.timestamp > $1.timestamp } // 일반글 시간순 정렬

        // 공지사항을 먼저, 그 다음 일반글 순으로 배치
        return noticePosts + generalPosts
    }
}
