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
