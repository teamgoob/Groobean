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
    let original: PendingSchedule
}

// MARK: - ViewModel (읽기 전용)
// ⬇️ 이 화면은 "보기 전용"입니다. 외부에서 주입된 schedule을 화면 표시용 값으로만 가공합니다.
//     편집/저장은 하지 않습니다. (MVVM의 V·VM 분리)
final class PendingScheduleDetailViewModel: ObservableObject {
    // 프로젝트 내 도메인 모델 (예: CoreData/Struct). 외부에서 주입
    let schedule: PendingSchedule
    
    init(schedule: PendingSchedule) {
        self.schedule = schedule
    }
    
    // MARK: - 읽기 전용 표시값들
    var titleText: String { schedule.title }
    
    // 예정일자들을 오름차순 정렬하여 문자열 배열로 변환
    var expectedDateStrings: [String] {
        schedule.expectedDates.sorted().map { DateFormatter.pendingSchedule.string(from: $0) }
    }
    // 투표 시작일 (모델이 Date 비옵셔널일 때 바로 포맷)
    var voteStartText: String {
        // ✅ 모델이 Optional이 아니라면 guard-let 사용 불가이므로 바로 포맷팅
        DateFormatter.pendingSchedule.string(from: schedule.voteStartDate)
    }
    // 투표 마감일 (모델이 Date 비옵셔널일 때 바로 포맷)
    var voteEndText: String {
        DateFormatter.pendingSchedule.string(from: schedule.voteEndDate)
    }
    
    var descriptionText: String { schedule.description }
}

// MARK: - View (읽기 전용 상세)
struct PendingScheduleDetailView: View {
    // ⬇️ 외부에서 ViewModel 주입 (NavigationLink에서 생성)
    @ObservedObject var viewModel: PendingScheduleDetailViewModel
    @Environment(\.dismiss) private var dismiss  // 화면 닫기용
    
    var body: some View {
        ZStack{
            
            // MARK: - 배경색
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
            .ignoresSafeArea()
            
            ScrollView(.vertical, showsIndicators: true) {
                VStack(spacing: 0) {
                    
                    // MARK: - 일정제목
                    Text(viewModel.titleText)
                        .foregroundColor(Constants.Colors.textColor)
                        .font(.title2).fontWeight(.semibold)
                        .multilineTextAlignment(.center) // 줄바꿈 시 정렬
                        .frame(maxWidth: .infinity, alignment: .center) // 프레임 정렬
                        .padding(.top, 8)
                        .padding(.vertical, 30) // 여기서 위아래 패딩 적용
                        .padding(.horizontal, 30) // ✅ 기존과 동일한 좌우 30 적용
                    
                    VStack(spacing: 10) {
                        
                        // MARK: - 예정일자
                        VStack(alignment: .center, spacing: 12) {
                            
                            Text("예정일자")
                                .foregroundColor(Constants.Colors.textColor)
                            VStack(spacing: 12) {
                                if viewModel.expectedDateStrings.isEmpty {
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
                                    ForEach(Array(viewModel.expectedDateStrings.enumerated()), id: \.offset) { _, dateText in
                                        HStack(alignment: .center, spacing: 8) {
                                            Text(dateText)
                                            .foregroundColor(Constants.Colors.textColor)                        }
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
                                    .shadow(color: Color("#333333").opacity(0.25),
                                            radius: 4,
                                            x: 2,
                                            y: 2)
                            )
                        }
                        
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
            }
            
            // 하단 플로팅 액션바를 본문과 겹치도록 의도적으로 배치하고 거의 바닥에 붙임
            .overlay(alignment: .bottom) {
                // MARK: - 하단 플로팅 액션바 (본문과 겹침 허용, 더 아래로 붙임)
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
                                pendingID: viewModel.schedule.id.uuidString,     // 조율일정 식별자 (UUID → String 변환)
                                title: viewModel.schedule.title,      // 제목
                                finalDate: finalDate,                 // 확정된 날짜+시간
                                content: memo,                        // 확정된 내용(메모)
                                original: viewModel.schedule          // 원본 조율일정(필요시 참조)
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
                        ScheduleVotingResultView(schedule: viewModel.schedule) // 한국어 주석: 타입이 아니라 인스턴스를 넘겨야 함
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
        }
        .toolbar(.hidden, for: .tabBar)
    }
    
}
