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
    @State var viewModel = GroupSelectingMenuViewModel()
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
                    VStack {
                        // 그룹 목록
                        ScrollView {
                            ForEach(viewModel.groupDataList) { listData in
                                // 그룹 선택 시 해당 그룹으로 변경
                                Button {
                                    Task {
                                        await viewModel.changeSelectedGroupId(to: listData.id)
                                    }
                                } label: {
                                    GroupSelectingCellView(cellData: listData)
                                }
                            }
                            
                            // 새 그룹 생성 버튼
                            NavigationLink {
                                GroupCreatingView()
                            } label: {
                                Spacer()
                                Text("+ 새 그룹 생성")
                                    .font(.callout)
                                    .foregroundStyle(Constants.Colors.textColor)
                                    .padding(.top, 8)
                                    .padding(.trailing, 8)
                                Spacer()
                            }
                        }
                    }
                    .frame(maxWidth: 250, alignment: .leading)
                    .background(Constants.Colors.backgroundColor)
                }
            }
        }
        // 처음 로드 시 그룹 목록 불러오기
        .task {
            await viewModel.loadGroupDataList()
        }
    }
}

#Preview {
    GroupSelectingMenuView {
        NoGroupView()
    }
}
