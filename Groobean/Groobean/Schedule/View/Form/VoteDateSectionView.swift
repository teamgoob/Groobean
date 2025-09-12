//
//  VoteDateSectionView.swift
//  Groobean
//
//  Created by kaeun on 8/22/25.
//

import SwiftUI

struct VoteDateSectionView: View {
    @Binding var voteStartDate: Date
    @Binding var voteEndDate: Date
    @Binding var isShowingVoteStartPicker: Bool
    @Binding var isShowingVoteEndPicker: Bool

    var body: some View {
        VStack {
            Text("투표 일정")
                .foregroundColor(Constants.Colors.textColor)

            HStack(alignment: .center, spacing: 16) {
                // 투표 시작일 박스
                Button(action: { isShowingVoteStartPicker = true }) {
                    HStack(spacing: 8) {
                        Text(DateFormatter.pendingSchedule.string(from: voteStartDate))
                            .foregroundColor(Constants.Colors.textColor)
                    }
                    .padding(.vertical, 12)
                    .padding(.horizontal, 16)
                    .frame(maxWidth: .infinity)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color(Constants.Colors.primaryColor))
                    )
                }
                .buttonStyle(PlainButtonStyle())

                // 투표 마감일 박스
                Button(action: { isShowingVoteEndPicker = true }) {
                    HStack(spacing: 8) {
                        Text(DateFormatter.pendingSchedule.string(from: voteEndDate))
                            .foregroundColor(Constants.Colors.textColor)
                    }
                    .padding(.vertical, 12)
                    .padding(.horizontal, 16)
                    .frame(maxWidth: .infinity)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color(Constants.Colors.primaryColor))
                    )
                }
                .buttonStyle(PlainButtonStyle())
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.white)
                    .shadow(color: Color("#333333").opacity(0.25), radius: 4, x: 2, y: 2)
            )
            .padding(.horizontal, 30)
        }
        .sheet(isPresented: $isShowingVoteStartPicker) {
            DatePickerSheetView(
                title: "투표 시작일",
                date: $voteStartDate,
                isPresented: $isShowingVoteStartPicker
            )
        }
        .sheet(isPresented: $isShowingVoteEndPicker) {
            DatePickerSheetView(
                title: "투표 종료일",
                date: $voteEndDate,
                isPresented: $isShowingVoteEndPicker
            )
        }
    }
}

#Preview {
    VoteDateSectionView(
        voteStartDate: .constant(Date()),
        voteEndDate: .constant(Date()),
        isShowingVoteStartPicker: .constant(false),
        isShowingVoteEndPicker: .constant(false)
    )
}
