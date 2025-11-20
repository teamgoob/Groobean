//
//  ScheduleLowView.swift
//  Groobean
//
//  Created by kaeun on 9/26/25.
//

import SwiftUI

// 개별 행 뷰: 내부에서 @StateObject를 보유해 타입체킹 복잡도를 낮춤
// 역할: 개별 확정 카드 UI + 탭/스와이프 제스처 처리 (실제 네비/삭제는 클로저로 상위에 위임)
struct PendingScheduleCardView: View {
    let schedule: PendingScheduleModel
    let refreshTick: Int
    let onTap: () -> Void
    let onDelete: () -> Void
    
    @StateObject private var rowVM: ScheduleRowViewModel
    
    init(schedule: PendingScheduleModel, refreshTick: Int, onTap: @escaping () -> Void, onDelete: @escaping () -> Void) {
        self.schedule = schedule
        self.refreshTick = refreshTick
        self.onTap = onTap
        self.onDelete = onDelete
        // 날짜 배열 전체 전달(하루 단위 정규화는 VM에서 수행)
        _rowVM = StateObject(wrappedValue: ScheduleRowViewModel(scheduleId: schedule.id, dates: schedule.expectedDates))
    }
    
    var body: some View {
        
        PendingScheduleRowView(schedule: schedule, didVote: rowVM.didVote)
            // 탭/스와이프 제스처가 전체 카드 영역에서 동작하도록 히트영역 지정
            .contentShape(Rectangle())
            // 셀 탭 시 디테일로 수동 네비게이션 (체브론 없음)
            .onTapGesture { onTap() }
            // iOS가 기본 "Delete" 텍스트로 대체하지 않도록 텍스트 전용 버튼 사용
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
        
            // 리스트 행 좌우 여백/행간을 수동 지정해 기존 ScrollView 때의 패딩을 재현
            .listRowInsets(EdgeInsets(top: 6, leading: 20, bottom: 6, trailing: 20))
            // 카드의 라운드/그림자가 잘 보이도록 리스트 행 배경을 투명 처리
            .listRowBackground(Color.clear)
            // 행 단위 구분선까지 확실히 숨김 (iOS 버전별 글리치 방지)
            .listRowSeparator(.hidden)
            // 노티 수신 시 각 셀도 강제로 재생성하여 내부 상태/표시를 갱신
            .id("\(schedule.id)_\(refreshTick)")
            // 보일 때 내 투표 여부 로드
            .task { await rowVM.load() }
    }
}
