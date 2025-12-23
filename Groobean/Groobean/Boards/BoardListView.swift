//
//  BoardListView.swift  
//  Groobean
//
//  Created by 문주성 on 7/24/25.
//

import SwiftUI
// MARK: - 게시판 리스트 뷰
/**
 * 그룹 내 게시글들을 카테고리별로 필터링하여 보여주는 메인 게시판 화면
 * 
 * 주요 기능:
 * - 카테고리별 게시글 필터링 (공지사항, 자유게시판, 질문 등)
 * - 게시글 목록 스크롤뷰 표시
 * - 새 게시글 작성 버튼
 * - 게시글 상세 화면으로의 네비게이션
 * - 실시간 게시글 상태 업데이트
 * 
 * UI 구조:
 * - 상단: 고정 헤더 (그룹 이름, 알림 버튼 등)
 * - 중간: 카테고리 필터 버튼들
 * - 하단: 게시글 리스트 (LazyVStack으로 성능 최적화)
 */
struct BoardListView: View {
    /// 게시판 데이터 및 상태 관리를 담당하는 ViewModel
    @StateObject private var viewModel = BoardListViewModel()

    var body: some View {
        VStack(spacing: 0) {
            // MARK: - 헤더 (상단 고정)
            headerView
                .padding(.horizontal, 32)
                .padding(.top, 120)
                .padding(.bottom, 36)
                .background(Constants.Colors.primaryColor)
                .clipShape(Constants.RoundedCornerShape(radius: Constants.CornerRadius.block, corners: [.bottomLeft, .bottomRight]))

            // MARK: - 스크롤뷰 (게시글 목록)
            ScrollView(showsIndicators: true) {
                LazyVStack(spacing: 0) {
                    if viewModel.posts.isEmpty && !viewModel.isSearching {
                        emptyStateView
                    } else if viewModel.isSearching && viewModel.posts.isEmpty {
                        emptySearchResultView
                    } else {
                        postListContent
                    }
                }
                .padding(.top, 4) // 게시판 셀 최상단 패딩
                .padding(.bottom, 100)
            }
            .background(Constants.Colors.backgroundColor)
        }
        .ignoresSafeArea(edges: .top)
        .background(Constants.Colors.backgroundColor)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("게시판")
                    .font(.title2)
                    .foregroundStyle(Constants.Colors.textColor)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .alert("오류", isPresented: $viewModel.showError) {
            Button("확인") { }
        } message: {
            Text(viewModel.errorMessage ?? "알 수 없는 오류가 발생했습니다.")
        }
        .refreshable {
            viewModel.refreshPosts()
        }
        // MARK: - 플로팅 액션 버튼
//        .overlay(
//            VStack {
//                Spacer()
//                HStack {
//                    Spacer()
//                    NavigationLink(destination: BoardEditingView(onPostCreated: { newPost in
//                        viewModel.addNewPost(newPost)
//                    })) {
//                        Image(systemName: "plus")
//                            .font(.title2)
//                            .fontWeight(.semibold)
//                            .foregroundColor(Constants.Colors.backgroundColor)
//                            .frame(width: 56, height: 56)
//                            .background(Constants.Colors.primaryColor)
//                            .clipShape(Circle())
//                            .shadow(color: Constants.Colors.textColor.opacity(0.2), radius: 4, x: 0, y: 2)
//                    }
//                    .padding(.trailing, 20)
//                    .padding(.bottom, 150)
//                }
//            }
//        )
        .floatingPlusLink(destination: BoardEditingView(onPostCreated: { newPost in
            viewModel.addNewPost(newPost)
        }))
    }

    // MARK: - 컨텐츠 뷰들
    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Spacer()
                .frame(height: 100)

            Image(systemName: "doc.text")
                .font(.system(size: 48))
                .foregroundColor(Constants.Colors.lightGrayColor)

            Text("게시글이 없습니다")
                .font(.headline)
                .fontWeight(.medium)
                .foregroundColor(Constants.Colors.textColor)

