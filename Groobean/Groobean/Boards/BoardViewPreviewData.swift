//
//  BoardViewPreviewData.swift
//  Groobean
//
//  Created by 문주성 on 8/7/25.
//

import Foundation

// MARK: - Preview Data Models
struct BoardViewPreviewData {
    
    // MARK: - Sample Users
    static let sampleUsers: [UserModel] = [
        UserModel(
            id: "user1",
            email: "david@example.com",
            username: "문주성",
            profileImageUrl: nil,
            bio: "iOS 개발자입니다.",
            link: nil,
            isPrivateProfile: false,
            isFollowedByAuthUser: false
        ),
        UserModel(
            id: "user2",
            email: "eze@example.com",
            username: "EZE",
            profileImageUrl: nil,
            bio: "안녕하세요!",
            link: nil,
            isPrivateProfile: false,
            isFollowedByAuthUser: false
        ),
        UserModel(
            id: "user3",
            email: "iii@example.com",
            username: "iiiiiiiiiiiiiiiiiii",
            profileImageUrl: nil,
            bio: "열심히 공부중입니다.",
            link: nil,
            isPrivateProfile: false,
            isFollowedByAuthUser: false
        ),
        UserModel(
            id: "user4",
            email: "day@example.com",
            username: "한다영",
            profileImageUrl: nil,
            bio: "안녕하세요.",
            link: nil,
            isPrivateProfile: false,
            isFollowedByAuthUser: false
        ),
        UserModel(
            id: "currentUser",
            email: "me@example.com",
            username: "나",
            profileImageUrl: nil,
            bio: "현재 사용자입니다.",
            link: nil,
            isPrivateProfile: false,
            isFollowedByAuthUser: false
        )
    ]
    
    // MARK: - Sample GrooBean Posts
    static let sampleGrooBeanPosts: [PostModel] = [
        PostModel(
            postID: "post1",
            ownerUid: "user1",
            title: "오늘 날씨가 정말 좋네요! 산책하기 딱 좋은 날씨입니다.",
            caption: "아침에 일어나서 창밖을 보니 하늘이 맑고 햇살이 따뜻하게 비치고 있어요. 이런 날은 집에만 있기에는 너무 아까운 것 같아서 산책을 나가기로 했습니다.\n\n공원에 가서 새소리도 듣고, 꽃향기도 맡으며 천천히 걸었어요. 특히 벚꽃이 아직 남아있어서 정말 예뻤습니다.\n\n산책하면서 마음도 정리되고, 새로운 아이디어도 떠올랐어요. 가끔은 이런 여유로운 시간이 정말 필요하다는 걸 다시 한번 느꼈습니다.\n\n여러분도 좋은 날씨에 나가서 산책해보세요! 분명 좋은 시간이 될 거예요. 🌸",
            timestamp: Calendar.current.date(byAdding: .hour, value: -2, to: Date()) ?? Date(),
            likes: 15,
            isLikedByAuthUser: true,
            likedByUsers: ["currentUser", "user2", "user3"],
            user: sampleUsers[0],
            commentCount: 6
        ),
        PostModel(
            postID: "post2",
            ownerUid: "user2",
            title: "새로운 프로젝트를 시작했습니다. 기대가 됩니다!",
            caption: "이번 프로젝트는 모바일 앱 개발인데, 사용자 경험을 중점적으로 고려해서 디자인했습니다. 특히 접근성과 사용 편의성을 최우선으로 생각했어요.\n\n기획 단계에서부터 많은 시간을 투자했고, 사용자 리서치도 진행했습니다. 실제 사용자들의 피드백을 바탕으로 기능을 개선해나갈 예정이에요.\n\n개발 팀원들과 함께 열심히 작업하고 있고, 서로의 아이디어를 공유하며 더 좋은 결과물을 만들어가고 있어요. 팀워크가 정말 중요하다는 걸 다시 한번 느끼고 있습니다.\n\n곧 베타 테스트를 시작할 예정이고, 많은 분들의 관심과 피드백을 기대하고 있어요. 성공적인 런칭을 위해 최선을 다하겠습니다! 💪",
            timestamp: Calendar.current.date(byAdding: .hour, value: -4, to: Date()) ?? Date(),
            likes: 8,
            isLikedByAuthUser: false,
            likedByUsers: ["user1", "user3"],
            user: sampleUsers[1],
            commentCount: 3
        ),
        PostModel(
            postID: "post3",
            ownerUid: "user3",
            title: "코딩 공부 중입니다. SwiftUI가 정말 재미있어요!",
            caption: "최근에 SwiftUI를 공부하기 시작했는데, 정말 직관적이고 배우기 쉬워서 놀랐어요. UIKit과는 다른 접근 방식이지만, 한번 익숙해지니 훨씬 빠르게 개발할 수 있더라고요.\n\n특히 선언형 UI가 정말 마음에 들어요. 코드만 봐도 UI가 어떻게 생겼는지 바로 알 수 있고, 상태 관리도 훨씬 간단해졌어요. @State, @Binding 같은 프로퍼티 래퍼들도 정말 유용하구요.\n\n지금은 간단한 앱부터 만들어보면서 실습하고 있어요. 토이 프로젝트를 몇 개 만들어보니 실력이 확실히 늘어나는 걸 느낄 수 있어요.\n\n다들 어떤 기술 스택을 공부하고 계신가요? 함께 공부하면서 정보도 공유해요! 📱💻",
            timestamp: Calendar.current.date(byAdding: .hour, value: -6, to: Date()) ?? Date(),
            likes: 12,
            isLikedByAuthUser: true,
            likedByUsers: ["currentUser", "user1", "user2"],
            user: sampleUsers[2],
            commentCount: 8
        )
    ]
    
