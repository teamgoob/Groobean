//
//  ScheduleDescriptionEditorView.swift
//  Groobean
//
//  Created by kaeun on 8/22/25.
//

import SwiftUI


// ScheduleTitleView.swift

struct TitleInputSectionView: View {
    @Binding var title: String
    @State private var isEditing: Bool = false //  내부에서만 쓰는 편집 상태. 기본값을 제공해 상위에서 인자를 받을 필요가 없음
    
    @FocusState private var isTitleFocused: Bool
    
    var body: some View {
        VStack(alignment: .center, spacing: 8) {
            if isEditing {
                HStack {
                    TextField("", text: $title, onCommit: {
                        isEditing = false
                    })
                    .multilineTextAlignment(.center)
                    .foregroundColor(Constants.Colors.textColor)
                    .font(.title2)
                    .fontWeight(.semibold)
                    .padding(8)
                    .background(Color.clear)
                    .cornerRadius(8)
                    
                    .focused($isTitleFocused)
                    .submitLabel(.return)
                    .onSubmit {
                        isEditing = false
                        isTitleFocused = false
                    }
                    .onAppear {
                        // 상태 전환 직후 한 텀 뒤에 포커스를 주어 키보드가 확실히 뜨도록 처리
                        DispatchQueue.main.async {
                            isTitleFocused = true
                        }
                    }
                    
                }
            } else {
                ZStack {
                    let displayTitle = title.isEmpty ? "제목을 입력하세요" : title
                    let displayColor = title.isEmpty ? Color.gray.opacity(0.5) : Constants.Colors.textColor

                    // 가운데에 제목 텍스트만 배치
                    Text(displayTitle)
                        .foregroundColor(displayColor)
                        .fontWeight(.semibold)
                        .font(.title2)
                        .multilineTextAlignment(.center)
                        .lineLimit(1)
                        .truncationMode(.tail)
                        .frame(maxWidth: .infinity, alignment: .center)
                }
                .frame(maxWidth: .infinity)
                // 프레임의 가장 오른쪽에 아이콘 고정
                .overlay(
                    Image(systemName: "pencil")
                        .font(.title2)
                        .foregroundColor(.gray)
                        .padding(.trailing, 30)
                        .allowsHitTesting(false),
                    alignment: .trailing
                )
                .onTapGesture {
                    isEditing = true
                }
            }
        }
        .padding(.vertical, 30) // 여기서 위아래 패딩 적용
        
    }
}

#Preview {
    TitleInputSectionView(title: .constant("")) // isEditing은 내부 @State로 관리하므로 인자 없이 사용
}
