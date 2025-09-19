//
//  NoticeSettingView.swift
//  Groobean
//
//  Created by 문주성 on 9/19/25.
//

import SwiftUI

struct NoticeSettingView: View {
    @State private var isAllNotificationEnabled = false
    @State private var isGroupInviteEnabled = false
    @State private var isCommentEnabled = false
    @State private var isNewPostEnabled = false
    @State private var isScheduleCreationEnabled = false
    @State private var isScheduleConfirmationEnabled = false

    var body: some View {
        NavigationStack {
            ScrollView {
                // 고무줄 네비게이션바
                ZStack(alignment: .top) {
                    GeometryReader { geo in
                        Constants.Colors.primaryColor
                            .frame(height: max(0, geo.frame(in: .global).minY + 40))
                            .clipShape(Constants.RoundedCornerShape(radius: 14, corners: [.bottomLeft, .bottomRight]))
                            .offset(y: -geo.frame(in: .global).minY)
                    }
                    .frame(height: 0)

                    VStack(spacing: 10) {
                        // 커스텀 네비바
                        Text("알림 설정")
                            .font(.title3)
                            .foregroundStyle(Constants.Colors.textColor)
                            .bold()
                    }
                }
                .padding(.bottom, 30)

                // MARK: - 알림 설정 리스트
                VStack(spacing: 8) {
                    // 전체 알림 설정 섹션
                    VStack(spacing: 1) {
                        HStack {
                            Text("전체 알림 설정")
                                .foregroundColor(Constants.Colors.textColor)

                            Spacer()

                            Toggle("", isOn: $isAllNotificationEnabled)
                                .toggleStyle(SwitchToggleStyle())
                                .scaleEffect(0.9)
                                .onChange(of: isAllNotificationEnabled) { _, newValue in
                                    if !newValue {
                                        // 전체 알림이 꺼지면 모든 개별 알림도 끄기
                                        isGroupInviteEnabled = false
                                        isCommentEnabled = false
                                        isNewPostEnabled = false
                                        isScheduleCreationEnabled = false
                                        isScheduleConfirmationEnabled = false
                                    }
                                }
                        }
                        .padding()
                        .background(Constants.Colors.backgroundColor)
                    }
                    .background(Color(UIColor.systemGray5))
                    .cornerRadius(10)
                    .shadow(color: .black.opacity(0.03), radius: 2, x: 0, y: 1)
                    .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color(UIColor.systemGray5), style: StrokeStyle(lineWidth: 1)))
                    .padding(.horizontal)
                    .padding(.bottom, 20)

                    // 개별 알림 설정 (전체 알림이 켜져있을 때만 표시)
                    if isAllNotificationEnabled {
                        Text("세부 알림 설정")
                            .font(.caption)
                            .foregroundColor(.gray)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal)
                            .padding(.leading, 10)

                        VStack(spacing: 1) {
                            // 그룹 초대 알림
                            NotificationToggleRow(
                                title: "그룹 초대 알림",
                                isEnabled: $isGroupInviteEnabled
                            )

                            // 댓글 알림
                            NotificationToggleRow(
                                title: "댓글 알림",
                                isEnabled: $isCommentEnabled
                            )

                            // 새글 알림
                            NotificationToggleRow(
                                title: "새글 알림",
                                isEnabled: $isNewPostEnabled
                            )

                            // 조율일정생성알림
                            NotificationToggleRow(
                                title: "조율일정 생성 알림",
                                isEnabled: $isScheduleCreationEnabled
                            )

                            // 일정확정알림
                            NotificationToggleRow(
                                title: "일정 확정 알림",
                                isEnabled: $isScheduleConfirmationEnabled
                            )
                        }
                        .background(Color(UIColor.systemGray5))
                        .cornerRadius(10)
                        .shadow(color: .black.opacity(0.03), radius: 2, x: 0, y: 1)
                        .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color(UIColor.systemGray5), style: StrokeStyle(lineWidth: 1)))
                        .padding(.horizontal)
                        .padding(.bottom, 20)
                        .animation(.easeInOut(duration: 0.3), value: isAllNotificationEnabled)
                    }
                }
                .padding(.bottom, 100)
            }
        }
        .tint(.black)
    }
}

// MARK: - 알림 토글 행 컴포넌트
struct NotificationToggleRow: View {
    let title: String
    @Binding var isEnabled: Bool

    var body: some View {
        HStack {
            Text(title)
                .foregroundColor(Constants.Colors.textColor)

            Spacer()

            Toggle("", isOn: $isEnabled)
                .toggleStyle(SwitchToggleStyle())
                .scaleEffect(0.9)
        }
        .padding()
        .background(Constants.Colors.backgroundColor)
    }
}

#Preview {
    NoticeSettingView()
}
