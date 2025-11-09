//
//  ConfirmScheduleDetailView.swift
//  Groobean
//
//  Created by kaeun on 10/24/25.
//

import SwiftUI
import FirebaseAuth
import FirebaseFirestore

struct ConfirmedScheduleDetailView: View {
    
    let model: ConfirmedScheduleModel
    @State private var showActionSheet = false
    @State private var goToEdit = false  // 수정 화면으로 네비게이션 푸시 트리거
    
    // 편집 화면 목적지 뷰(의존성 생성 포함)
    private var editDestination: some View {
        // 현재 선택된 그룹 ID를 가져와 편집 뷰모델에 주입
        let groupId = AuthManager.shared.currentUserData?.selectedGroupId ?? ""
        // 싱글톤 레포지토리 인스턴스 사용
        let repo = ConfirmedScheduleRepository.shared as ConfirmedScheduleRepositoryType
        // 편집용 뷰모델 생성
        let vm = ConfirmedScheduleEditViewModel(
            model: model,
            groupId: groupId,
            repository: repo
        )
        // 편집 뷰 반환
        return ConfirmedScheduleDetailEditView(model: model, vm: vm)
    }
    
    var body: some View {
        
        // MARK: - 타이틀
        VStack(spacing: 2) {
            Text(model.title) // 조율일정에서 받아온 타이틀
                .font(.title2).fontWeight(.semibold)
                .foregroundColor(Constants.Colors.primaryColor)
                .frame(maxWidth: .infinity, alignment: .center)
                .lineLimit(1)            // 한 줄로 제한
                .truncationMode(.tail)   // 길면 말줄임표 처리
                .padding(.top, 8)
                .padding(.vertical, 30)
                .padding(.horizontal, 30)
        }
        .background(Color(Constants.Colors.tintColor))
        
        ScrollView{
            
            // MARK: - 약속 날짜
            VStack(alignment: .center, spacing: 8) {
                Text("약속 날짜")
                    .foregroundColor(Constants.Colors.textColor)
                
                // 날짜 표시 행: 좌측 정렬 + 스페이서로 행 자체를 넓힘
                HStack {
                    Spacer()
                    Text(DateFormatter.dateOnly.string(from: model.finalDate))
                        .foregroundColor(Color(Constants.Colors.textColor))
                    Spacer()
                }
                .padding(16)
                .frame(maxWidth: .infinity) // 콘텐츠 행이 가로로 확장되도록 먼저 설정
                .background(
                    // 배경은 확장된 콘텐츠 행에 붙여야 전체 폭을 따라감

                    RoundedRectangle(cornerRadius: 12)
                        .fill(.white)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .strokeBorder(Constants.Colors.tintColor.opacity(1), lineWidth: 2)
                                .shadow(color: Color("#333333").opacity(0.4),
                                        radius: 4,
                                        x: 2,
                                        y: 2)
                        )
                )
            }
            .padding(.top, 16)
            .padding(.horizontal, 30) // 양옆 여백(마진)만 남기고 거의 가득 차도록
            .frame(maxWidth: .infinity, alignment: .leading)
            
            // MARK: - 약속 시간
            VStack(alignment: .center, spacing: 8) {
                Text("약속 시간")
                    .foregroundColor(Constants.Colors.textColor)
                
                // 확정일정 만들때 지정했던 시간
                HStack{
                    Spacer()
                    // 만약 종료 시간까지 설정했다면 종료 시간까지표시
                    Text(ConfirmedTimeFormatter.timeLine(start: model.finalDate, end: model.finalEndDate))
                        .foregroundColor(Color(Constants.Colors.textColor))
                    Spacer()
                }
                .padding()
                .frame(maxWidth: .infinity) // 콘텐츠 행이 가로로 확장되도록 먼저 설정
                .background(
                    // 배경은 확장된 콘텐츠 행에 붙여야 전체 폭을 따라감

                    RoundedRectangle(cornerRadius: 12)
                        .fill(.white)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .strokeBorder(Constants.Colors.tintColor.opacity(1), lineWidth: 2)
                                .shadow(color: Color("#333333").opacity(0.4),
                                        radius: 4,
                                        x: 2,
                                        y: 2)
                        )
                )
            }
            .padding(.top, 16)
            .padding(.horizontal, 30) // 양옆 여백(마진)만 남기고 거의 가득 차도록
            .frame(maxWidth: .infinity, alignment: .leading)
            
