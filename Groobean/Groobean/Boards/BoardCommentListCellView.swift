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
    var onReportTapped: (() -> Void)?
    var onProfileImageTapped: (() -> AnyView)?

    @State private var showingImageViewer: FullScreenImageViewer? = nil
    @State private var showingActionMenu = false
    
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
                                    .foregroundColor(Constants.Colors.backgroundColor)
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 2)
                                    .background(Constants.Colors.redColor)
                                    .cornerRadius(Constants.CornerRadius.smallButton)
                            }
                        }
                        
                        Spacer()

                        // 더보기 버튼 (모든 사용자에게 표시)
                        Button(action: {
                            showingActionMenu = true
                        }) {
                            Image(systemName: "ellipsis")
                                .font(.caption)
                                .foregroundColor(Constants.Colors.lightGrayColor)
                        }
                        .buttonStyle(PlainButtonStyle())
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
                                                .cornerRadius(Constants.CornerRadius.smallButton)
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
                                        .cornerRadius(Constants.CornerRadius.smallButton)
                                        .shadow(color: .black.opacity(0.2), radius: 4, x: 0, y: 2)
                                        .onTapGesture {
                                            showingImageViewer = FullScreenImageViewer(
                                                imageUrls: thread.imageUrls ?? [],
                                                selectedImageUrl: imageUrl
                                            )
                                        }
                                }
                            }
                            .padding(.top, 4)
                            .padding(.bottom, 12)
                        }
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
        .fullScreenCover(item: $showingImageViewer) { imageViewer in
            imageViewer
        }
        .confirmationDialog("댓글 관리", isPresented: $showingActionMenu) {
            if isAuthor {
                // 자신의 댓글인 경우
                Button("삭제하기", role: .destructive) {
                    onDeleteTapped?()
                }
            } else {
                // 타인의 댓글인 경우
                Button("신고하기", role: .destructive) {
                    onReportTapped?()
                }
            }
            Button("취소", role: .cancel) { }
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
                )
            ),
            isAuthor: false,
            isPostAuthor: false
        )
        .previewLayout(.sizeThatFits)
        .padding()
    }
}

