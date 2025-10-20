//
//  ScheduleDescriptionSectionView.swift
//  Groobean
//
//  Created by kaeun on 8/22/25.
//

import SwiftUI

struct ScheduleDescriptionSectionView: View {
    @Binding var description: String

    var body: some View {
        VStack {
            Text("일정 소개")
                .foregroundColor(Constants.Colors.textColor)

            ZStack(alignment: .topLeading) {
                if description.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    Text("내용을 입력하세요")
                        .foregroundColor(.gray)
                        .padding(.top, 18)
                        .padding(.leading, 16)
                        .zIndex(1)
                }

                TextEditor(text: $description)
                    .padding(12)
                    .frame(minHeight: 150)
                    .zIndex(0)
            }
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.white)
                    .shadow(color: Color("#333333").opacity(0.25),
                            radius: 4,
                            x: 2,
                            y: 2)
            )
            .padding(.horizontal, 30)
        }
        .padding(.top)
    }
}

#Preview {
    ScheduleDescriptionSectionView(description: .constant("예시 일정 내용입니다."))
}