    // MARK: - Sample Comments for Post 1 (6개 댓글)
    static let post1Comments: [CommentModel] = [
        CommentModel(
            commentID: "comment1_1",
            postID: "post1",
            ownerUid: "user2",
            content: "정말 좋은 날씨네요! 저도 산책하고 싶어요.\n\n특히 오늘 같은 날은 공원에 가서 새소리도 듣고, 꽃향기도 맡으며 천천히 걸으면 정말 좋을 것 같아요.\n\n산책하면서 마음도 정리되고, 새로운 아이디어도 떠올랐어요. 가끔은 이런 여유로운 시간이 정말 필요하다는 걸 다시 한번 느꼈습니다.",
            timestamp: Calendar.current.date(byAdding: .minute, value: -5, to: Date()) ?? Date(),
            likes: 3,
            isLikedByAuthUser: false,
            likedByUsers: ["user1", "user3"],
            user: sampleUsers[1]
        ),
        CommentModel(
            commentID: "comment1_2",
            postID: "post1",
            ownerUid: "user1",
            content: "감사합니다! 🌸",
            timestamp: Calendar.current.date(byAdding: .minute, value: -8, to: Date()) ?? Date(),
            likes: 4,
            isLikedByAuthUser: true,
            likedByUsers: ["currentUser", "user2", "user3"],
            user: sampleUsers[0]
        ),
        CommentModel(
            commentID: "comment1_3",
            postID: "post1",
            ownerUid: "user3",
            content: "저도 오늘 아침에 일찍 일어나서 공원에 갔는데, 정말 상쾌했어요!\n\n특히 아침 햇살이 따뜻하게 비치면서 새소리도 들리고, 꽃향기도 맡을 수 있어서 정말 좋았습니다.\n\n이런 날은 정말 집에만 있기에는 아까워요. 다들 나가서 산책해보세요!",
            timestamp: Calendar.current.date(byAdding: .minute, value: -10, to: Date()) ?? Date(),
            likes: 2,
            isLikedByAuthUser: true,
            likedByUsers: ["currentUser", "user1"],
            user: sampleUsers[2]
        ),
        CommentModel(
            commentID: "comment1_4",
            postID: "post1",
            ownerUid: "user4",
            content: "저도 산책하고 싶어요! 😊",
            timestamp: Calendar.current.date(byAdding: .minute, value: -15, to: Date()) ?? Date(),
            likes: 1,
            isLikedByAuthUser: false,
            likedByUsers: ["user1"],
            user: sampleUsers[3]
        ),
        CommentModel(
            commentID: "comment1_5",
            postID: "post1",
            ownerUid: "currentUser",
            content: "벚꽃이 아직 남아있다니 정말 예쁠 것 같아요! 사진도 많이 찍어주세요 📸",
            timestamp: Calendar.current.date(byAdding: .minute, value: -20, to: Date()) ?? Date(),
            likes: 4,
            isLikedByAuthUser: false,
            likedByUsers: ["user1", "user2", "user3"],
            user: sampleUsers[4]
        ),
        CommentModel(
            commentID: "comment1_6",
            postID: "post1",
            ownerUid: "user1",
            content: "다들 산책하러 가세요! 오늘 같은 날은 정말 집에만 있기에는 너무 아까워요.\n\n공원에 가서 새소리도 듣고, 꽃향기도 맡으며 천천히 걸으면 정말 좋을 것 같아요.",
            timestamp: Calendar.current.date(byAdding: .minute, value: -25, to: Date()) ?? Date(),
            likes: 6,
            isLikedByAuthUser: true,
            likedByUsers: ["currentUser", "user2", "user3", "user4"],
            user: sampleUsers[0]
        )
    ]
    
