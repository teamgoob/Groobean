//
//  ConfrimScheduleListView.swift
//  Groobean
//
//  Created by kaeun on 10/17/25.
//

import SwiftUI
import Combine

// 확정 일정용 카드형 Row
struct ConfrimScheduleRowView: View {
    let title: String                  // 일정 제목
    let icon: ScheduleIcon?            // 일정 속성(옵션)
    let startAt: Date                  // 확정 시작
    let endAt: Date?                   // 확정 종료(옵션)

    var body: some View {

            HStack {
                ZStack(alignment: .center) {
                    
                    //  왼쪽 아이콘(일정 속성). 에셋이 없을 수도 있으니 기본값 처리
                    if let icon {
                        icon.image      // = Image(icon.assetNameForDisplay)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 40, height: 40)
                    } else {
                        Image(systemName: "calendar") // 프로젝트 기본 아이콘
                            .resizable()
                            .scaledToFit()
                            .frame(width: 22, height: 22)
                            .padding(10)

                    }
                }
                // 세로선 추가
                Rectangle()
                    .frame(width: 1, height: 40)
                    .foregroundColor(Constants.Colors.primaryColor)
                
                VStack(alignment: .leading, spacing: 4) {
                    // 일정 제목
                    Text(title)
                        .font(.subheadline)
                        .foregroundColor(Constants.Colors.textColor)
                        .lineLimit(1)
                    
                    HStack {
                        Image(systemName: "clock")
                            .font(.caption2)
                        Text(ConfirmedTimeFormatter.dateAndTimeLine(date: startAt, end: endAt))
                            .font(.caption)
                        
                    }
                    .foregroundColor(Constants.Colors.lightGrayColor)
                }
                .padding(.horizontal, 10)
                Spacer()
            }
            .padding()
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color(Constants.Colors.primaryColor), lineWidth: 1)
            )
            .padding(.vertical,0)

    }
}

