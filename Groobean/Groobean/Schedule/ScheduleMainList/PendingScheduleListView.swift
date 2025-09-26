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
    // 내 투표 여부(옵션). nil이면 기존 스타일 유지
    let didVote: Bool?
    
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
    
    // didVote가 전달되면 기존 스타일(iconSymbol/Background/Foreground)을 덮어써서 일관되게 표시
    private var resolvedIconSymbol: String {
        if let didVote {
            return didVote ? "checkmark.circle.fill" : "exclamationmark.circle.fill"
        } else {
            return iconSymbol
        }
    }
    
    private var resolvedIconBackground: Color {
        if let didVote {
            return didVote ? Constants.Colors.primaryColor.opacity(0.3) : Constants.Colors.redColor.opacity(0.3)
        } else {
            return iconBackground
        }
    }
    
    private var resolvedIconForeground: Color {
        if let didVote {
            return didVote ? Constants.Colors.primaryColor.opacity(0.5) : Constants.Colors.redColor.opacity(0.5)
        } else {
            return iconForeground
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
    
    // 기존 호출부 호환: didVote 기본값 제공
    init(schedule: PendingSchedule, didVote: Bool? = nil) {
        self.schedule = schedule
        self.didVote = didVote
    }
    
    var body: some View {
        HStack(alignment: .center, spacing: 16) {
            // 투표 여부 알림 아이콘
            ZStack(alignment: .center) {
                // resolved 값을 사용하여 스타일 불일치(심볼은 바뀌는데 색은 그대로 등) 문제 방지

                Image(systemName: resolvedIconSymbol)
                    .resizable()
                    .frame(width: 28, height: 28)
                    .foregroundColor(resolvedIconForeground)
//                Circle()
//                    .fill(resolvedIconBackground)
//                    .frame(width: 28, height: 28)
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


//#Preview {
//    PendingScheduleListView(schedule: PendingSchedule(
//        id: <#UUID#>, icon: "calendar",
//        title: "팀 회의",
//        tab: .pending,
//        style: .votePending,
//        expectedDates: [Date()],                  // ✅ 예상 날짜 배열 추가
//        voteStartDate: Date(),                    // ✅ 투표 시작일 추가
//        voteEndDate: Date(),                      // ✅ 투표 마감일 그대로 유지
//        description: "iOS 주차별 세부 일정 조율"  // ✅ 설명 추가
//    ))
//}