            // MARK: - 일정 내용
            VStack(alignment: .center, spacing: 8) {
                Text("일정 내용")
                    .foregroundColor(Constants.Colors.textColor)
                
                // 확정일정 만들때 적었던 내용
                HStack{
                    Spacer()
                    Text(model.description ?? "일정 내용이 없습니다.")
                        .foregroundColor(Color(Constants.Colors.textColor))
                    Spacer()
                }
                .padding()
                .frame(maxWidth: .infinity, minHeight: 100) // 콘텐츠 행이 가로로 확장되도록 먼저 설정
                .background(
                    // 배경은 확장된 콘텐츠 행에 붙여야 전체 폭을 따라감

                    RoundedRectangle(cornerRadius: 12)
                        .fill(.white)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .strokeBorder(Constants.Colors.tintColor.opacity(1), lineWidth: 2)
                                .shadow(color: Color("#333333").opacity(0.4),
                                        radius: 4,
                                        x: 2,
                                        y: 2)
                        )
                )
            }
            .padding(.top, 16)
            .padding(.horizontal, 30) // 양옆 여백(마진)만 남기고 거의 가득 차도록
            .frame(maxWidth: .infinity, alignment: .leading)
            
        }

        .customBackButton(title: "조율 중인 일정", color: Constants.Colors.primaryColor, hideTabBar: false)
        .manageTabBarDepth(hideOnAppear: true, restoreOnDisappear: false) // 진입 시 숨김, 뒤로가기 복원책임없음
        //스와이프-뒤로 제스처 활성화
        .background(EnableSwipeBack())
        // MARK: - 네비게이션 바 그림자 or 헤어라인 삭제
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)

        .toolbar(.hidden, for: .tabBar)
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    showActionSheet = true
                } label: {
                    Image(systemName: "ellipsis")
                        .rotationEffect(.degrees(90)) // 가로 ... → 세로 ⋮ 회전
                        .foregroundColor(Constants.Colors.primaryColor)
                        .fontWeight(.ultraLight)
                }
            }
        }
        .confirmationDialog("옵션", isPresented: $showActionSheet) {
            Button("수정하기") {
                // 시트가 아닌 네비게이션 푸시로 이동
                goToEdit = true
            }
            .foregroundStyle(Color(Constants.Colors.tintColor))
            Button("달력으로 옮기기") {
                print("달력으로 옮기기 선택됨")
            }
            .foregroundStyle(Color(Constants.Colors.tintColor))

            Button("취소", role: .cancel) {}
                .foregroundStyle(Color(Constants.Colors.primaryColor))
                .background(Color(Constants.Colors.tintColor).opacity(0.5))
        }
        // iOS 17+ 권장 API: Boolean 기반 네비게이션 전환
        .navigationDestination(isPresented: $goToEdit) {
            // 편집 화면 목적지
            editDestination
        }
//            .scrollContentBackground(.hidden)
        .navigationBarHidden(false)
        .toolbar(.hidden, for: .bottomBar)
        .toolbarBackground(Color(Constants.Colors.tintColor), for: .navigationBar)
        
    }
    
}
//
//#Preview {
//    ConfirmScheduleDetailView(model: ConfirmedScheduleModel)
//}



// MARK: - 아바타 뷰 (URL이 없으면 기본 이미지)
private struct AvatarView: View {
    let url: URL?
    var body: some View {
        Group {
            if let url {
                AsyncImage(url: url) { image in
                    image.resizable().scaledToFill()
                } placeholder: {
                    ProgressView()
                }
            } else {
                // 기본 이미지: 프로젝트 에셋 또는 SF 심볼
                Image(systemName: "person.crop.circle.fill")
                    .resizable()
                    .scaledToFill()
            }
        }
        .clipShape(Circle())
    }
}

// 데이터 출처(투표 인원 / 그룹 전체)
private enum ParticipantsSource {
    case votes
    case groupAll
}


// MARK: - String nilIfEmpty helper
private extension String {
    /// 공백/개행을 제거했을 때 비어 있으면 nil, 아니면 원본 문자열 반환
    var nilIfEmpty: String? {
        let trimmed = trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : self
    }
}