    // MARK: - Sample Comments for Post 2 (20개 댓글)
    static let post2Comments: [CommentModel] = [
        CommentModel(
            commentID: "comment2_1",
            postID: "post2",
            ownerUid: "user1",
            content: "새로운 프로젝트 화이팅!\n\n모바일 앱 개발이라니 정말 기대가 됩니다. 특히 사용자 경험을 중점적으로 고려했다니 더욱 기대가 되네요.\n\n접근성과 사용 편의성을 최우선으로 생각했다는 점이 정말 좋아요. 요즘은 이런 부분들이 정말 중요하거든요.\n\n성공적인 런칭을 기대하고 있을게요! 💪",
            timestamp: Calendar.current.date(byAdding: .minute, value: -5, to: Date()) ?? Date(),
            likes: 8,
            isLikedByAuthUser: true,
            likedByUsers: ["currentUser", "user3", "user4"],
            user: sampleUsers[0]
        ),
        CommentModel(
            commentID: "comment2_2",
            postID: "post2",
            ownerUid: "user3",
            content: "어떤 프로젝트인가요? 구체적으로 어떤 기능을 가진 앱인지 궁금해요.\n\n사용자 리서치도 진행하셨다고 하니 정말 체계적으로 접근하시는 것 같아요.\n\n베타 테스트도 곧 시작한다고 하셨는데, 참여할 수 있는 방법이 있을까요?",
            timestamp: Calendar.current.date(byAdding: .minute, value: -10, to: Date()) ?? Date(),
            likes: 5,
            isLikedByAuthUser: false,
            likedByUsers: ["user1", "user2"],
            user: sampleUsers[2]
        ),
        CommentModel(
            commentID: "comment2_3",
            postID: "post2",
            ownerUid: "currentUser",
            content: "기대가 됩니다! 🚀",
            timestamp: Calendar.current.date(byAdding: .minute, value: -15, to: Date()) ?? Date(),
            likes: 3,
            isLikedByAuthUser: false,
            likedByUsers: ["user1", "user2"],
            user: sampleUsers[4]
        ),
        CommentModel(
            commentID: "comment2_4",
            postID: "post2",
            ownerUid: "user4",
            content: "성공하길 바라요! 💪",
            timestamp: Calendar.current.date(byAdding: .minute, value: -20, to: Date()) ?? Date(),
            likes: 4,
            isLikedByAuthUser: false,
            likedByUsers: ["user1", "user2", "user3"],
            user: sampleUsers[3]
        ),
        CommentModel(
            commentID: "comment2_5",
            postID: "post2",
            ownerUid: "user2",
            content: "감사합니다! 정말 많은 분들이 응원해주셔서 감사해요.\n\n특히 사용자 분들의 피드백을 바탕으로 기능을 개선해나갈 예정이니, 많은 관심과 피드백 부탁드려요.\n\n성공적인 런칭을 위해 최선을 다하겠습니다! 💪",
            timestamp: Calendar.current.date(byAdding: .minute, value: -25, to: Date()) ?? Date(),
            likes: 7,
            isLikedByAuthUser: false,
            likedByUsers: ["user1", "user3", "user4", "currentUser"],
            user: sampleUsers[1]
        ),
        CommentModel(
            commentID: "comment2_6",
            postID: "post2",
            ownerUid: "user1",
            content: "언제 발표하나요? 베타 테스트 참여 방법도 알려주세요!",
            timestamp: Calendar.current.date(byAdding: .minute, value: -30, to: Date()) ?? Date(),
            likes: 2,
            isLikedByAuthUser: false,
            likedByUsers: ["user2"],
            user: sampleUsers[0]
        ),
        CommentModel(
            commentID: "comment2_7",
            postID: "post2",
            ownerUid: "user3",
            content: "특히 접근성과 사용 편의성을 최우선으로 생각했다는 점이 정말 좋아요.\n\n요즘은 이런 부분들이 정말 중요한 것 같아요. 사용자가 얼마나 편리하게 사용할 수 있는지가 핵심이니까요.\n\n성공적인 런칭을 기대하고 있을게요! 🚀",
            timestamp: Calendar.current.date(byAdding: .minute, value: -35, to: Date()) ?? Date(),
            likes: 3,
            isLikedByAuthUser: true,
            likedByUsers: ["currentUser", "user1"],
            user: sampleUsers[2]
        ),
        CommentModel(
            commentID: "comment2_8",
            postID: "post2",
            ownerUid: "user4",
            content: "화이팅! 💪",
            timestamp: Calendar.current.date(byAdding: .minute, value: -40, to: Date()) ?? Date(),
            likes: 1,
            isLikedByAuthUser: false,
            likedByUsers: ["user2"],
            user: sampleUsers[3]
        ),
        CommentModel(
            commentID: "comment2_9",
            postID: "post2",
            ownerUid: "currentUser",
            content: "팀워크가 정말 중요하다는 말씀이 정말 맞아요. 혼자서는 할 수 없는 일들이 많으니까요.\n\n서로의 아이디어를 공유하며 더 좋은 결과물을 만들어간다니 정말 좋은 팀인 것 같아요.",
            timestamp: Calendar.current.date(byAdding: .minute, value: -45, to: Date()) ?? Date(),
            likes: 2,
            isLikedByAuthUser: false,
            likedByUsers: ["user2", "user3"],
            user: sampleUsers[4]
        ),
        CommentModel(
            commentID: "comment2_10",
            postID: "post2",
            ownerUid: "user1",
            content: "사용자 경험을 중점적으로 고려했다는 점이 정말 인상적이에요.\n\n요즘은 기능보다도 사용자가 얼마나 편리하게 사용할 수 있는지가 중요한 것 같아요.",
            timestamp: Calendar.current.date(byAdding: .minute, value: -50, to: Date()) ?? Date(),
            likes: 4,
            isLikedByAuthUser: false,
            likedByUsers: ["user2", "user3", "user4"],
            user: sampleUsers[0]
        ),
        CommentModel(
            commentID: "comment2_11",
            postID: "post2",
            ownerUid: "user3",
            content: "기대가 됩니다! 🚀",
            timestamp: Calendar.current.date(byAdding: .minute, value: -55, to: Date()) ?? Date(),
            likes: 3,
            isLikedByAuthUser: false,
            likedByUsers: ["user1", "user2"],
            user: sampleUsers[2]
        ),
        CommentModel(
            commentID: "comment2_12",
            postID: "post2",
            ownerUid: "user4",
            content: "화이팅! 💪",
            timestamp: Calendar.current.date(byAdding: .minute, value: -60, to: Date()) ?? Date(),
            likes: 2,
            isLikedByAuthUser: false,
            likedByUsers: ["user2"],
            user: sampleUsers[3]
        ),
        CommentModel(
            commentID: "comment2_13",
            postID: "post2",
            ownerUid: "currentUser",
            content: "응원합니다! 🚀",
            timestamp: Calendar.current.date(byAdding: .minute, value: -65, to: Date()) ?? Date(),
            likes: 1,
            isLikedByAuthUser: false,
            likedByUsers: ["user2"],
            user: sampleUsers[4]
        ),
        CommentModel(
            commentID: "comment2_14",
            postID: "post2",
            ownerUid: "user1",
            content: "성공하길 바라요! 💪",
            timestamp: Calendar.current.date(byAdding: .minute, value: -70, to: Date()) ?? Date(),
            likes: 3,
            isLikedByAuthUser: false,
            likedByUsers: ["user2", "user3"],
            user: sampleUsers[0]
        ),
        CommentModel(
            commentID: "comment2_15",
            postID: "post2",
            ownerUid: "user3",
            content: "기대가 됩니다! 🚀",
            timestamp: Calendar.current.date(byAdding: .minute, value: -75, to: Date()) ?? Date(),
            likes: 2,
            isLikedByAuthUser: false,
            likedByUsers: ["user1"],
            user: sampleUsers[2]
        ),
        CommentModel(
            commentID: "comment2_16",
            postID: "post2",
            ownerUid: "user4",
            content: "화이팅! 💪",
            timestamp: Calendar.current.date(byAdding: .minute, value: -80, to: Date()) ?? Date(),
            likes: 1,
            isLikedByAuthUser: false,
            likedByUsers: ["user2"],
            user: sampleUsers[3]
        ),
        CommentModel(
            commentID: "comment2_17",
            postID: "post2",
            ownerUid: "currentUser",
            content: "응원합니다! 🚀",
            timestamp: Calendar.current.date(byAdding: .minute, value: -85, to: Date()) ?? Date(),
            likes: 2,
            isLikedByAuthUser: false,
            likedByUsers: ["user2", "user3"],
            user: sampleUsers[4]
        ),
        CommentModel(
            commentID: "comment2_18",
            postID: "post2",
            ownerUid: "user1",
            content: "성공하길 바라요! 💪",
            timestamp: Calendar.current.date(byAdding: .minute, value: -90, to: Date()) ?? Date(),
            likes: 3,
            isLikedByAuthUser: false,
            likedByUsers: ["user2", "user3", "user4"],
            user: sampleUsers[0]
        ),
        CommentModel(
            commentID: "comment2_19",
            postID: "post2",
            ownerUid: "user3",
            content: "기대가 됩니다! 🚀",
            timestamp: Calendar.current.date(byAdding: .minute, value: -95, to: Date()) ?? Date(),
            likes: 2,
            isLikedByAuthUser: false,
            likedByUsers: ["user1", "user2"],
            user: sampleUsers[2]
        ),
        CommentModel(
            commentID: "comment2_20",
            postID: "post2",
            ownerUid: "user4",
            content: "화이팅! 💪",
            timestamp: Calendar.current.date(byAdding: .minute, value: -100, to: Date()) ?? Date(),
            likes: 1,
            isLikedByAuthUser: false,
            likedByUsers: ["user2"],
            user: sampleUsers[3]
        )
    ]
    
