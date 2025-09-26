//
//  DataChip.swift
//  Groobean
//
//  Created by kaeun on 9/26/25.
//

import SwiftUI
import SwiftUICore

// MARK: - 날짜 칩 (요일 + 월.일)
struct DateChip: View {
    let date: Date
    let isSelected: Bool
    
    var body: some View {
        VStack(spacing: 6) {
            // 한국어: 요일 (예: 수, 목)
            Text(date.weekdayKOR)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Constants.Colors.primaryColor)
            
            // 한국어: 월.일 (예: 08.29)
            Text(date.MMdd)
                .font(.system(size: 18, weight: .semibold))
                .padding(.vertical, 8)
                .padding(.horizontal, 14)
                .background(
                    Capsule()
                        .fill(isSelected ? Constants.Colors.primaryColor : Color.clear)
                )
                .foregroundStyle(
                    Color(isSelected ? Constants.Colors.textColor : Constants.Colors.primaryColor)
                )
                .overlay(
                    Capsule()
                        .stroke( Constants.Colors.primaryColor)
                )
        }
        .padding(.vertical)
    }
}

// 미리보기 (선택/비선택 비교용)
#if DEBUG
struct DateChip_Previews: PreviewProvider {
    static var previews: some View {
        HStack(spacing: 16) {
            DateChip(date: Date(), isSelected: false)
            DateChip(date: Date(), isSelected: true)
        }
        .padding()
        .previewLayout(.sizeThatFits)
    }
}
#endif
