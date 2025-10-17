//
//  PendingScheduleListView.swift
//  Groobean
//
//  Created by 김가은 on 8/8/25.
//

import SwiftUI
import Combine

// 조율일정 리스트 관련

struct PendingScheduleListView: View {

    @StateObject private var viewModel: PendingScheduleRowViewModel
    

    @ViewBuilder
    private var voteInfoView: some View {
        // 오늘 마감이면 강조 문구, 아니면 마감일 텍스트 표시
        if viewModel.isDueToday {
            HStack {
                Image(systemName: "clock")
                    .font(.caption2)
                    .foregroundColor(Constants.Colors.lightGrayColor)
                Text("오늘 마감")
                    .font(.caption)
                    .foregroundColor(Color(Constants.Colors.redColor))
            }
        } else {
            HStack {
                Image(systemName: "alarm.fill")
                    .font(.caption2)
                    .foregroundColor(Constants.Colors.lightGrayColor)
                Text(viewModel.voteEndDateText)
                    .font(.caption)
                    .foregroundColor(Constants.Colors.lightGrayColor)
            }
        }
    }
    
    init(schedule: PendingScheduleModel, didVote: Bool? = nil) {
        // 뷰모델을 StateObject로 보유하여 상태를 일관되게 관리
        _viewModel = StateObject(
            wrappedValue: PendingScheduleRowViewModel(
                schedule: schedule,
                didVote: didVote, repository: FirestoreScheduleVoteRepository.shared
            )
        )
    }
    
    var body: some View {
        HStack(alignment: .center, spacing: 16) {
            // 투표 여부 알림 아이콘
            ZStack(alignment: .center) {
                Image(systemName: viewModel.iconSymbol)
                    .resizable()
                    .frame(width: 28, height: 28)
                    .foregroundColor(viewModel.iconForeground)
                // 필요 시 배경 원 추가 가능
                // Circle().fill(viewModel.iconBackground).frame(width: 28, height: 28)
            }
            // 세로선 추가
            Rectangle()
                .frame(width: 1, height: 40)
                .foregroundColor(Constants.Colors.primaryColor)
            
            // 일정 내용 표시
            VStack(alignment: .leading, spacing: 4) {
                Text(viewModel.schedule.title) // 일정 제목
                    .font(.subheadline)
                    .bold()
                voteInfoView // 마감 정보
            }
            Spacer()
        }
        .padding()
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color(Constants.Colors.primaryColor), lineWidth: 1)
        )
        .padding(.vertical,2)
        // 최초 표시 시 내 투표 여부 동기화
        .task {
            // 뷰가 등장하면 한 번 didVote 상태를 계산/조회하여 아이콘을 보정
            await viewModel.refreshDidVote()
        }
        .onReceive(NotificationCenter.default.publisher(for: .didSubmitVotes)) { notif in
            // 알림의 scheduleId가 내 셀의 documentId와 같을 때만 강제 리프레시
            let notifiedId = notif.userInfo?["scheduleId"] as? String
            if notifiedId == nil || notifiedId == viewModel.schedule.documentId {
                Task {
                    // @MainActor 함수 호출은 런타임에서 메인 스레드로 점프하므로 별도 속성 표기 불필요
                    await viewModel.refreshDidVote() // 항상 최신 상태로 갱신(강제 옵션 제거)
                }
            }
        }
    }
}
