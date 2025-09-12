//
//  GroupSelectingMenuView.swift
//  Groobean
//
//  Created by 최명수 on 2025/9/12.
//

import SwiftUI

// MARK: - 그룹 선택 메뉴 뷰 빌더
// 원하는 뷰에 그룹 선택 메뉴 버튼을 추가하고, 버튼 선택 시 그룹 선택 메뉴 표시
struct GroupSelectingMenuView<Content: View>: View {
    @State private var showMenu = false
    let content: Content
    
    init(@ViewBuilder at content: () -> Content) {
        self.content = content()
    }
    
    var body: some View {
        NavigationStack {
            // ZStack: 기존 표시 중인 화면(content) + 회색 화면 + 그룹 선택 메뉴
            ZStack(alignment: .leading) {
                VStack {
                    content
                    // 네비게이션 바 상단 좌측에 메뉴 버튼 추가
                        .toolbar {
                            ToolbarItem(placement: .topBarLeading) {
                                Button {
                                    withAnimation {
                                        showMenu.toggle()
                                    }
                                } label: {
                                    Image(systemName: "list.bullet")
                                        .foregroundColor(Constants.Colors.tintColor)
                                }
                            }
                        }
                }
                
                // 회색 화면 추가
                // 회색 부분 터치 시 메뉴 닫음
                if showMenu {
                    Color.black.opacity(0.3)
                        .onTapGesture {
                            withAnimation {
                                showMenu = false
                            }
                        }
                }
                
                // 그룹 선택 메뉴 화면
                if showMenu {
                    VStack(alignment: .leading, spacing: 20) {
                        Text("그룹 1")
                        Text("그룹 2")
                        Text("그룹 3")
                        Spacer()
                    }
                    .padding()
                    .frame(maxWidth: 250, alignment: .leading)
                    .background(Constants.Colors.backgroundColor)
                }
            }
        }
    }
}

#Preview {
    GroupSelectingMenuView {
        NoGroupView()
    }
}
