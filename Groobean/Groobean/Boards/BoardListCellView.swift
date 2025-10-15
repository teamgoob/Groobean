//
//  BoardListCellView.swift
//  Groobean
//
//  Created by 문주성 on 7/24/25.
//

import SwiftUI

// MARK: - 게시글 셀 뷰
struct BoardListCellView: View {
    let post: PostModel
    @ObservedObject var viewModel: BoardListViewModel

    var body: some View {
        VStack(alignment: .center, spacing: 4) {
            // 제목과 카테고리 아이콘, 시간
            HStack(alignment: .center, spacing: 8) {
                // 공지사항일 때만 아이콘 표시
                if post.category == "공지사항" {
                    Image(systemName: "megaphone.fill")
                        .font(.system(size: 10))
                        .foregroundColor(Constants.Colors.backgroundColor)
                        .padding(.horizontal, 4)
                        .padding(.vertical, 3)
                        .background(Constants.Colors.redColor)
                        .cornerRadius(4)
                }

                // 제목
                Text(post.title)
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(Constants.Colors.textColor)
                    .lineLimit(1)

                Spacer()

                // 시간
                Text(post.timestamp.timeAgoDisplay())
                    .font(.caption)
                    .foregroundColor(Constants.Colors.lightGrayColor)
            }
            .padding(.bottom, 4)

            // 하단: 좋아요, 댓글, 조회수
            HStack(alignment: .center) {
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

                    // 사진 첨부 표시
                    if let imageUrls = post.imageUrls, !imageUrls.isEmpty {
                        Image(systemName: "photo")
                            .foregroundColor(Constants.Colors.lightGrayColor)
                            .font(.caption)
                    }
                }

                Spacer()

                // 조회수
                Text("조회 \(max(0, post.viewCount))")
                    .font(.caption)
                    .foregroundColor(Constants.Colors.lightGrayColor)
            }
        }
        .padding(12)
        .background(Constants.Colors.backgroundColor)
        .overlay(RoundedRectangle(cornerRadius: Constants.CornerRadius.block).stroke(Constants.Colors.primaryColor, lineWidth: Constants.Sizes.borderLineWidth))
        .padding(.horizontal)
        .padding(.vertical, 5) // 셀 간의 간격
    }
}
