//
//  BoardListView.swift
//  Groobean
//
//  Created by 문주성 on 7/23/25.
//

import SwiftUI

struct BoardCommentListView: View {
    @State private var comments: [CommentModel] = []
    @State private var showingTextField = false
    @State private var commentText = ""
    private let postId: String
    private let postOwnerUid: String
    
    init(postId: String? = nil, postOwnerUid: String? = nil) {
        self.postId = postId ?? "post1" // 기본값 설정
        self.postOwnerUid = postOwnerUid ?? "user1" // 기본값 설정
        // 특정 게시물의 댓글을 로드하거나 기본 댓글 사용
        if let postId = postId {
            self._comments = State(initialValue: BoardViewPreviewData.getCommentsForPost(postId: postId))
        } else {
            self._comments = State(initialValue: BoardViewPreviewData.sampleComments)
        }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // 댓글 리스트0
            LazyVStack(spacing: 0) {
                ForEach(comments) { comment in
                    BoardCommentListCellView(
                        thread: comment,
                        isAuthor: comment.ownerUid == postOwnerUid,
                        onLikeTapped: {
                            if let index = comments.firstIndex(where: { $0.id == comment.id }) {
                                comments[index].isLikedByAuthUser.toggle()
                                comments[index].likes += comments[index].isLikedByAuthUser ? 1 : -1
                            }
                        },
                        onCommentTapped: {
                            showingTextField = true
                        },
                        onProfileImageTapped: {
                            // 프로필 뷰로 이동 (나중에 구현)
                            AnyView(Text("프로필 뷰"))
                        }
                    )
                }
            }
            
            // 댓글 입력창
            VStack(spacing: 0) {
                Divider()
                
                HStack(spacing: 12) {
                    Button(action: {
                        // 이미지 첨부 액션
                    }) {
                        Image(systemName: "photo")
                            .font(.title3)
                            .foregroundColor(Constants.Colors.lightGrayColor)
                    }
                    
                    HStack {
                        ZStack(alignment: .leading) {
                            if commentText.isEmpty {
                                Text("댓글을 입력해주세요")
                                    .font(.body)
                                    .foregroundColor(Constants.Colors.lightGrayColor.opacity(0.6))
                                    .padding(.leading, 4)
                            }
                            
                            TextField("", text: $commentText)
                                .font(.body)
                                .foregroundColor(Constants.Colors.textColor)
                                .accentColor(Constants.Colors.tintColor)
                        }
                        
                        if !commentText.isEmpty {
                            Button(action: {
                                addComment()
                            }) {
                                Image(systemName: "paperplane.fill")
                                    .font(.title3)
                                    .foregroundColor(Constants.Colors.primaryColor)
                            }
                        }
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Constants.Colors.backgroundColor)
                    .cornerRadius(Constants.CornerRadius.textField)
                    .overlay(
                        RoundedRectangle(cornerRadius: Constants.CornerRadius.textField)
                            .stroke(Constants.Colors.lightGrayColor.opacity(0.3), lineWidth: Constants.Sizes.borderLineWidth)
                    )
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Constants.Colors.backgroundColor)
            }
        }
    }
    
    private func addComment() {
        guard !commentText.isEmpty else { return }
        
        let newComment = BoardViewPreviewData.createNewComment(text: commentText, postId: postId)
        
        comments.append(newComment)
        commentText = ""
        showingTextField = false
    }
}

#Preview {
    BoardCommentListView()
}
