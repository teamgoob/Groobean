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
    
    /// 상단 고정 헤더의 높이 (검색바까지만 포함, 스크롤 시 겹침 방지용)
    private let headerHeight: CGFloat = 170
    /// 카테고리 필터 버튼 영역 높이
    private let categoryFilterHeight: CGFloat = 46
    
    var body: some View {
        NavigationStack {
            ZStack {
                // 배경색
                Constants.Colors.backgroundColor
                    .ignoresSafeArea()
                
                ZStack(alignment: .top) {
                    // 게시글 리스트 (헤더 높이 + 카테고리 필터 높이만큼 상단 패딩)
                    ScrollView {
                        LazyVStack(spacing: 0) {
                            
                            if viewModel.selectedCategories.isEmpty {
                                // 카테고리가 선택되지 않았을 때 안내 메시지
                                VStack(spacing: 16) {
                                    Spacer()
                                        .frame(height: 100)

                                    Image(systemName: "doc.text")
                                        .font(.system(size: 48))
                                        .foregroundColor(Constants.Colors.lightGrayColor)

                                    Text("카테고리가 선택되어있지 않습니다")
                                        .font(.headline)
                                        .fontWeight(.medium)
                                        .foregroundColor(Constants.Colors.textColor)

                                    Text("글을 확인하려면 위의 카테고리 버튼을 눌러주세요")
                                        .font(.body)
                                        .foregroundColor(Constants.Colors.lightGrayColor)
                                        .multilineTextAlignment(.center)

                                    Spacer()
                                }
                                .padding(.horizontal, 32)
                            } else if viewModel.isSearching && viewModel.posts.isEmpty {
                                // 검색 결과가 없을 때 안내 메시지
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
                            } else {
                                // 검색 결과 또는 일반 게시글 목록
                                if viewModel.isSearching {
                                    // 검색 결과 헤더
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

                                ForEach(Array(viewModel.posts.enumerated()), id: \.element.postID) { index, post in
                                    NavigationLink(destination: BoardDetailView(post: post, viewModel: viewModel)) {
                                        PostListCellView(post: post, viewModel: viewModel)
                                            .padding(.horizontal, 16)
                                            .padding(.top, 12)
                                            .padding(.bottom, 12)
                                            .contentShape(Rectangle())
                                    }
                                    .buttonStyle(PlainButtonStyle())
                                    Divider()
                                        .padding(.horizontal, 16)
                                        .background(Constants.Colors.lightGrayColor.opacity(0.1))
                                }
                            }
                        }
                        .padding(.bottom, 100)
                    }
                    .safeAreaInset(edge: .top) {
                        Color.clear
                            .frame(height: headerHeight + categoryFilterHeight)
                    }
                }

                // 카테고리 필터 (초록색 헤더 아래, 리스트뷰 위)
                VStack {
                    Spacer()
                        .frame(height: headerHeight)

                    ZStack {
                        Constants.Colors.backgroundColor
                            .shadow(color: Constants.Colors.lightGrayColor.opacity(0.08), radius: 1, x: 0, y: 1)
                        categoryFilterView
                            .padding(.horizontal, 16)
                    }
                    .frame(height: categoryFilterHeight)
                    .frame(maxWidth: .infinity)
                    .overlay(alignment: .bottom) {
                        Rectangle()
                            .fill(Constants.Colors.lightGrayColor.opacity(0.15))
                            .frame(height: 0.5)
                    }

                    Spacer()
                }
                .ignoresSafeArea(edges: .top)

                // 상단 초록색 헤더 영역 (최상단)
                VStack {
                    ZStack {
                        Constants.Colors.primaryColor
                        headerView
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: headerHeight)
                    .clipShape(Constants.RoundedCornerShape(radius: Constants.CornerRadius.block, corners: [.bottomLeft, .bottomRight]))
                    .ignoresSafeArea(edges: .top)

                    Spacer()
                }

                // 플로팅 액션 버튼
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        NavigationLink(destination: BoardEditingView(onPostCreated: { newPost in
                            viewModel.addNewPost(newPost)
                        })) {
                            Image(systemName: "plus")
                                .font(.title2)
                                .fontWeight(.semibold)
                                .foregroundColor(Constants.Colors.backgroundColor)
                                .frame(width: 56, height: 56)
                                .background(Constants.Colors.primaryColor)
                                .clipShape(Circle())
                                .shadow(color: Constants.Colors.textColor.opacity(0.2), radius: 4, x: 0, y: 2)
                        }
                        .padding(.trailing, 20)
                        .padding(.bottom, 150) // 플로팅 탭바 위에 위치
                    }
                }
            }
        }
        .customBackButton()
        .alert("오류", isPresented: $viewModel.showError) {
            Button("확인") { }
        } message: {
            Text(viewModel.errorMessage ?? "알 수 없는 오류가 발생했습니다.")
        }
        .refreshable {
            viewModel.refreshPosts()
        }
    }
    
    // MARK: - 카테고리 필터 뷰
    var categoryFilterView: some View {
        HStack(spacing: 12) {
            ForEach(["일반", "공지사항"], id: \.self) { category in
                Button(action: {
                    viewModel.toggleCategory(category)
                }) {
                    HStack(spacing: 6) {
                        Image(systemName: category == "공지사항" ? "megaphone" : "doc.text")
                            .font(.caption)
                        Text(category)
                            .font(.caption)
                            .fontWeight(.medium)
                    }
                    .foregroundColor(Constants.Colors.textColor)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(
                        viewModel.isCategorySelected(category) ? 
                        (category == "공지사항" ? Constants.Colors.redColor : Constants.Colors.primaryColor) : 
                        (viewModel.selectedCategories.isEmpty ? Constants.Colors.lightGrayColor.opacity(0.1) : Constants.Colors.lightGrayColor.opacity(0.1))
                    )
                    .cornerRadius(Constants.CornerRadius.longButton)
                }
                .buttonStyle(PlainButtonStyle())
            }
            
            Spacer()
        }
    }
    
    // MARK: - 헤더 뷰 (검색바 포함)
    var headerView: some View {
        VStack(spacing: 12) {
            Spacer().frame(height: 60)

            // 제목
            Text("스터디이야기")
                .font(.title2)
                .foregroundColor(Constants.Colors.textColor)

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
            .shadow(color: Constants.Colors.lightGrayColor.opacity(0.2), radius: 2, x: 0, y: 1)
            .padding(.horizontal, 16)
            .padding(.bottom, 20)
        }
    }
}

