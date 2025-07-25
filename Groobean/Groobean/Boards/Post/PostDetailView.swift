//
//  PostDetailView.swift
//  Groobean
//
//  Created by 문주성 on 7/24/25.
//

import SwiftUI

struct PostDetailView: View {
    @State private var post: GrooBeanModel
    @State private var isLiked: Bool = false
    @State private var likeCount: Int = 3
    
    init(post: GrooBeanModel? = nil) {
        // 기본값으로 더미 데이터 사용
        self._post = State(initialValue: post ?? GrooBeanModel(
            GrooBeanID: "post123", 
            ownerUid: "user123", 
            caption: "스터디 공지입니다\n\n안녕하세요\n다음 모임 일정 \n확인 부탁드립니다\n\n각자 노트북 꼭 챙겨와주세요!", 
            timestamp: Date(),
            likes: 3, 
            isLikedByAuthUser: false,
            user: UserModel(
                id: "david123",
                fullname: "David",
                email: "david@example.com", 
                username: "문주성",
                profileImageUrl: nil,
                isPrivateProfile: false,
                isFollowedByAuthUser: false
            )
        ))
        self._isLiked = State(initialValue: post?.isLikedByAuthUser ?? false)
        self._likeCount = State(initialValue: post?.likes ?? 3)
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                // 뒤로가기 버튼과 더보기 버튼
                HStack {
                    Button(action: {
                        // 뒤로가기 액션
                    }) {
                        Image(systemName: "chevron.left")
                            .font(.title2)
                            .foregroundColor(.primary)
                    }
                    
                    Spacer()
                    
                    Button(action: {
                        // 더보기 액션
                    }) {
                        Image(systemName: "ellipsis")
                            .font(.title2)
                            .foregroundColor(.primary)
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
                            Text(post.user?.fullname ?? "Unknown User")
                                .font(.headline)
                                .fontWeight(.bold)
                            
                            Text("(\(post.user?.username ?? ""))")
                                .font(.headline)
                                .foregroundColor(.secondary)
                        }
                        
                        HStack {
                            Text("2025년 7월 4일 (금) 오전 8:23")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            
                            Text("조회 23")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    Spacer()
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 16)
                
                // 본문 내용
                VStack(alignment: .leading, spacing: 16) {
                    Text(post.caption)
                        .font(.body)
                        .lineSpacing(4)
                        .padding(.horizontal, 16)
                    
                    // 좋아요 버튼
                    HStack {
                        Button(action: {
                            isLiked.toggle()
                            likeCount += isLiked ? 1 : -1
                        }) {
                            HStack(spacing: 8) {
                                Image(systemName: isLiked ? "heart.fill" : "heart")
                                    .foregroundColor(isLiked ? .red : .primary)
                                    .font(.title3)
                                
                                Text("\(likeCount)")
                                    .font(.body)
                                    .foregroundColor(.primary)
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
                BoardCommentListView()
                    .padding(.horizontal, 16)
            }
        }
        .navigationBarHidden(true)
    }
}

#Preview {
    PostDetailView()
}
