//
//  ConfirmedScheduleListView.swift
//  Groobean
//
//  Created by kaeun on 10/29/25.
//

import SwiftUI

/// 확정 일정 전용 리스트 뷰
/// - 역할: 확정 일정 배열을 받아 리스트로 렌더링하고, 행 단위 탭/삭제와 편집 모드 다중 삭제를 상위로 전달
struct ConfirmedScheduleListView: View {
    let items: [ConfirmedScheduleModel]
    let refreshTick: Int
    let onTap: (ConfirmedScheduleModel) -> Void
    let onDeleteRow: (ConfirmedScheduleModel) -> Void
    let onDeleteIndices: (IndexSet) -> Void

    var body: some View {
        List {
            ForEach(items, id: \.documentId) { item in
                ConfirmedScheduleCardView(
                    schedule: item,
                    onTap: { onTap(item) },
                    onDelete: { onDeleteRow(item) }
                )
            }
            .onDelete(perform: onDeleteIndices) // 편집 모드 다중 삭제
        }
        // 리스트 스타일/여백/인디케이터 통일
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .scrollIndicators(.hidden)
        .listRowSeparator(.hidden)
        .listSectionSeparator(.hidden, edges: .all)
        .listRowSeparatorTint(.clear)
        .id(refreshTick)
    }
}
//#Preview {
//    ConfirmedScheduleListView()
//}
