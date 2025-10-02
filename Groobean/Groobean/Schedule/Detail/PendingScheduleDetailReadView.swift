//
//  PendingScheduleDetailView.swift
//  Groobean
//
//  Created by kaeun on 8/29/25.
//
// MARK: - 일정 세부 터치 시 보여주는 읽기 전용 뷰 (관리자용)

import SwiftUI

// MARK: - 확정 알림 식별자 & 페이로드
extension Notification.Name {
    static let didConfirmSchedule = Notification.Name("didConfirmSchedule")
}

/// 확정 이동을 부모/리스트 화면에서 처리하기 위한 전달용 페이로드
struct ConfirmedSchedulePayload {
    let pendingID: String
    let title: String
    let finalDate: Date
    let content: String
    let original: PendingScheduleModel
}


// MARK: - View (읽기 전용 상세)
struct PendingScheduleDetailView: View {
    // ⬇️ 외부에서 ViewModel 주입 (NavigationLink에서 생성)
    @ObservedObject var viewModel: PendingScheduleDetailViewModel
    @Environment(\.dismiss) private var dismiss  // 화면 닫기용

    // MARK: - 내부 뷰 조각 및 유틸
    // 복잡한 body를 쪼개어 컴파일러 타입체킹 부담을 줄이기 위함
    private var backgroundGradient: LinearGradient {
        // 배경 그라데이션을 별도 프로퍼티로 분리
        LinearGradient(
            stops: [
                .init(color: .white, location: 0.0),
                .init(color: .white, location: 0.3),
                .init(color: Constants.Colors.primaryColor, location: 0.6),
                .init(color: Constants.Colors.primaryColor, location: 1.0)
            ],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    // 제목 섹션 (큰 텍스트 + 패딩) 분리
    @ViewBuilder
    private func TitleSection(_ text: String) -> some View {
        Text(text)
            .foregroundColor(Constants.Colors.textColor)
            .font(.title2).fontWeight(.semibold)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity, alignment: .center)
            .padding(.top, 8)
            .padding(.vertical, 30)
            .padding(.horizontal, 30)
    }

    // 예정일자 리스트 카드 분리 (ForEach 단순화 포함)
    @ViewBuilder
    private func ExpectedDatesSection(_ dates: [String]) -> some View {
        VStack(alignment: .center, spacing: 12) {
            Text("예정일자")
                .foregroundColor(Constants.Colors.textColor)

            VStack(spacing: 12) {
                if dates.isEmpty {
                    Text("등록된 예정일자가 없습니다")
                        .foregroundStyle(.secondary)
                        .padding(.vertical, 12)
                        .padding(.horizontal, 16)
                        .frame(maxWidth: .infinity)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Constants.Colors.primaryColor.opacity(1), lineWidth: 1.5)
                        )
                } else {
                    // indices를 Array로 감싸 타입을 고정하고, id는 \.self로 지정하여 키패스 추론 오류를 방지
                    ForEach(Array(dates.indices), id: \.self) { idx in
                        let dateText = dates[idx]
                        HStack(alignment: .center, spacing: 8) {
                            Text(dateText)
                                .foregroundColor(Constants.Colors.textColor)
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
                }
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.white)
                    .shadow(color: Color("#333333").opacity(0.25), radius: 4, x: 2, y: 2)
            )
        }
    }

    // 하단 플로팅 액션바 분리
    @ViewBuilder
    private var BottomActionBar: some View {
        HStack(spacing: 12) {
            // ✅ 확정하기: 확정 화면으로 Push
            NavigationLink {
                ConfirmScheduleView(
                    title: viewModel.schedule.title,
                    expectedDates: viewModel.schedule.expectedDates,
                    initialContent: viewModel.schedule.description
                ) { finalDate, memo in
                    // 확정 버튼 탭 시: 조율 → 확정 이동을 상위(리스트)에서 처리할 수 있도록 알림 전송
                    let payload = ConfirmedSchedulePayload(
                        pendingID: viewModel.schedule.id,   // 조율일정 식별자 (UUID → String 변환)
                        title: viewModel.schedule.title,                  // 제목
                        finalDate: finalDate,                             // 확정된 날짜+시간
                        content: memo,                                    // 확정된 내용(메모)
                        original: viewModel.schedule                      // 원본 조율일정(필요시 참조)
                    )
                    NotificationCenter.default.post(name: .didConfirmSchedule, object: payload)
                    // 선택적으로 현재 화면 스택을 닫아 사용자를 리스트로 복귀
                    dismiss()
                }
            } label: {
                Text("확정하기")
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .foregroundColor(Constants.Colors.redColor)
                    .background(
                        RoundedRectangle(cornerRadius: 14)
                            .fill(Constants.Colors.tintColor)
                            .shadow(color: Color.black.opacity(0.12), radius: 12, x: 0, y: 4)
                    )
            }
            
            // ✅ 투표 화면 열기: 투표 화면으로 Push
            NavigationLink {
                ScheduleVotingResultView(schedule: viewModel.schedule) // 타입이 아니라 인스턴스를 넘겨야 함
            } label: {
                Text("투표 화면 열기")
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .foregroundColor(Constants.Colors.primaryColor)
                    .background(
                        RoundedRectangle(cornerRadius: 14)
                            .fill(Constants.Colors.tintColor)
                            .shadow(color: Color.black.opacity(0.12), radius: 12, x: 0, y: 4)
                    )
            }
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 30)  // ✅ 거의 바닥에 붙여 배치
    }
    
