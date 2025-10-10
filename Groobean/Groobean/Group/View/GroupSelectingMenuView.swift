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
    // 플로팅 탭 바 숨기기 플래그
    @Environment(\.hideFloatingTabBar) var hideFloatingTabBar
    @State var viewModel = GroupSelectingMenuViewModel()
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
                                    viewModel.showMenuToggle()
                                } label: {
                                    Image(systemName: "list.bullet")
                                        .foregroundColor(Constants.Colors.tintColor)
                                }
                            }
                        }
                }
                
                // 회색 화면 추가
                // 회색 부분 터치 시 메뉴 닫음
                if viewModel.showMenu {
                    Color.black.opacity(0.3)
                        .onTapGesture {
                            viewModel.showMenuOff()
                        }
                }
                
                // 그룹 선택 메뉴 화면
                if viewModel.showMenu {
                    VStack {
                        // 그룹 목록
                        ScrollView {
                            ForEach(viewModel.groupDataList) { listData in
                                // 그룹 선택 시 해당 그룹으로 변경
                                Button {
                                    Task {
                                        await viewModel.changeSelectedGroupId(to: listData.id)
                                        // 현재 표시 중인 메뉴 닫기
                                        viewModel.showMenuOff()
                                        // 그룹 변경 완료 토스트 메세지 표시
                                        viewModel.toastMessageString = listData.name + " 그룹으로 변경되었습니다."
                                        viewModel.showToastMessage()
                                    }
                                } label: {
                                    GroupSelectingCellView(cellData: listData, showMenu: $viewModel.showMenu) {
                                        // 그룹 설정에서 돌아오면, 그룹 목록 새로 불러오기
                                        Task {
                                            await viewModel.loadGroupDataList()
                                        }
                                    }
                                }
                            }
                            
                            // 새 그룹 생성 버튼
                            NavigationLink {
                                // 그룹 생성 완료 시 클로저 수행
                                GroupCreatingView {
                                    Task {
                                        // 토스트 메세지 문자열 설정
                                        viewModel.toastMessageString = "그룹 생성 완료"
                                        // 그룹 생성 완료 토스트 메세지 표시
                                        viewModel.showToastMessage()
                                    }
                                }
                                .onAppear {
                                    // 뷰를 표시할 때 플로팅 탭 바 숨기기
                                    hideFloatingTabBar.wrappedValue = true
                                    // 그룹 생성 뷰를 표시하며 현재 표시 중인 메뉴는 닫기
                                    viewModel.showMenuOff()
                                }
                                .onDisappear {
                                    // 뷰가 사라질 때 플로팅 탭 바 다시 표시하기
                                    hideFloatingTabBar.wrappedValue = false
                                }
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
                    .frame(maxWidth: UIScreen.main.bounds.width * 0.65, alignment: .leading)
                    .padding(.top, 8)
                    .background(Constants.Colors.backgroundColor)
                    // 사이드 메뉴의 네비게이션 바 색상 설정
                    .toolbarBackground(Constants.Colors.primaryColor, for: .navigationBar)
                    .toolbarBackground(.visible, for: .navigationBar)
                }
            }
        }
        .task {
            // 뷰를 처음 로드할 때 그룹 목록 불러오기
            await viewModel.loadGroupDataList()
        }
        // 다른 탭으로 전환하여 뷰가 사라질 때 사이드 메뉴 닫기
        .onDisappear {
            viewModel.showMenuOff()
        }
        // 그룹 생성, 삭제 등으로 인해 그룹의 수가 변경되었을 때 그룹 목록 불러오기
        .onChange(of: AuthManager.shared.currentUserData?.groupIds.count) {
            Task {
                await viewModel.loadGroupDataList()
            }
        }
        // 토스트 메세지 기능 추가
        .toastMessage(isPresented: $viewModel.showToast, message: $viewModel.toastMessageString)
        

    }
}

#Preview {
    GroupSelectingMenuView {
        NoGroupView()
    }
}
