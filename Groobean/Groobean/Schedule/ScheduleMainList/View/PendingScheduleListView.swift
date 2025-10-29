//
//  SwiftUIView.swift
//  Groobean
//
//  Created by kaeun on 10/29/25.
//

import SwiftUI

/// 조율 일정 전용 리스트 뷰
/// - 역할: 펜딩 일정 배열을 받아 리스트로 렌더링하고, 행 단위 탭/삭제와 편집 모드 다중 삭제를 상위로 전달
struct PendingScheduleListView: View {
    let items: [PendingScheduleModel]
    let refreshTick: Int
    let onTap: (PendingScheduleModel) -> Void
    let onDeleteRow: (PendingScheduleModel) -> Void

    var body: some View {
        List {
            ForEach(items, id: \.documentId) { item in
                PendingScheduleCardView(
                    schedule: item,
                    refreshTick: refreshTick,
                    onTap: { onTap(item) },
                    onDelete: { onDeleteRow(item) }
                )
            }
        }
        // 한국어: 다중 삭제(onDelete) 제거 — 스와이프 단건 삭제만 지원
        // 리스트 스타일/여백/인디케이터 통일
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .scrollIndicators(.hidden)
        .listSectionSeparator(.hidden, edges: .all)
        .listRowSeparatorTint(.clear)
        .id(refreshTick)
    }
}
