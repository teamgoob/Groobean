////
////  NoticeSettingView.swift
////  Groobean
////
////  Created by 문주성 on 9/19/25.
////
//
//import SwiftUI
//
//struct NoticeSettingView: View {
//    @StateObject private var notificationManager = NotificationManager()
//
//    var body: some View {
//        NavigationStack {
//            ScrollView {
//                // 고무줄 네비게이션바
//                ZStack(alignment: .top) {
//                    GeometryReader { geo in
//                        Constants.Colors.primaryColor
//                            .frame(height: max(0, geo.frame(in: .global).minY + 40))
//                            .clipShape(Constants.RoundedCornerShape(radius: 14, corners: [.bottomLeft, .bottomRight]))
//                            .offset(y: -geo.frame(in: .global).minY)
//                    }
//                    .frame(height: 0)
//
//                    VStack(spacing: 10) {
//                        // 커스텀 네비바
//                        Text("알림 설정")
//                            .font(.title3)
//                            .foregroundStyle(Constants.Colors.textColor)
//                            .bold()
//                    }
//                }
//                .padding(.bottom, 30)
//
//                // MARK: - 알림 설정 리스트
//                VStack(spacing: 8) {
//                    // 전체 알림 설정 섹션
//                    VStack(spacing: 1) {
//                        HStack {
//                            Text("전체 알림 설정")
//                                .foregroundColor(Constants.Colors.textColor)
//
//                            Spacer()
//
//                            Toggle("", isOn: Binding(
//                                get: { notificationManager.settings.isAllEnabled },
//                                set: { _ in
//                                    Task {
//                                        await notificationManager.toggleAllNotifications()
//                                    }
//                                }
//                            ))
//                            .toggleStyle(SwitchToggleStyle())
//                            .scaleEffect(0.9)
//                            .disabled(notificationManager.isLoading)
//                        }
//                        .padding()
//                        .background(Constants.Colors.backgroundColor)
//                    }
//                    .background(Color(UIColor.systemGray5))
//                    .cornerRadius(10)
//                    .shadow(color: .black.opacity(0.03), radius: 2, x: 0, y: 1)
//                    .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color(UIColor.systemGray5), style: StrokeStyle(lineWidth: 1)))
//                    .padding(.horizontal)
//                    .padding(.bottom, 20)
//
//                    // 개별 알림 설정 (전체 알림이 켜져있을 때만 표시)
//                    if notificationManager.settings.isAllEnabled {
//                        Text("세부 알림 설정")
//                            .font(.caption)
//                            .foregroundColor(.gray)
//                            .frame(maxWidth: .infinity, alignment: .leading)
//                            .padding(.horizontal)
//                            .padding(.leading, 10)
//
//                        VStack(spacing: 1) {
//                            ForEach(AppNotificationType.allCases, id: \.self) { type in
//                                NotificationToggleRow(
//                                    title: type.displayName,
//                                    isEnabled: Binding(
//                                        get: { notificationManager.isEnabled(for: type) },
//                                        set: { _ in
//                                            notificationManager.toggleNotification(for: type)
//                                        }
//                                    )
//                                )
//                            }
//                        }
//                        .background(Color(UIColor.systemGray5))
//                        .cornerRadius(10)
//                        .shadow(color: .black.opacity(0.03), radius: 2, x: 0, y: 1)
//                        .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color(UIColor.systemGray5), style: StrokeStyle(lineWidth: 1)))
//                        .padding(.horizontal)
//                        .padding(.bottom, 20)
//                        .animation(.easeInOut(duration: 0.3), value: notificationManager.settings.isAllEnabled)
//                    }
//                }
//                .padding(.bottom, 100)
//            }
//        }
//        .tint(.black)
//        .alert("알림 권한 필요", isPresented: $notificationManager.showPermissionAlert) {
//            Button("설정으로 이동") {
//                notificationManager.openSettings()
//            }
//            Button("취소", role: .cancel) { }
//        } message: {
//            Text(notificationManager.permissionMessage)
//        }
//        .onAppear {
//            Task {
//                await notificationManager.refreshPermissionStatus()
//            }
//        }
//    }
//}
//
//// MARK: - 알림 토글 행 컴포넌트
//struct NotificationToggleRow: View {
//    let title: String
//    @Binding var isEnabled: Bool
//
//    var body: some View {
//        HStack {
//            Text(title)
//                .foregroundColor(Constants.Colors.textColor)
//
//            Spacer()
//
//            Toggle("", isOn: $isEnabled)
//                .toggleStyle(SwitchToggleStyle())
//                .scaleEffect(0.9)
//        }
//        .padding()
//        .background(Constants.Colors.backgroundColor)
//    }
//}
//
//#Preview {
//    NoticeSettingView()
//}
