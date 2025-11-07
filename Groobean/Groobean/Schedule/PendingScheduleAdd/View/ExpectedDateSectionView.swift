//
//  ExpectedDateSectionView.swift
//  Groobean
//
//  Created by kaeun on 8/22/25.
//

import SwiftUI

import SwiftUI

struct ExpectedDateSectionView: View {
    @ObservedObject var formData: PendingScheduleAddFormViewModel
    @Binding var isShowingDatePicker: Bool
    @Binding var selectedDateIndex: Int

    private var displayedDates: [Date] {
        formData.expectedDates
    }

    var body: some View {
        VStack(alignment: .center, spacing: 12) {
            Text("약속 날짜 후보")
                .foregroundColor(Constants.Colors.textColor)

            VStack(spacing: 12) {
                if formData.expectedDates.isEmpty {
                    Text("약속 날짜를 선택해주세요.")
                        .foregroundColor(Constants.Colors.lightGrayColor)
                        .padding(.vertical, 12)
                        .padding(.horizontal, 16)
                        .frame(maxWidth: .infinity)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Constants.Colors.primaryColor.opacity(1), lineWidth: 1.5)
                        )
                        .contentShape(Rectangle())
                }
                ForEach(displayedDates.indices, id: \.self) { index in
                    Button(action: {
                        selectedDateIndex = index
                        isShowingDatePicker = true
                    })
                    {
                        HStack(alignment: .center, spacing: 8) {
                            Text(DateFormatter.pendingSchedule.string(from: displayedDates[index]))
                                .foregroundColor(Constants.Colors.textColor)

                            Button(action: {
                                if !formData.expectedDates.isEmpty, index < formData.expectedDates.count {
                                    withAnimation(nil) {
                                        _ = formData.expectedDates.remove(at: index)
                                    }
                                }
                            }) {
                                Image(systemName: "trash")
                                    .foregroundColor(.gray)
                                    .font(.caption)
                            }
                            .buttonStyle(PlainButtonStyle())
                            .disabled(formData.expectedDates.isEmpty)
                            .opacity(formData.expectedDates.isEmpty ? 0.4 : 1.0)
                        }
                        .padding(.vertical, 12)
                        .padding(.horizontal, 16)
                        .frame(maxWidth: .infinity)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Constants.Colors.primaryColor.opacity(1), lineWidth: 1.5)
                        )
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(PlainButtonStyle())
                }

                DashedDivider()
                    .padding(.vertical, 4)


                Button(action: {
                    // '+' 탭 → 시트만 띄우고, selectedDateIndex를 '신규 추가' 의미로 범위 밖에 둠
                    selectedDateIndex = formData.expectedDates.count // 편집 인덱스 범위를 벗어나게 설정 → 시트에서 '추가' 분기로 처리
                    isShowingDatePicker = true
                }) {
                    Image(systemName: "plus.circle")
                        .foregroundColor(Constants.Colors.primaryColor)
                        .font(.title2)
                        .padding(.vertical, 4)
                }
                .buttonStyle(PlainButtonStyle())
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.white)
                    .shadow(color: Color("#333333").opacity(0.25),
                            radius: 4,
                            x: 2,
                            y: 2)
            )
            .animation(nil, value: formData.expectedDates)
        }
        .transaction { $0.disablesAnimations = true }
        .padding(.horizontal, 30)
    }
}

//#Preview {
//    ExpectedDateSectionView()
//}
