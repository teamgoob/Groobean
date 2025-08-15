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
    
    var onLikeTapped: (() -> Void)?
    var onCommentTapped: (() -> Void)?
    var onProfileImageTapped: (() -> AnyView)?
    
    var body: some View {
        
        VStack(spacing: 12) {
            HStack(alignment: .top, spacing: 12) {
                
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
                            
                            // 작성자 배지
                            if isAuthor {
                                Text("작성자")
                                    .font(.caption2)
                                    .fontWeight(.bold)
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 2)
                                    .background(Constants.Colors.redColor)
                                    .cornerRadius(Constants.CornerRadius.smallButton)
                            }
                        }
                        
                        Spacer()
                        

                    }
                    
                    // Thread content
                    Text(thread.content)
                        .font(.subheadline)
                        .foregroundColor(Constants.Colors.textColor)
                        .multilineTextAlignment(.leading)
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
                        
                        // Comment button
                        Button(action: {
                            onCommentTapped?()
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
        BoardCommentListCellView(thread: BoardViewPreviewData.sampleComments[0], isAuthor: false)
            .previewLayout(.sizeThatFits)
            .padding()
    }
}
