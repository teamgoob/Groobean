//
//  PostDetailView.swift
//  Groobean
//
//  Created by 문주성 on 7/24/25.
//

import SwiftUI

struct PostDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var post: PostModel
    @State private var isLiked: Bool = false
    @State private var likeCount: Int = 0
    
    init(post: PostModel? = nil) {
        // 전달받은 게시물 데이터로 초기화
        self._post = State(initialValue: post ?? BoardViewPreviewData.previewThread)
        self._isLiked = State(initialValue: post?.isLikedByAuthUser ?? false)
        self._likeCount = State(initialValue: post?.likes ?? 0)
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                // 더보기 버튼
                HStack {
                    Spacer()
                    
                    Button(action: {
                        // 더보기 액션
                    }) {
                        Image(systemName: "ellipsis")
                            .font(.title2)
                            .foregroundColor(.black)
                            .rotationEffect(.degrees(90))
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                
                // 프로필 헤더
                HStack(alignment: .top, spacing: 12) {
                    CircularProfileImageView(profileImageUrl: post.user?.profileImageUrl, size: .medium)
                    
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text(post.user?.username ?? "Unknown User")
                                .font(.headline)
                                .fontWeight(.bold)
                                .foregroundColor(.black)
                        }
                        
                        HStack {
                            Text(post.timestamp.timeAgoDisplay())
                                .font(.caption)
                                .foregroundColor(.gray)
                            
                            Text("조회 \(getViewCount(for: post))")
                                .font(.caption)
                                .foregroundColor(.gray)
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
                        Text(post.title)
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.black)
                            .lineLimit(2)
                        
                        // 본문 내용
                        Text(post.caption)
                            .font(.body)
                            .foregroundColor(.black)
                            .lineSpacing(4)
                    }
                    .padding(.horizontal, 16)
                    
                    // 좋아요 버튼
                    HStack {
                        Button(action: {
                            isLiked.toggle()
                            likeCount += isLiked ? 1 : -1
                        }) {
                            HStack(spacing: 8) {
                                Image(systemName: isLiked ? "heart.fill" : "heart")
                                    .foregroundColor(isLiked ? .red : .black)
                                    .font(.title3)
                                
                                Text("\(likeCount)")
                                    .font(.body)
                                    .foregroundColor(.black)
                            }
                        }
                        
                        Spacer()
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                }
                
                // 구분선
                Divider()
                    .padding(.horizontal, 16)
                    .padding(.vertical, 16)
                
                // 댓글 리스트
                BoardCommentListView(postId: post.postID, postOwnerUid: post.ownerUid)
                    .padding(.horizontal, 16)
            }
        }
        .background(Color.white)
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button(action: {
                    dismiss()
                }) {
                    Image(systemName: "chevron.left")
                        .font(.title2)
                        .foregroundColor(.black)
                }
            }
        }
        .onAppear {
            updateLikeState()
        }
    }
    
    // MARK: - 헬퍼 메서드들
    private func updateLikeState() {
        isLiked = post.isLikedByAuthUser
        likeCount = post.likes
    }
    
    private func getViewCount(for post: PostModel) -> Int {
        switch post.postID {
        case "post1": return 23
        case "post2": return 423
        case "post3": return 1052
        default: return 0
        }
    }
}

#Preview {
    PostDetailView()
}