    // MARK: - Sample Comments for Post 3 (8개 댓글)
    static let post3Comments: [CommentModel] = [
        CommentModel(
            commentID: "comment3_1",
            postID: "post3",
            ownerUid: "user1",
            content: "SwiftUI 정말 재미있죠!\n\n특히 선언형 UI가 정말 마음에 들어요. 코드만 봐도 UI가 어떻게 생겼는지 바로 알 수 있고, 상태 관리도 훨씬 간단해졌어요.\n\n@State, @Binding 같은 프로퍼티 래퍼들도 정말 유용하구요. UIKit과는 다른 접근 방식이지만, 한번 익숙해지니 훨씬 빠르게 개발할 수 있더라고요.\n\n지금은 간단한 앱부터 만들어보면서 실습하고 있어요. 토이 프로젝트를 몇 개 만들어보니 실력이 확실히 늘어나는 걸 느낄 수 있어요.",
            timestamp: Calendar.current.date(byAdding: .minute, value: -5, to: Date()) ?? Date(),
            likes: 6,
            isLikedByAuthUser: true,
            likedByUsers: ["currentUser", "user2", "user3"],
            user: sampleUsers[0]
        ),
        CommentModel(
            commentID: "comment3_2",
            postID: "post3",
            ownerUid: "user2",
            content: "저도 SwiftUI 공부 중입니다! 💻",
            timestamp: Calendar.current.date(byAdding: .minute, value: -10, to: Date()) ?? Date(),
            likes: 4,
            isLikedByAuthUser: false,
            likedByUsers: ["user1", "user3"],
            user: sampleUsers[1]
        ),
        CommentModel(
            commentID: "comment3_3",
            postID: "post3",
            ownerUid: "currentUser",
            content: "어떤 강의를 보고 계신가요? 추천해주세요!",
            timestamp: Calendar.current.date(byAdding: .minute, value: -15, to: Date()) ?? Date(),
            likes: 3,
            isLikedByAuthUser: false,
            likedByUsers: ["user1", "user2"],
            user: sampleUsers[4]
        ),
        CommentModel(
            commentID: "comment3_4",
            postID: "post3",
            ownerUid: "user4",
            content: "저도 코딩 공부 중입니다!\n\nSwiftUI를 공부하기 시작했는데, 정말 직관적이고 배우기 쉬워서 놀랐어요.\n\n특히 선언형 UI가 정말 마음에 들어요. 코드만 봐도 UI가 어떻게 생겼는지 바로 알 수 있고, 상태 관리도 훨씬 간단해졌어요.",
            timestamp: Calendar.current.date(byAdding: .minute, value: -20, to: Date()) ?? Date(),
            likes: 2,
            isLikedByAuthUser: false,
            likedByUsers: ["user1"],
            user: sampleUsers[3]
        ),
        CommentModel(
            commentID: "comment3_5",
            postID: "post3",
            ownerUid: "user3",
            content: "화이팅! 📱",
            timestamp: Calendar.current.date(byAdding: .minute, value: -25, to: Date()) ?? Date(),
            likes: 5,
            isLikedByAuthUser: true,
            likedByUsers: ["currentUser", "user1", "user2"],
            user: sampleUsers[2]
        ),
        CommentModel(
            commentID: "comment3_6",
            postID: "post3",
            ownerUid: "user1",
            content: "같이 공부해요! 🚀",
            timestamp: Calendar.current.date(byAdding: .minute, value: -30, to: Date()) ?? Date(),
            likes: 3,
            isLikedByAuthUser: false,
            likedByUsers: ["user2", "user3"],
            user: sampleUsers[0]
        ),
        CommentModel(
            commentID: "comment3_7",
            postID: "post3",
            ownerUid: "user2",
            content: "좋은 정보 감사합니다!\n\n@State, @Binding 같은 프로퍼티 래퍼들도 정말 유용하구요. UIKit과는 다른 접근 방식이지만, 한번 익숙해지니 훨씬 빠르게 개발할 수 있더라고요.",
            timestamp: Calendar.current.date(byAdding: .minute, value: -35, to: Date()) ?? Date(),
            likes: 2,
            isLikedByAuthUser: false,
            likedByUsers: ["user1"],
            user: sampleUsers[1]
        ),
        CommentModel(
            commentID: "comment3_8",
            postID: "post3",
            ownerUid: "currentUser",
            content: "화이팅! 💪",
            timestamp: Calendar.current.date(byAdding: .minute, value: -40, to: Date()) ?? Date(),
            likes: 4,
            isLikedByAuthUser: false,
            likedByUsers: ["user1", "user2", "user3"],
            user: sampleUsers[4]
        )
    ]
    
