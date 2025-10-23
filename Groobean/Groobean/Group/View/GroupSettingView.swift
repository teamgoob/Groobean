//
//  GroupSettingView.swift
//  Groobean
//
//  Created by 최명수 on 2025/9/17.
//

import SwiftUI

// MARK: - 그룹별 설정 뷰
// 특정 그룹에 대한 설정 목록
struct GroupSettingView: View {
    // 플로팅 탭 바 숨기기 플래그
    @Environment(\.hideFloatingTabBar) var hideFloatingTabBar
    // 뒤로 가기 기능
    @Environment(\.dismiss) var dismiss
    // 그룹 설정에 필요한 정보
    // 그룹 ID, 그룹 이름, 그룹장 여부 포함
    @State var groupSettingData: GroupSelectingData
    // 그룹 탈퇴 경고창 표시 여부
    @State private var showGroupLeaveAlert: Bool = false
    // 그룹 삭제 경고창 표시 여부
    @State private var showGroupDeleteAlert: Bool = false
    
    var body: some View {
        ScrollView {
            // 중요 설정 항목 구분을 위한 VStack
            VStack(spacing: 28) {
                // MARK: - 일반 설정 목록
                VStack(spacing: 1) {
                    // 사용자가 해당 그룹의 그룹장인 경우
                    if groupSettingData.isOwner {
                        // MARK: - 그룹 정보 변경
                        NavigationLink {
                            // 그룹 정보 변경 페이지로 이동
                            GroupInfoModifyingView(viewModel: GroupInfoModifyingViewModel(currentGroupId: groupSettingData.id))
                        } label: {
                            HStack {
                                Text("그룹 정보 변경")
                                    .foregroundColor(Constants.Colors.textColor)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .foregroundColor(.gray)
                            }
                            .padding()
                            .background(Constants.Colors.backgroundColor)
                        }
                        // MARK: - 그룹 내 별명 설정
                        NavigationLink {
                            // 그룹 내 별명 설정 페이지로 이동
                            GroupNicknameSettingView(viewModel: GroupNicknameSettingViewModel(groupSettingData: groupSettingData))
                        } label: {
                            HStack {
                                Text("그룹 내 별명 설정")
                                    .foregroundColor(Constants.Colors.textColor)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .foregroundColor(.gray)
                            }
                            .padding()
                            .background(Constants.Colors.backgroundColor)
                        }
                        // MARK: - 멤버 초대
                        NavigationLink {
                            // 멤버 초대 페이지로 이동
                            GroupSendInvitationView(viewModel: GroupSendInvitationViewModel(groupSettingData: groupSettingData))
                        } label: {
                            HStack {
                                Text("멤버 초대")
                                    .foregroundColor(Constants.Colors.textColor)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .foregroundColor(.gray)
                            }
                            .padding()
                            .background(Constants.Colors.backgroundColor)
                        }
                        // MARK: - 멤버 관리
                        NavigationLink {
                            // 멤버 관리 페이지로 이동
                            GroupMemberManagingView(viewModel: GroupMemberManagingViewModel(groupSettingData: groupSettingData))
                        } label: {
                            HStack {
                                Text("멤버 관리")
                                    .foregroundColor(Constants.Colors.textColor)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .foregroundColor(.gray)
                            }
                            .padding()
                            .background(Constants.Colors.backgroundColor)
                        }
                    // 사용자가 해당 그룹의 멤버인 경우
                    } else {
                        // MARK: - 그룹 내 별명 설정
                        NavigationLink {
                            // 그룹 내 별명 설정 페이지로 이동
                            GroupNicknameSettingView(viewModel: GroupNicknameSettingViewModel(groupSettingData: groupSettingData))
                        } label: {
                            HStack {
                                Text("그룹 내 별명 설정")
                                    .foregroundColor(Constants.Colors.textColor)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .foregroundColor(.gray)
                            }
                            .padding()
                            .background(Constants.Colors.backgroundColor)
                        }
                    }
                }
                .settingListStyle()
                // MARK: - 중요 설정 목록
                VStack(spacing: 1) {
                    // 사용자가 해당 그룹의 그룹장인 경우
                    if groupSettingData.isOwner {
                        // MARK: - 그룹 삭제
                        Button {
                            showGroupDeleteAlert = true
                        } label: {
                            HStack {
                                Text("그룹 삭제")
                                    .foregroundColor(Constants.Colors.redColor)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .foregroundColor(.gray)
                            }
                            .padding()
                            .background(Constants.Colors.backgroundColor)
                        }
                        .alert("정말로 \(groupSettingData.name) 그룹을 삭제하시겠습니까?", isPresented: $showGroupDeleteAlert) {
                            Button("취소", role: .cancel) { }
                            Button("삭제", role: .destructive) {
                                // 그룹 삭제 메서드 호출
                                Task {
                                    await GroupManager.shared.deleteGroup(with: groupSettingData.id)
                                    // 플로팅 탭 바 표시
                                    hideFloatingTabBar.wrappedValue = false
                                    // 뒤로 가기
                                    dismiss()
                                }
                            }
                        } message: {
                            Text("그룹의 모든 정보가 사라집니다.")
                        }
                    // 사용자가 해당 그룹의 멤버인 경우
                    } else {
                        // MARK: - 그룹 탈퇴
                        Button {
                            showGroupLeaveAlert = true
                        } label: {
                            HStack {
                                Text("그룹 탈퇴")
                                    .foregroundColor(Constants.Colors.redColor)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .foregroundColor(.gray)
                            }
                            .padding()
                            .background(Constants.Colors.backgroundColor)
                        }
                        .alert("정말로 \(groupSettingData.name) 그룹에서 탈퇴하시겠습니까?", isPresented: $showGroupLeaveAlert) {
                            Button("취소", role: .cancel) { }
                            Button("탈퇴", role: .destructive) {
                                // 그룹 탈퇴 메서드 호출
                                Task {
                                    await GroupManager.shared.leaveGroup(with: groupSettingData.id)
                                    // 플로팅 탭 바 표시
                                    hideFloatingTabBar.wrappedValue = false
                                    // 뒤로 가기
                                    dismiss()
                                }
                            }
                        } message: {
                            Text("그룹 내 활동 내역은 삭제되지 않습니다.")
                        }
                    }
                }
                .settingListStyle()
            }
            .padding(.top, 20)
        }
        .padding(.top, 5)
        .background(Constants.Colors.backgroundColor)
        // 네비게이션 바 색상 숨기기
        .toolbarBackground(.hidden, for: .navigationBar)
        // 뷰 제목 설정
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("\(groupSettingData.name) 설정")
                    .font(.title2)
                    .foregroundStyle(Constants.Colors.textColor)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            // 뷰가 표시될 때마다 그룹 ID를 이용해 현재 그룹 이름을 불러와 표시
            Task {
                guard let groupData = await GroupManager.shared.loadGroupData(for: groupSettingData.id) else { return }
                self.groupSettingData.name = groupData.name
            }
        }
    }
}

#Preview {
    GroupSettingView(groupSettingData: GroupSelectingData(id: "TeamGroobean", name: "그루빈", isOwner: true))
}
