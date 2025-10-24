//
//  FixedScheduleCardView.swift
//  Groobean
//
//  Created by kaeun on 10/20/25.
//

import SwiftUI

/// 확정 일정 중 가장 임박한 항목을 보여주는 카드 뷰
struct ConfirmedNextCardView: View {
    /// 확정 일정 전체 목록 (뷰 외부에서 주입)
    let schedules: [ConfirmedScheduleModel]
    /// 카드 탭 시 실행할 액션(예: 상세로 이동, 탭 전환 등)
    let onTap: (ConfirmedScheduleModel) -> Void

    // 현재 시각 이후 중 가장 가까운 확정 일정
    private var nextConfirmed: ConfirmedScheduleModel? {
        schedules
            .filter { $0.finalDate >= Date() }
            .sorted { $0.finalDate < $1.finalDate }
            .first
    }

    var body: some View {
        Group {
            if let model = nextConfirmed {
                Button {
                    onTap(model)
                } label: {
                    HStack(spacing: 16) {
                        // 아이콘 (없으면 기본값)
                        (model.icon?.image ?? Image(systemName: "calendar"))
                            .resizable()
                            .scaledToFit()
                            .frame(width: 22, height: 22)
                            .foregroundColor(Constants.Colors.textColor)

                        // 세로선
                        Rectangle()
                            .frame(width: 1, height: 40)
                            .foregroundColor(Constants.Colors.primaryColor)

                        VStack(alignment: .leading, spacing: 4) {
                            Text(model.title)
                                .font(.subheadline)
                                .bold()
                                .foregroundColor(Constants.Colors.textColor)
                                .lineLimit(1)

                            HStack(spacing: 6) {
                                Image(systemName: "clock")
                                Text(ConfirmedTimeFormatter.dateAndTimeLine(
                                    date: model.finalDate,
                                    end: model.finalEndDate
                                ))
                                .font(.caption)
                            }
                            .foregroundColor(.gray)
                        }
                        Spacer()
                    }
                    .padding()
                    .background(Color.white)
                    .cornerRadius(Constants.CornerRadius.block)
                    .shadow(color: Color.black.opacity(0.25), radius: 4, x: 0, y: 2)
                }
                .buttonStyle(.plain)
                .padding(.bottom, 20)
            } else {
                // 확정 일정이 없을 때 상태
                HStack(alignment: .center, spacing: 12) {
                    Spacer()
                    Text("가장 임박한 확정 일정이 없어요.")
                        .foregroundColor(Constants.Colors.textColor)
                    Spacer()
                }
                .padding(32)
                .background(Color.white)
                .cornerRadius(Constants.CornerRadius.block)
                .shadow(color: Color.black.opacity(0.25), radius: 4, x: 0, y: 2)
                .padding(.bottom, 35)
            }
        }
    }
}