            Spacer()
        }
        .padding(.horizontal, 32)
    }

    private var emptySearchResultView: some View {
        VStack(spacing: 16) {
            Spacer()
                .frame(height: 100)

            Image(systemName: "magnifyingglass")
                .font(.system(size: 48))
                .foregroundColor(Constants.Colors.lightGrayColor)

            Text("\(viewModel.searchOption.rawValue)에서 검색 결과가 없습니다")
                .font(.headline)
                .fontWeight(.medium)
                .foregroundColor(Constants.Colors.textColor)

            Text("다른 검색어나 검색 옵션을\n시도해보세요")
                .font(.body)
                .foregroundColor(Constants.Colors.lightGrayColor)
                .multilineTextAlignment(.center)

            Spacer()
        }
        .padding(.horizontal, 32)
    }

    private var postListContent: some View {
        Group {
            if viewModel.isSearching {
                searchResultHeader
            }

            ForEach(viewModel.posts, id: \.postID) { post in
                NavigationLink(destination: BoardDetailView(post: post, viewModel: viewModel)) {
                    BoardListCellView(post: post, viewModel: viewModel)
                        .contentShape(Rectangle())
                }
                .buttonStyle(PlainButtonStyle())
                .onAppear {
                    // 📌 스크롤 끝 감지: 마지막 게시글이 화면에 나타나면 추가 로딩
                    if post.postID == viewModel.posts.last?.postID {
                        viewModel.loadMorePosts()
                    }
                }
            }

            // 📌 추가 로딩 중 인디케이터
            if viewModel.isLoadingMore {
                HStack {
                    Spacer()
                    ProgressView()
                        .padding()
                    Spacer()
                }
            }

            // 📌 "더 보기" 안내 문구 (글이 더 있을 때만 표시)
            if viewModel.hasMorePosts && !viewModel.isLoadingMore && !viewModel.posts.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "arrow.down.circle")
                        .font(.title3)
                        .foregroundColor(Constants.Colors.lightGrayColor)

                    Text("위로 스크롤하여 새 글 보기")
                        .font(.caption)
                        .foregroundColor(Constants.Colors.lightGrayColor)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 20)
            }
        }
    }

    private var searchResultHeader: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .font(.caption)
                .foregroundColor(Constants.Colors.lightGrayColor)

            Text("\(viewModel.searchOption.rawValue)에서 \"\(viewModel.searchText)\" 검색 (\(viewModel.posts.count)건)")
                .font(.caption)
                .foregroundColor(Constants.Colors.lightGrayColor)

            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(Constants.Colors.lightGrayColor.opacity(0.1))
    }
    
    // MARK: - 헤더 뷰 (검색바 포함)
    private var headerView: some View {
        VStack(spacing: 16) {
            // 검색바
            HStack(spacing: 0) {
                // 드롭다운 메뉴
                Menu {
                    ForEach(SearchOption.allCases, id: \.self) { option in
                        Button {
                            viewModel.searchOption = option
                        } label: {
                            HStack {
                                Text(option.rawValue)
                                if viewModel.searchOption == option {
                                    Image(systemName: "checkmark")
                                }
                            }
                        }
                    }
                } label: {
                    HStack(spacing: 4) {
                        Text(viewModel.searchOption.rawValue)
                            .font(.caption)
                            .foregroundColor(Constants.Colors.textColor)
                        Image(systemName: "chevron.down")
                            .font(.caption2)
                            .foregroundColor(Constants.Colors.lightGrayColor)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 8)
                    .background(Constants.Colors.backgroundColor)
                    .cornerRadius(Constants.CornerRadius.smallButton)
                }
                .frame(width: 100)

                // 구분선
                Rectangle()
                    .fill(Constants.Colors.lightGrayColor.opacity(0.3))
                    .frame(width: 1)
                    .padding(.vertical, 8)

                // 검색 필드
                HStack(spacing: 8) {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(Constants.Colors.lightGrayColor)
                        .font(.system(size: 14))

                    TextField("게시글 검색...", text: $viewModel.searchText)
                        .font(.body)
                        .foregroundColor(Constants.Colors.textColor)

                    // X 버튼 (검색어가 있을 때만 표시)
                    if !viewModel.searchText.isEmpty {
                        Button {
                            viewModel.clearSearch()
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(Constants.Colors.lightGrayColor)
                                .font(.system(size: 14))
                        }
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Constants.Colors.backgroundColor)
            }
            .frame(height: 44)
            .background(Constants.Colors.backgroundColor)
            .cornerRadius(Constants.CornerRadius.longButton)
            .shadow(color: Color.black.opacity(0.25), radius: 4, x: 0, y: 2)
        }
    }
}

// MARK: - 하단 탭 열거형
enum BottomTab: CaseIterable {
    case home, board, progress, schedule, settings

    var title: String {
        switch self {
        case .home: return "HOME"
        case .board: return "게시판"
        case .progress: return "진도"
        case .schedule: return "일정"
        case .settings: return "설정"
        }
    }
}

#Preview {
    BoardListView()
}
