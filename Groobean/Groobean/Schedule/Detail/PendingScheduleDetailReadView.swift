//
//  PendingScheduleDetailView.swift
//  Groobean
//
//  Created by kaeun on 8/29/25.
//
// MARK: - 일정 세부 터치 시 보여주는 읽기 전용 뷰 (관리자용)

import SwiftUI


// MARK: - View (읽기 전용 상세)
struct PendingScheduleDetailView: View {
    // ⬇️ 외부에서 ViewModel 주입 (NavigationLink에서 생성)
    @ObservedObject var viewModel: PendingScheduleDetailViewModel
    @Environment(\.dismiss) private var dismiss  // 화면 닫기용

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
            Text("약속 날짜 후보")
                .foregroundColor(Constants.Colors.textColor)

            VStack(spacing: 12) {
                if dates.isEmpty {
                    Text("등록된 약속 날짜 후보가 없습니다")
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
            // 확정하기: 확정 화면으로 Push
            NavigationLink {
                ConfirmedScheduleView(
                    pendingDocumentId: viewModel.schedule.documentId, // 조율일정의 Firestore 문서 ID
                    title: viewModel.schedule.title,
                    expectedDates: viewModel.schedule.expectedDates,
                    initialContent: viewModel.schedule.description
        ) { finalDate, memo in
                    // 선택적으로 확정된 값(finalDate, memo)을 사용하려면 여기서 사용 가능
                    // ConfirmedScheduleView 내부에서 didConfirmSchedule 노티를 발송하므로
                    // 여기서는 별도 작업 없이 화면만 닫아도 충분함
                    dismiss()
                }
            } label: {
                Text("확정하기")
                    // 공통 플로팅 캡슐 스타일 적용
                    .floatingCapsuleStyle(
                        foreground: Constants.Colors.redColor,
                        background: Constants.Colors.tintColor,
                        cornerRadius: 16
                    )
            }
            
            // 투표 화면 열기: 투표 화면으로 Push
            NavigationLink {
                ScheduleVotingResultView(schedule: viewModel.schedule) // 타입이 아니라 인스턴스를 넘겨야 함
            } label: {
                Text("투표 화면 열기")
                    // 공통 플로팅 캡슐 스타일 적용
                    .floatingCapsuleStyle(
                        foreground: Constants.Colors.primaryColor,
                        background: Constants.Colors.tintColor,
                        cornerRadius: 16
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
                            Text("투표 가능 기간")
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
                                        .stroke(Constants.Colors.primaryColor.opacity(1), lineWidth: 1.5)
                                )
                                
                                Text(" ~ ")
                                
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
                                        .stroke(Constants.Colors.primaryColor.opacity(1), lineWidth: 1.5)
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
                            Text("일정 소개")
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
                                        .padding(.bottom, 12)
                                    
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
                .navigationTitle("조율 중인 일정")
                .navigationBarTitleDisplayMode(.inline)
                .padding(.bottom, 100)
                .onAppear {
                    // 네비게이션 바 하단 구분선(헤어라인) 제거
                    let appearance = UINavigationBarAppearance()
                    appearance.configureWithOpaqueBackground()
                    appearance.backgroundColor = UIColor(Constants.Colors.primaryColor)
                    appearance.shadowColor = .clear
                    appearance.shadowImage = UIImage()

                    UINavigationBar.appearance().standardAppearance = appearance
                    UINavigationBar.appearance().scrollEdgeAppearance = appearance
                    UINavigationBar.appearance().compactAppearance = appearance
                    UINavigationBar.appearance().isTranslucent = false // 네비게이션 바 반투명 효과 비활성화 → 흰 배경 플래시 방지
                }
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
