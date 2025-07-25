//
//  BoardListView.swift
//  Groobean
//
//  Created by 문주성 on 7/23/25.
//

import SwiftUI

struct BoardCommentListView: View {
    @State private var comments: [GrooBeanModel] = []
    @State private var showingTextField = false
    @State private var commentText = ""
    
    init() {
        // 더미 댓글 데이터 생성
        self._comments = State(initialValue: [
            GrooBeanModel(
                GrooBeanID: "comment1",
                ownerUid: "user1", 
                caption: "요즘 날이 추우니까 따뜻하게 입고 오세요!",
                timestamp: Calendar.current.date(byAdding: .minute, value: -5, to: Date()) ?? Date(),
                likes: 5,
                isLikedByAuthUser: true,
                user: UserModel(
                    id: "user1",
                    fullname: "David",
                    email: "david@example.com",
                    username: "문주성",
                    profileImageUrl: nil,
                    isPrivateProfile: false,
                    isFollowedByAuthUser: false
                )
            ),
            GrooBeanModel(
                GrooBeanID: "comment2",
                ownerUid: "user2",
                caption: "강의 요약은 어디까지 하면 될까요?",
                timestamp: Calendar.current.date(byAdding: .minute, value: -10, to: Date()) ?? Date(),
                likes: 2,
                isLikedByAuthUser: false,
                user: UserModel(
                    id: "user2",
                    fullname: "EZE",
                    email: "eze@example.com", 
                    username: "EZE",
                    profileImageUrl: nil,
                    isPrivateProfile: false,
                    isFollowedByAuthUser: false
                )
            ),
            GrooBeanModel(
                GrooBeanID: "comment3",
                ownerUid: "user3",
                caption: "아마 22강까지 아닐까요?",
                timestamp: Calendar.current.date(byAdding: .minute, value: -15, to: Date()) ?? Date(),
                likes: 3,
                isLikedByAuthUser: false,
                user: UserModel(
                    id: "user3",
                    fullname: "iiiiiiiiiiiiiiiiiii",
                    email: "iii@example.com",
                    username: "iiiiiiiiiiiiiiiiiii",
                    profileImageUrl: nil,
                    isPrivateProfile: false,
                    isFollowedByAuthUser: false
                )
            ),
            GrooBeanModel(
                GrooBeanID: "comment4",
                ownerUid: "user4",
                caption: "iiiiiiiiiiiiiiiiiii 22강까지 부탁드려요!",
                timestamp: Calendar.current.date(byAdding: .minute, value: -20, to: Date()) ?? Date(),
                likes: 8,
                isLikedByAuthUser: false,
                user: UserModel(
                    id: "user4",
                    fullname: "David",
                    email: "david2@example.com",
                    username: "문주성",
                    profileImageUrl: nil,
                    isPrivateProfile: false,
                    isFollowedByAuthUser: false
                )
            )
        ])
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // 댓글 리스트
            LazyVStack(spacing: 0) {
                ForEach(comments) { comment in
                    BoardCommentListCellView(
                        thread: comment,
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
                            .foregroundColor(.gray)
                    }
                    
                    HStack {
                        TextField("댓글을 입력해주세요", text: $commentText)
                            .font(.body)
                        
                        if !commentText.isEmpty {
                            Button(action: {
                                addComment()
                            }) {
                                Image(systemName: "paperplane.fill")
                                    .font(.title3)
                                    .foregroundColor(.blue)
                            }
                        }
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Color(.systemGray6))
                    .cornerRadius(20)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Color(.systemBackground))
            }
        }
    }
    
    private func addComment() {
        guard !commentText.isEmpty else { return }
        
        let newComment = GrooBeanModel(
            GrooBeanID: UUID().uuidString,
            ownerUid: "currentUser", 
            caption: commentText,
            timestamp: Date(),
            likes: 0,
            isLikedByAuthUser: false,
            user: UserModel(
                id: "currentUser",
                fullname: "나",
                email: "me@example.com",
                username: "나",
                profileImageUrl: nil,
                isPrivateProfile: false,
                isFollowedByAuthUser: false
            )
        )
        
        comments.append(newComment)
        commentText = ""
        showingTextField = false
    }
}

#Preview {
    BoardCommentListView()
}
