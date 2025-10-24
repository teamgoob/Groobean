//
//  ConfirmTypeView.swift
//  Groobean
//
//  Created by kaeun on 10/17/25.
//

import SwiftUI

// MARK: - 일정 성격 아이콘 정의 (이 파일에서 사용되는 최소 정의)
enum ScheduleIcon: String, CaseIterable, Identifiable, Codable {
    case book
    case cafe
    case gym
    case video
    case fire
    
    var id: String { rawValue }
    
    // 기본 이미지 이름 (선택 전)
    var imageName: String {
        switch self {
        case .book:    return "book"
        case .cafe:    return "cafe"
        case .gym:     return "gym"
        case .video: return "video"
        case .fire:    return "fire"
        }
    }
    
    // 선택 상태 이미지 이름 (에셋 네이밍: *_selected)
    var selectedAssetName: String {
        return "\(imageName)_selected"
    }

    // 표시용 이름
    var displayName: String {
        switch self {
        case .book:  return "공부"
        case .cafe:  return "카페"
        case .gym:   return "운동"
        case .video: return "비대면"
        case .fire:  return "중요"
        }
    }
}

// ScheduleIcon을 에셋 기반으로 바로 사용할 수 있도록 확장
extension ScheduleIcon {
    /// 리스트/카드에서 사용할 기본 에셋 이름
    var assetNameForDisplay: String {
        // 선택 상태가 아니면 기본 에셋을 사용
        return imageName
    }
    
    /// 선택 상태 에셋 이름(필요 시 사용)
    var assetNameSelected: String {
        return selectedAssetName
    }
    
    /// SwiftUI Image 바로 사용용(기본 표시)
    var image: Image {
        Image(assetNameForDisplay)
    }
    
    /// SwiftUI Image (선택 상태 강조용)
    var selectedImage: Image {
        Image(assetNameSelected)
    }
}

// MARK: - 일정 성격 아이콘 선택 뷰 (공용 컴포넌트)
// 에셋 이미지 기반으로 아이콘을 표시하며,
// 선택된 항목만 *_selected 에셋으로 표시하는 재사용 가능한 컴포넌트입니다.
struct ConfirmTypeView: View {
    // 외부에서 선택 상태를 주입받음 (MVVM 패턴에서 ViewModel 상태 바인딩용)
    @Binding var selectedIcon: ScheduleIcon?
    
    // 디자인 상수
    private let corner: CGFloat = 8
    private let iconSize: CGFloat = 40
    
    var body: some View {
        // 에셋 아이콘을 가로 스크롤로 나열, 선택 시 *_selected 에셋으로 강조
        ScrollView(.horizontal, showsIndicators: false) {
            HStack {
                ForEach(ScheduleIcon.allCases) { icon in
                    // 아이콘 이름(상단) + 아이콘(하단)을 세로로 배치하여 항상 라벨을 표시
                    VStack(spacing: 6) {
                        // 아이콘 이름 라벨 — 선택/비선택과 관계없이 항상 표시
                        Text(icon.displayName)
                            .font(.caption)
                            .foregroundColor(Constants.Colors.textColor)
                            .frame(maxWidth: .infinity)
                            .multilineTextAlignment(.center)
                        
                        // 에셋 아이콘 — 선택 시 *_selected 에셋으로 표시
                        Image(selectedIcon == icon ? icon.selectedAssetName : icon.imageName)
                            .resizable()
                            .scaledToFit()
                            .frame(width: iconSize, height: iconSize)
                    }
                    .frame(minWidth: 56) // 항목 폭을 최소로 고정하여 라벨 줄바꿈/정렬 안정화
                    .contentShape(Rectangle()) // 전체 영역 탭 가능
                    .onTapGesture {
                        //  같은 아이콘을 다시 탭하면 선택 해제(nil), 아니면 새로 선택
                        if selectedIcon == icon {
                            selectedIcon = nil
                        } else {
                            selectedIcon = icon
                        }
                    }
                    .animation(.easeOut(duration: 0.15), value: selectedIcon)
                    .accessibilityLabel(Text(icon.displayName))
                }
            }
            .frame(maxWidth: .infinity, alignment: .center)
            .padding(.horizontal, 30)
            .padding(.vertical, 6)
        }
    }
}


//#Preview {
//    ConfirmTypeView(selectedIcon: .constant(.book))
//}
