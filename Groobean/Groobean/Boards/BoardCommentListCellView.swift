//
//  BoardListCellView.swift
//  Groobean
//
//  Created by 문주성 on 7/24/25.
//

import SwiftUI

struct BoardCommentListCellView: View {
    let thread: CommentModel
    let isAuthor: Bool
    let isPostAuthor: Bool
    
    var onLikeTapped: (() -> Void)?
    var onReplyTapped: ((CommentModel) -> Void)? // 전체 댓글 객체 전달
    var onDeleteTapped: (() -> Void)?
    var onProfileImageTapped: (() -> AnyView)?
    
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
                    
                    // Thread content (답글인 경우 @username 포함)
                    HStack(alignment: .top, spacing: 0) {
                        if let replyToUsername = thread.replyToUsername {
                            Text("@\(replyToUsername) ")
                                .font(.subheadline)
                                .bold()
                                .foregroundColor(Constants.Colors.textColor)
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
