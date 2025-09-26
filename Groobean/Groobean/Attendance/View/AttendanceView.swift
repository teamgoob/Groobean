//
//  AttendanceView.swift
//  Groobean
//
//  Created by 최명수 on 2025/8/14.
//

import SwiftUI

// MARK: - 그룹 출석 화면
struct AttendanceView: View {
    @State var viewModel = AttendanceViewModel()
    var body: some View {
        VStack {
            // MARK: - 상단 헤더 부분
            VStack(spacing: 16) {
                // 페이지 제목
                Text("출석 체크")
                    .font(.title2)
                    .foregroundStyle(Constants.Colors.textColor)
                    .padding()
                // 이번 달 출석 현황 및 출석 버튼
                HStack {
                    // 이번 달 출석 현황
                    VStack(alignment: .leading, spacing: 4) {
                        // 제목
                        Text("이번 달 출석률")
                            .font(.subheadline)
                            .bold()
                            .foregroundStyle(Constants.Colors.textColor)
                        Text(viewModel.isAttendedToday ? "오늘 출석 완료" : "오늘 출석 미완료")
                            .font(.caption)
                            .bold()
                            .foregroundStyle(Constants.Colors.textColor)
                        // 출석한 날짜 수 및 비율 표시
                        Text("\(viewModel.attendedDaysForCurrentMonth.count)일 / \(viewModel.totalDaysForCurrentMonth)일 (\(String(format: "%.2f", viewModel.attendanceRateForCurrentMonth))%)")
                            .font(.caption)
                            .bold()
                            .foregroundStyle(Constants.Colors.textColor)
                        // 출석 비율 그래프
                        ProgressView(value: viewModel.attendanceRateForCurrentMonth / 100)
                            .progressViewStyle(LinearProgressViewStyle(tint: Constants.Colors.primaryColor))
                            .frame(maxWidth: 200)
                    }
                    Spacer()
                    // 출석 버튼
                    Button{
                        // 출석하기 기능
                        Task {
                            await viewModel.uploadAttendanceToday()
                        }
                    } label: {
                        // 출석 버튼 이미지
                        Constants.Icons.checkAttendanceButton
                            .resizable()
                            .frame(width: 30, height: 30)
                            .tint(viewModel.isAttendedToday ? Constants.Colors.lightGrayColor : Constants.Colors.primaryColor)
                    }
                }
                .padding()
                .padding(.horizontal, 8)
                .background(Constants.Colors.backgroundColor)
                .cornerRadius(Constants.CornerRadius.block)
                .shadow(color: Color.black.opacity(0.25), radius: 4, x: 0, y: 2)
            }
            .padding(.top, 60)
            .padding(.bottom, 36)
            .padding(.horizontal, 32)
            .background(Constants.Colors.primaryColor)
            .clipShape(Constants.RoundedCornerShape(radius: Constants.CornerRadius.block, corners: [.bottomLeft, .bottomRight]))
            
            // MARK: - Segmented Picker
            // 첫 번째 탭: 오늘 출석한 멤버 리스트 표시
            // 두 번째 탭: 나의 출석 정보 달력 형태로 표시
            Picker("Attendance Contents", selection: $viewModel.selectedTab) {
                Text("이번 달 순위표").tag(0)
                Text("월간 출석").tag(1)
            }
            .pickerStyle(.segmented)
            .onAppear {
                UISegmentedControl.appearance().backgroundColor = UIColor(Constants.Colors.primaryColor)
            }
            .padding(.horizontal)
            // MARK: - 선택 화면 표시 부분
            // Segmented Picker를 이용해 선택한 탭 표시
            switch viewModel.selectedTab {
            // 이번 달 순위표
            case 0:
                AttendanceMemberListView(viewModel: viewModel)
            // 월간 출석
            case 1:
                AttendanceCalendarView(viewModel: viewModel)
            default:
                ScrollView(showsIndicators: false) {
                    Text("Error: Invalid Selection")
                }
            }
        }
        .padding(.bottom, 80)
        .ignoresSafeArea(edges: .top)
        // 뷰가 화면에 나타날 때마다 출석 데이터 업데이트
        .onAppear {
            Task {
                await viewModel.loadAttendanceData()
            }
        }
        // 현재 선택 중인 그룹이 변경될 때마다 출석 데이터 새로 불러오기
        .onChange(of: AuthManager.shared.currentUserData?.selectedGroupId) {
            Task {
                await viewModel.loadAttendanceData()
            }
        }
    }
}

#Preview {
    AttendanceView()
}
