//
//  PendingScheduleListView.swift
//  Groobean
//
//  Created by 김가은 on 8/8/25.
//

import SwiftUI

// 조율일정 리스트 관련

struct PendingScheduleListView: View {
    let schedule: PendingSchedule
    
    var iconBackground: Color {
        switch schedule.style {
        case .votePending: return .red.opacity(0.1)
        case .voted: return .black
        }
    }
    
    var iconForeground: Color {
        switch schedule.style {
        case .votePending: return Color("#FF6666")
        case .voted: return .white
        }
    }
    
    var iconSymbol: String {
        switch schedule.style {
        case .votePending: return "exclamationmark.circle.fill"
        case .voted: return "checkmark"
        }
    }
    
    var formattedVoteEndDate: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ko_KR")
        formatter.dateFormat = "yyyy.MM.dd.EEEE"
        return formatter.string(from: schedule.voteEndDate)
    }

    @ViewBuilder
    var voteInfoView: some View {
        if schedule.style == .votePending,
           Calendar.current.isDateInToday(schedule.voteEndDate) {
            HStack {
                Image(systemName: "clock")
                    .font(.caption2)
                    .foregroundColor(.black)
                Text("오늘 마감")
                    .font(.caption)
                    .foregroundColor(Color("#FF6666"))
            }
        } else {
            HStack {
                Image(systemName: "alarm.fill")
                    .font(.caption2)
                    .foregroundColor(Constants.Colors.textColor)
                Text(formattedVoteEndDate)
                    .font(.caption)
                    .foregroundColor(Constants.Colors.textColor)
            }
        }
    }
    
    var body: some View {
        HStack(alignment: .center, spacing: 16) {
            // 투표 여부 알림 아이콘
            ZStack(alignment: .center) {
                Circle()
                    .fill(iconBackground)
                    .frame(width: 28, height: 28)
                Image(systemName: iconSymbol)
                    .resizable()
                    .frame(width: 16, height: 16)
                    .foregroundColor(iconForeground)
            }
            // 세로선 추가
            Rectangle()
                .frame(width: 1, height: 40)
                .foregroundColor(Constants.Colors.primaryColor)
            // 일정 내용 표시
            VStack(alignment: .leading, spacing: 4) {
                Text(schedule.title) // 일정 제목
                    .font(.subheadline)
                    .bold()
                voteInfoView
            }
            Spacer()
        }
        .padding()
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color("#B6F89A"), lineWidth: 1)
        )
        .padding(.vertical,2)
    }
}


#Preview {
    PendingScheduleListView(schedule: PendingSchedule(
        icon: "calendar",
        title: "팀 회의",
        tab: .pending,
        style: .votePending,
        expectedDates: [Date()],                  // ✅ 예상 날짜 배열 추가
        voteStartDate: Date(),                    // ✅ 투표 시작일 추가
        voteEndDate: Date(),                      // ✅ 투표 마감일 그대로 유지
        description: "iOS 주차별 세부 일정 조율"  // ✅ 설명 추가
    ))
}