// MARK: - 게시글 셀 뷰
struct PostListCellView: View {
    let post: PostModel
    @ObservedObject var viewModel: BoardListViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // 제목과 카테고리 아이콘, 시간
            HStack(alignment: .top, spacing: 8) {
                // 공지사항일 때만 아이콘 표시
                if post.category == "공지사항" {
                    Image(systemName: "megaphone")
                        .font(.caption)
                        .foregroundColor(Constants.Colors.backgroundColor)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 4)
                        .background(Constants.Colors.redColor)
                        .cornerRadius(Constants.CornerRadius.smallButton)
                }
                
                // 제목
                Text(post.title)
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(Constants.Colors.textColor)
                    .lineLimit(2)
                
                Spacer()
                
                // 시간
                Text(post.timestamp.timeAgoDisplay())
                    .font(.caption)
                    .foregroundColor(Constants.Colors.lightGrayColor)
            }
            
            // 중간: 설명
            Text(getDescription(for: post))
                .font(.body)
                .foregroundColor(Constants.Colors.textColor)
                .lineLimit(2)
            
            // 하단: 좋아요, 댓글, 조회수
            HStack {
                // 좋아요와 댓글
                HStack(spacing: 16) {
                    Button(action: {
                        viewModel.toggleLike(for: post.postID)
                    }) {
                        HStack(spacing: 4) {
                            Image(systemName: post.isLikedByAuthUser ? "heart.fill" : "heart")
                                .foregroundColor(post.isLikedByAuthUser ? Constants.Colors.redColor : Constants.Colors.lightGrayColor)
                                .font(.caption)
                            Text("\(post.likes)")
                                .font(.caption)
                                .foregroundColor(Constants.Colors.lightGrayColor)
                        }
                    }
                    .buttonStyle(PlainButtonStyle())
                    
                    HStack(spacing: 4) {
                        Image(systemName: "bubble.left")
                            .foregroundColor(Constants.Colors.lightGrayColor)
                            .font(.caption)
                        Text("\(post.commentCount)")
                            .font(.caption)
                            .foregroundColor(Constants.Colors.lightGrayColor)
                    }
                }
                
                Spacer()
                
                // 조회수
                Text("조회 \(max(0, post.viewCount))")
                    .font(.caption)
                    .foregroundColor(Constants.Colors.lightGrayColor)
            }
        }
        .padding(.vertical, 4)
    }
    
    // MARK: - 헬퍼 메서드들
    private func getDescription(for post: PostModel) -> String {
        // 실제 포스트 내용에서 앞부분을 가져옴
        let content = post.caption
        
        // 줄바꿈을 공백으로 변경하여 한 줄로 만들기
        let singleLineContent = content.replacingOccurrences(of: "\n", with: " ")
        
        // 연속된 공백을 하나로 줄이기
        let cleanedContent = singleLineContent.replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
        
        // 최대 길이 설정 (약 80자)
        let maxLength = 80
        
        if cleanedContent.count <= maxLength {
            return cleanedContent
        } else {
            // maxLength까지 자르고 "..." 추가
            let index = cleanedContent.index(cleanedContent.startIndex, offsetBy: maxLength)
            return String(cleanedContent[..<index]) + "..."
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
