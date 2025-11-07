//
//  PendingScheduleAddView.swift
//  Groobean
//
//  Created by kaeun on 8/28/25.
//
//조율일정 화면 전체 컨테이너
import SwiftUI
import Combine

//PendingSchduleFormView 배경색, 일정 추가 버튼 관련

struct PendingScheduleAddView: View {
    
    @Environment(\.dismiss) var dismiss

    @State private var isEditing = false
    
    
    @StateObject private var viewModel: PendingScheduleAddFormViewModel
    // 메뉴를 수정하지 않고도, 외부에서 groupId를 주입받아 뷰모델을 구성
       init(groupId: String) {
           _viewModel = StateObject(wrappedValue: PendingScheduleAddFormViewModel(groupId: groupId))
       }
    
    var body: some View {
        NavigationStack {
            ZStack {
                // MARK: - 배경색
                LinearGradient(
                    gradient: Gradient(stops: [
                        .init(color: Constants.Colors.primaryColor, location: 0.0),
                        .init(color: Constants.Colors.primaryColor, location: 0.4),
                        .init(color: .white, location: 0.7),
                        .init(color: .white, location: 1.0)
                    ]),
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                // MARK: - UI본문 PendingSchduleFormView
                ScrollView {
                    PendingScheduleFormView(formData: viewModel)
                }
                // MARK: - 조율 일정 추가하기 버튼
                .overlay(
                    VStack {
                        Spacer()
                        Button(action: {
                            // 저장 성공일 때만 화면 닫기
                            Task {
                                let ok = await viewModel.addPendingSchedule()
                                if ok {
                                    // 서버 업로드 성공 시 화면 닫기
                                    dismiss()
                                }
                            }
                        }) {
                            Text("투표 등록 하기")
                        }
                        .disabled(viewModel.isSaving) // 저장 중에만 비활성화하여 검증(Alert)이 동작하도록 함
                        .floatingCapsuleStyle()
                        .padding()
                        .accessibilityLabel("투표 등록 하기")
                        .accessibilityAddTraits(.isButton)
                        .alert(isPresented: Binding<Bool>(
                            get: { viewModel.saveError != nil },
                            set: { _ in viewModel.saveError = nil }
                        )) {
                            Alert(
                                title: Text("저장 실패"),
                                message: Text(viewModel.saveError ?? "알 수 없는 오류"),
                                dismissButton: .default(Text("확인"))
                            )
                        }
                    }
                )
                .overlay(alignment: .top) {
                    if viewModel.isSaving {
                        ProgressView()
                            .padding(12)
                            .background(.ultraThinMaterial, in: Capsule())
                            .padding(.top, 12)
                    }
                }
            }
            .onAppear { //네비게이션바 관련 UI 수정
                let appearance = UINavigationBarAppearance()
                appearance.configureWithOpaqueBackground()
                appearance.backgroundColor = UIColor(Constants.Colors.primaryColor)
                appearance.shadowImage = UIImage()
                appearance.shadowColor = .clear
                UINavigationBar.appearance().standardAppearance = appearance
                UINavigationBar.appearance().scrollEdgeAppearance = appearance
            }
            .navigationTitle("일정 추가하기")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarBackButtonHidden(true)
            .toolbar(.hidden, for: .bottomBar)
            .scrollContentBackground(.hidden)
            .navigationBarHidden(false)
            
        }
        .toolbar(.hidden, for: .tabBar)
        .hideKeyboardOnTap()
        .customBackButton(title: "", color: Constants.Colors.tintColor, hideTabBar: false)
        .manageTabBarDepth(hideOnAppear: true, restoreOnDisappear: true) // 진입 시 숨김, 뒤로가면 복원
        //스와이프-뒤로 제스처 활성화
        .background(EnableSwipeBack())
    }
    
}
