//
//  ScheduleDescriptionEditorView.swift
//  Groobean
//
//  Created by kaeun on 8/22/25.
//

import SwiftUI

// ScheduleTitleView.swift
import SwiftUI

import SwiftUI

struct TitleInputSectionView: View {
    @Binding var title: String
    @Binding var isEditing: Bool
    
    var body: some View {
        VStack(alignment: .center, spacing: 8) {
            if isEditing {
                HStack {
                    TextField("제목을 입력하세요", text: $title, onCommit: {
                        isEditing = false
                    })
                    .multilineTextAlignment(.center)
                    .foregroundColor(Constants.Colors.textColor)
                    .font(.title2)
                    .fontWeight(.semibold)
                    .padding(8)
                    .background(Color.clear)
                    .cornerRadius(8)
                    
                }
            } else {
                ZStack(alignment: .center) {
                    HStack(alignment: .center, spacing: 4) {
                        Text(title.isEmpty ? "제목을 입력하세요" : title)
                            .foregroundColor(title.isEmpty ? Color.gray.opacity(0.5) : Constants.Colors.textColor)
                            .fontWeight(.semibold)
                            .padding(.vertical, 12)
                            .padding(.leading, 8)
                            .font(.title2)
                        Image(systemName: "pencil")
                            .font(.title2)
                            .foregroundColor(.gray)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .center)
                .onTapGesture {
                    isEditing = true
                }
            }
        }
        .padding(.vertical, 30) // 🔽 여기서 위아래 패딩 적용
        
    }
}

#Preview {
    //    ScheduleTitleView(formData: PendingScheduleFormData())
}
