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
        
        private init() {}
    }
    
    // MARK: - 글꼴
    struct Fonts {
        
        private init() {}
    }
    
    // MARK: - 크기
    struct Sizes {
        
        private init() {}
    }
    
    // MARK: - 여백
    struct Spacing {
        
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
