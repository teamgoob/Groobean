//
//  BoardListCellView.swift
//  Groobean
//
//  Created by 문주성 on 7/24/25.
//

import SwiftUI

struct BoardCommentListCellView: View {
    let thread: GrooBeanModel
    
    var onLikeTapped: (() -> Void)?
    var onCommentTapped: (() -> Void)?
    var onProfileImageTapped: (() -> AnyView)?
    
    var body: some View {
        
        VStack(spacing: 12) {
            HStack(alignment: .top, spacing: 12) {
                
                if let destination = onProfileImageTapped {
                    NavigationLink(destination: destination()) {
                        // Profile image and user details
                        CircularProfileImageView(profileImageUrl: thread.user?.profileImageUrl, size: .small)
                            .shadow(radius: 1)
                    }
                } else {
                    CircularProfileImageView(profileImageUrl: thread.user?.profileImageUrl, size: .small)
                        .shadow(radius: 1)
                }
                
                
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        // Username and timestamp
                        Text(thread.user?.username ?? "Unknown User")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundColor(.primary)
                        
                        Spacer()
                        
                        Text(thread.timestamp.timeAgoDisplay())
                            .font(.caption)
                            .foregroundColor(Color.gray)
                    }
                    
                    // Thread caption
                    Text(thread.caption)
                        .font(.subheadline)
                        .foregroundColor(.primary)
                        .lineLimit(4)
                        .multilineTextAlignment(.leading)
                        .padding(.bottom, 8)
                    
                    // Actions (like, comment, repost, share)
                    HStack(spacing: 20) {
                        Button(action: {
                            onLikeTapped?()
                        }) {
                            HStack {
                                Image(systemName: thread.isLikedByAuthUser ? "heart.fill" : "heart")
                                    .foregroundColor(.red)
                                    .font(.body)
                                
                                // Display number of likes
                                if thread.likes > 0 {
                                    Text("\(thread.likes)")
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                }
                            }
                        }
                        
                        // Comment button
                        Button(action: {
                            onCommentTapped?()
                        }) {
                            Image(systemName: "bubble.right")
                                .foregroundColor(.black)
                                .font(.body)
                        }
                        
                    }
                    .padding(.top, 8)
                    .foregroundColor(.primary)
                    .font(.system(size: 20))
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 8)
            .background(Color.white)
        }
        .padding(.vertical, 8)
    }
    
}



struct BoardListCellView_Previews: PreviewProvider {
    static var previews: some View {
        BoardCommentListCellView(thread: dev.thread)
            .previewLayout(.sizeThatFits)
            .padding()
    }
}
