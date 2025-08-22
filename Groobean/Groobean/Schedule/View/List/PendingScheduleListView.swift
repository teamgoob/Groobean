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
    
    var body: some View {
        HStack(alignment: .top) {
            ZStack {
                Circle()
                    .fill(iconBackground)
                    .frame(width: 28, height: 28)
                Image(systemName: iconSymbol)
                    .font(.footnote)
                    .foregroundColor(iconForeground)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(schedule.title)
                    .font(.subheadline)
                    .bold()
                HStack {
                    Image(systemName: "alarm")
                    Text(schedule.voteEndDate.formatted(.dateTime.year().month().day().weekday()))
                        .font(.caption)
                        .foregroundColor(.gray)
                }
            }
            Spacer()
        }
        .padding()
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color("#B6F89A"), lineWidth: 1)
        )
    }
}


//#Preview {
//    PendingScheduleListView()
//}