    var body: some View {
        ZStack{
            
            // MARK: - 배경색
            backgroundGradient
            .ignoresSafeArea()
            
            ScrollView(.vertical, showsIndicators: true) {
                VStack(spacing: 0) {
                    
                    // MARK: - 일정제목
                    TitleSection(viewModel.titleText)
                    
                    VStack(spacing: 10) {
                        
                        // MARK: - 예정일자
                        ExpectedDatesSection(viewModel.expectedDateStrings)
                        
                        // MARK: - 투표기간 섹션
                        VStack {
                            Text("투표 일정")
                                .foregroundColor(Constants.Colors.textColor)
                            
                            HStack(alignment: .center, spacing: 16) {
                                // 투표 시작일 박스
                                HStack(spacing: 8) {
                                    Text("\(viewModel.voteStartText)")
                                        .foregroundColor(Constants.Colors.textColor)
                                }
                                .padding(.vertical, 12)
                                .padding(.horizontal, 16)
                                .frame(maxWidth: .infinity)
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(Color(Constants.Colors.primaryColor))
                                )
                                // 투표 마감일 박스
                                HStack(spacing: 8) {
                                    Text("\(viewModel.voteEndText)")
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
                            .padding(16)
                            .background(Color.white)                       // 1) 흰색을 먼저 '평면'에 깔고
                            .clipShape(RoundedRectangle(cornerRadius: 16)) // 2) 모서리 클리핑을 분리
                            .compositingGroup()                            // 4) 카드 자체를 하나의 불투명 그룹으로
                            .shadow(color: Color("#333333").opacity(0.25),
                                    radius: 4,x: 2, y: 2)
                            
                        }
                        .padding(.top)
                        
                        
                        // MARK: - 내용 섹션
                        VStack {
                            Text("일정 내용")
                                .foregroundColor(Constants.Colors.textColor)
                            
                            ZStack(alignment: .topLeading) {
                                if viewModel.descriptionText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                                    Text("내용이 없습니다")
                                        .foregroundColor(.gray)
                                    // ✅ 컨테이너 안에서 좌측 상단 정렬
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        .padding(.top, 12)
                                        .padding(.leading, 16)
                                } else {
                                    Text(viewModel.descriptionText)
                                    // ✅ 컨테이너 안에서 좌측 상단 정렬
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        .padding(.top, 12)
                                        .padding(.leading, 16)
                                    
                                }
                            }
                            // ✅ 컨테이너 자체도 최소 높이와 정렬을 고정
                            .frame(maxWidth: .infinity, minHeight: 150, alignment: .topLeading)
                            .background(Color.white)                       // 1) 흰색을 먼저 '평면'에 깔고
                            .clipShape(RoundedRectangle(cornerRadius: 16)) // 2) 모서리 클리핑을 분리
                            .compositingGroup()                            // 4) 카드 자체를 하나의 불투명 그룹으로
                            .shadow(color: Color("#333333").opacity(0.25),
                                    radius: 4,x: 2, y: 2)
                        }
                        .padding(.top)
                        
                    }
                    
                    // MARK: 액션 버튼들 (다음 화면으로 Push)
                    // 해당 VStack 제거됨
                }
                .padding(.horizontal, 30) // ✅ 내부 섹션도 동일한 좌우 여백 유지
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top) // ✅ 세로 중앙 정렬 방지: 화면 상단부터 시작하도록 고정
                .navigationTitle("조율 일정")
                .navigationBarTitleDisplayMode(.inline)
                .toolbarBackground(Color.white, for: .navigationBar)
                .toolbarColorScheme(.light, for: .navigationBar)
                .padding(.bottom, 100)
            }
            
            // 하단 플로팅 액션바를 본문과 겹치도록 의도적으로 배치하고 거의 바닥에 붙임
            .overlay(alignment: .bottom) { BottomActionBar }
        }
        .toolbar(.hidden, for: .tabBar)
        .customBackButton()
        //스와이프-뒤로 제스처 활성화
        .background(EnableSwipeBack())
//        .hideFloatingTabBar(forNow: false , forNext: true)
        //탭바 숨김
        .hideFloatingTabBarStacked()

    }
    
}