    // MARK: - Sample Comments (기본 댓글 - 이전 호환성용)
    static let sampleComments: [CommentModel] = post1Comments
    
    // MARK: - Preview Specific Data
    static let previewThread: PostModel = PostModel(
        postID: "preview123",
        ownerUid: "user123",
        title: "이것은 미리보기용 스레드입니다.",
        caption: "이것은 미리보기용 스레드입니다.",
        timestamp: Date(),
        likes: 5,
        isLikedByAuthUser: false,
        likedByUsers: ["user1", "user2"],
        user: UserModel(
            id: "user123",
            email: "preview@example.com",
            username: "preview_user",
            profileImageUrl: nil,
            bio: "미리보기용 사용자입니다.",
            link: nil,
            isPrivateProfile: false,
            isFollowedByAuthUser: false
        ),
        commentCount: 2
    )
    
    // MARK: - Helper Methods
    static func getRandomUser() -> UserModel {
        return sampleUsers.randomElement() ?? sampleUsers[0]
    }
    
    static func getRandomPost() -> PostModel {
        return sampleGrooBeanPosts.randomElement() ?? sampleGrooBeanPosts[0]
    }
    
    static func getRandomComment() -> CommentModel {
        return sampleComments.randomElement() ?? sampleComments[0]
    }
    
    // 게시물별 댓글 가져오기
    static func getCommentsForPost(postId: String) -> [CommentModel] {
        switch postId {
        case "post1":
            return post1Comments
        case "post2":
            return post2Comments
        case "post3":
            return post3Comments
        default:
            return post1Comments
        }
    }
    
    // 게시물 ID로 댓글 개수 가져오기
    static func getCommentCountForPost(postId: String) -> Int {
        return getCommentsForPost(postId: postId).count
    }
    
    static func createNewComment(text: String, postId: String, userId: String = "currentUser") -> CommentModel {
        return CommentModel(
            commentID: UUID().uuidString,
            postID: postId,
            ownerUid: userId,
            content: text,
            timestamp: Date(),
            likes: 0,
            isLikedByAuthUser: false,
            likedByUsers: [],
            user: sampleUsers.first { $0.id == userId } ?? sampleUsers[4] // currentUser
        )
    }
}

