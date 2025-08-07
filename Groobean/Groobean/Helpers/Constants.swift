//
//  Constants.swift
//  Groobean
//
//  Created by 최명수 on 7/22/25.
//

import SwiftUI

// MARK: - 프로젝트 상수 관리
public struct Constants {
    // MARK: - 색상
    struct Colors {
        // 앱 메인 색상
        static let primaryColor = Color("#B6F89A")
        // 앱 배경 색상
        static let backgroundColor = Color(.white)
        // 앱 텍스트 색상
        static let textColor = Color("#333333")
        // 앱 tint 색상
        static let tintColor = Color("#333333")
        // 연회색
        static let lightGrayColor = Color("#777777")
        // 빨간색
        static let redColor = Color("#FF6666")
        
        private init() {}
    }
    
    // MARK: - 이미지
    struct Images {
        // 콩돌이 이미지
        static let mainImage = Image("kongdol")
        
        private init() {}
    }
    
    // MARK: - 글꼴
    struct Fonts {
        
        private init() {}
    }
    
    // MARK: - 크기
    struct Sizes {
        // 외곽선 두께
        static let borderLineWidth: CGFloat = 2
        
        private init() {}
    }
    
    // MARK: - 여백
    struct Spacing {
        
        private init() {}
    }
    
    // MARK: - 곡률
    struct CornerRadius {
        // 텍스트필드 곡률
        static let textField: CGFloat = 10
        // 박스 형태 블럭 곡률
        static let block: CGFloat = 17
        // 박스 내 작은 버튼 곡률
        static let smallButton: CGFloat = 5
        // 좌우로 긴 버튼 곡률
        static let longButton: CGFloat = 15
        
        private init() {}
    }
    
    // MARK: - 아이콘
    struct Icons {
        // 뒤로 가기 버튼 등 일괄적으로 관리할 아이콘 이미지 저장
        
        private init() {}
    }
    
    private init() {}
    
    // MARK: - 커스텀 Shape
    struct RoundedCornerShape: Shape {
        // 원하는 모서리만 raidus 적용
        var radius: CGFloat = 30
        var corners: UIRectCorner = .allCorners
        
        func path(in rect: CGRect) -> Path {
            let path = UIBezierPath(
                roundedRect: rect,
                byRoundingCorners: corners,
                cornerRadii: CGSize(width: radius, height: radius)
            )
            return Path(path.cgPath)
        }
    }

}
