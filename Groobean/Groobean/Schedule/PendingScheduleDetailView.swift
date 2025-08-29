//
//  PendingScheduleDetailView.swift
//  Groobean
//
//  Created by kaeun on 8/29/25.
//

import SwiftUI

// MARK: - ViewModel (읽기 전용)
// ⬇️ 이 화면은 "보기 전용"입니다. 외부에서 주입된 schedule을 화면 표시용 값으로만 가공합니다.
//     편집/저장은 하지 않습니다. (MVVM의 V·VM 분리)
final class PendingScheduleDetailViewModel: ObservableObject {
    // 프로젝트 내 도메인 모델 (예: CoreData/Struct). 외부에서 주입
    let schedule: PendingSchedule

    // 화면 표시용 날짜 포맷터 (한국어 로케일)
    private let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ko_KR")
        f.dateFormat = "yyyy.MM.dd (E)"
        return f
    }()

    init(schedule: PendingSchedule) {
        self.schedule = schedule
    }

    // MARK: - 읽기 전용 표시값들
    var titleText: String { schedule.title }

    // 예정일자들을 오름차순 정렬하여 문자열 배열로 변환
    var expectedDateStrings: [String] {
        schedule.expectedDates.sorted().map { dateFormatter.string(from: $0) }
    }
    // 투표 시작일 (모델이 Date 비옵셔널일 때 바로 포맷)
    var voteStartText: String {
        // ✅ 모델이 Optional이 아니라면 guard-let 사용 불가이므로 바로 포맷팅
        dateFormatter.string(from: schedule.voteStartDate)
    }
    // 투표 마감일 (모델이 Date 비옵셔널일 때 바로 포맷)
    var voteEndText: String {
        dateFormatter.string(from: schedule.voteEndDate)
    }

    var descriptionText: String { schedule.description }
}

// MARK: - View (읽기 전용 상세)
struct PendingScheduleDetailView: View {
    // ⬇️ 외부에서 ViewModel 주입 (NavigationLink에서 생성)
    @ObservedObject var viewModel: PendingScheduleDetailViewModel

    var body: some View {
        VStack(spacing: 0) {
            // 제목 (읽기 전용)
            Text(viewModel.titleText)
                .font(.title2).fontWeight(.semibold)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.top, 8)
                .padding(.horizontal, 30) // ✅ 기존과 동일한 좌우 30 적용

            VStack(alignment: .leading, spacing: 10) {
                // MARK: 예정일자 섹션
                Text("예정일자")
                    .font(.headline)
                if viewModel.expectedDateStrings.isEmpty {
                    Text("등록된 예정일자가 없습니다")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(Array(viewModel.expectedDateStrings.enumerated()), id: \.offset) { _, dateText in
                        HStack(spacing: 8) {
                            Image(systemName: "calendar")
                            Text(dateText)
                            Spacer()
                        }
                        .padding(12)
                        .background(
                            RoundedRectangle(cornerRadius: 10)
                                .fill(Color(.secondarySystemBackground))
                        )
                        // ⬆️ 읽기 전용 뱃지 형태로 렌더링
                    }
                }

                // MARK: 투표 기간 섹션
                Text("투표 기간")
                    .font(.headline)
                    .padding(.top)
                // ✅ 시작/마감이 비옵셔널 Date라면 항상 표시
                HStack(spacing: 8) {
                    Image(systemName: "clock")
                    Text("\(viewModel.voteStartText)  ~  \(viewModel.voteEndText)")
                    Spacer()
                }
                .padding(12)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color(.secondarySystemBackground))
                )

                // MARK: 내용 섹션
                Text("내용")
                    .font(.headline)
                if viewModel.descriptionText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    Text("내용이 없습니다")
                        .foregroundStyle(.secondary)
                } else {
                    Text(viewModel.descriptionText)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(12)
                        .background(
                            RoundedRectangle(cornerRadius: 10)
                                .fill(Color(.secondarySystemBackground))
                        )
                }

                // MARK: 액션 버튼들 (다음 화면으로 Push)
                // 해당 VStack 제거됨
            }
            .padding(.horizontal, 30) // ✅ 내부 섹션도 동일한 좌우 여백 유지
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top) // ✅ 세로 중앙 정렬 방지: 화면 상단부터 시작하도록 고정
        .navigationTitle("조율 일정")
        .navigationBarTitleDisplayMode(.inline)
        // 하단 플로팅 액션바를 본문과 겹치도록 의도적으로 배치하고 거의 바닥에 붙임
        .overlay(alignment: .bottom) {
            // MARK: - 하단 플로팅 액션바 (본문과 겹침 허용, 더 아래로 붙임)
            HStack(spacing: 12) {
                // ✅ 확정하기: 확정 화면으로 Push
                NavigationLink {
                    ConfirmScheduleView()
                } label: {
                    Text("확정하기")
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .foregroundColor(.white)
                        .background(
                            RoundedRectangle(cornerRadius: 14)
                                .fill(Color.red)
                                .shadow(color: Color.black.opacity(0.12), radius: 12, x: 0, y: 4)
                        )
                }

                // ✅ 투표 화면 열기: 투표 화면으로 Push
                NavigationLink {
                    PendingScheduleVotingView(schedule: viewModel.schedule) // 한국어 주석: 타입이 아니라 인스턴스를 넘겨야 함
                } label: {
                    Text("투표 화면 열기")
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .foregroundColor(.white)
                        .background(
                            RoundedRectangle(cornerRadius: 14)
                                .fill(Color.green)
                                .shadow(color: Color.black.opacity(0.12), radius: 12, x: 0, y: 4)
                        )
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 8)  // ✅ 거의 바닥에 붙여 배치
        }
    }
}

// MARK: - 확정 화면 (Push 전용, 임시)
struct ConfirmScheduleView: View {
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        VStack(spacing: 16) {
            Text("확정 화면 (임시)")
                .font(.title3)
            Text("여기에 일정 확정 UI가 들어갈 예정입니다.")
                .foregroundStyle(.secondary)
            Button("완료") {
                // ✅ 임시: 완료 후 이전 화면으로 돌아가기
                dismiss()
            }
            .buttonStyle(.borderedProminent)
        }
        .padding(24)
        .navigationTitle("확정하기")
        .navigationBarTitleDisplayMode(.inline)
    }
}
