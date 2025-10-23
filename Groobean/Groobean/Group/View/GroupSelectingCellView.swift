//
//  GroupSelectingCellView.swift
//  Groobean
//
//  Created by 최명수 on 2025/9/17.
//

import SwiftUI

// MARK: - 그룹 목록 셀 뷰
// 사용자가 속한 그룹 정보 표시
struct GroupSelectingCellView: View {
    // 플로팅 탭 바 숨기기 플래그
    @Environment(\.hideFloatingTabBar) var hideFloatingTabBar
    let cellData: GroupSelectingData
    @Binding var showMenu: Bool
    // 그룹 설정 뷰에서 뒤로 돌아갈 때 수행할 메서드를 저장
    // nil인 경우 수행하지 않음
    var onDismiss: (() -> Void)?
    // 그룹 선택 여부를 반환하는 계산 속성
    var isSelected: Bool {
        AuthManager.shared.currentUserData?.selectedGroupId == cellData.id
    }
    
    var body: some View {
        HStack {
            // 그룹 이름
            Text("\(cellData.name)")
                .foregroundStyle(Constants.Colors.textColor)
            // 사용자의 그룹장 여부에 따라 왕관 표시
            Image(systemName: "crown")
                .resizable()
                .frame(width: 18, height: 15)
                .foregroundStyle(Constants.Colors.primaryColor)
                .opacity(cellData.isOwner ? 1 : 0)
            Spacer()
            // 그룹별 설정으로 이동하는 버튼
            NavigationLink {
                GroupSettingView(groupSettingData: cellData)
                    .onAppear {
                        // 그룹별 설정을 표시하면서 플로팅 탭 바 숨기기
                        hideFloatingTabBar.wrappedValue = true
                        // 그룹별 설정을 표시하면서 현재 표시 중인 메뉴는 닫기
                        withAnimation {
                            showMenu = false
                        }
                    }
                    .onDisappear {
                        // 그룹 목록 다시 불러오기
                        onDismiss?()
                    }
                    // 커스텀 뒤로 가기 버튼 - 플로팅 탭 바 표시
                    .customBackButton(hideTabBar: false)
            } label: {
                Image(systemName: "gearshape.fill")
                    .frame(width: 20, height: 20)
                    .tint(Color.gray)
                    .opacity(0.8)
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 12)
        // 그룹 선택 여부에 따라 배경 색상을 다르게 적용
        .background(isSelected ? Constants.Colors.primaryColor.opacity(0.2) : Constants.Colors.backgroundColor)
        .clipShape(RoundedRectangle(cornerRadius: Constants.CornerRadius.block))
        .overlay(RoundedRectangle(cornerRadius: Constants.CornerRadius.block).stroke(Constants.Colors.primaryColor, lineWidth: Constants.Sizes.borderLineWidth))
        .padding(.horizontal, 8)
        .padding(.top, 2)
    }
}

#Preview {
    GroupSelectingCellView(cellData: GroupSelectingData(id: "teamGroobean", name: "그루빈", isOwner: true), showMenu: .constant(false))
}
