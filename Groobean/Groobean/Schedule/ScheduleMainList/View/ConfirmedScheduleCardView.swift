//
//  File.swift
//  Groobean
//
//  Created by kaeun on 10/29/25.
//

import SwiftUI

/// 확정 일정 한 행(Row) 뷰
/// - 역할: 개별 확정 카드 UI + 탭/스와이프 제스처 처리 (실제 네비/삭제는 클로저로 상위에 위임)
struct ConfirmedScheduleCardView: View {
    let schedule: ConfirmedScheduleModel
    let onTap: () -> Void
    let onDelete: () -> Void

    var body: some View {
        // 기존 확정 카드 디자인 재사용
        ConfirmedScheduleRowView(
            title: schedule.title,
            icon: schedule.icon,
            startAt: schedule.finalDate,
            endAt: schedule.finalEndDate
        )
        // 카드 전면을 제스처 영역으로 지정
        .contentShape(Rectangle())
        // 탭 시 디테일로 이동
        .onTapGesture { onTap() }
        // 스와이프 삭제(커스텀 색상)
        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
            // 리더(그룹 오너) or 생성자만 삭제 가능 — 나머지는 버튼 자체를 노출하지 않음
            let myUid = AuthManager.shared.currentUserData?.id
            let ownerUid = GroupManager.shared.currentGroupData?.ownerId
            // 일정 생성자 UID (모델에 맞게 필드명 사용)
            let creatorUid = schedule.createdByUid
            // 리더 여부
            let isLeader = (myUid != nil && myUid == ownerUid)
            // 생성자 여부
            let isCreator = (myUid != nil && myUid == creatorUid)
            
            // 리더이거나 생성자인 경우에만 삭제 버튼 노출
            if isLeader || isCreator {
                Button {
                    onDelete()
                } label: {
                    Text("삭제")
                        .font(.system(size: 16, weight: .semibold))
                }
                .tint(Color(Constants.Colors.redColor)) // 삭제 버튼 배경색 커스터마이징
            }
        }
        // 리스트 행 스타일(인셋/배경/구분선) — 카드 라운드와 그림자가 잘 보이도록
        .listRowInsets(EdgeInsets(top: 6, leading: 20, bottom: 6, trailing: 20))
        .listRowBackground(Color.clear)
        .listRowSeparator(.hidden)
    }
}
