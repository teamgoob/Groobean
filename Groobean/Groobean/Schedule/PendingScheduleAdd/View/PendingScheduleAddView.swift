//
//  PendingScheduleAddView.swift
//  Groobean
//
//  Created by kaeun on 8/28/25.
//
//조율일정 화면 전체 컨테이너
import SwiftUI
import Combine


struct PendingScheduleAddView: View {
    
    // 상위 전파 클로저(레거시). 현재는 Firestore 업로드를 우선 사용하므로 미사용.
//    var onAdd: (PendingSchedule) -> Void
    @Environment(\.dismiss) var dismiss
    
    @ObservedObject var formData = PendingScheduleFormViewModel()
    @State private var isEditing = false
    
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
                    PendingScheduleFormView(formData: formData)
                }
                // MARK: - 조율 일정 추가하기 버튼
                .overlay(
                    VStack {
                        Spacer()
                        Button(action: {
                            // Firestore에 즉시 업로드 (FormViewModel 내부에서 setData 수행)
                            formData.addPendingSchedule()
                            
                            // 서버 업로드 트리거 후 화면 닫기
                            dismiss()
                        })
                        {
                            Text("조율 일정 추가 하기")
                        }
                        .floatingCapsuleStyle()
                        .padding()
                        .accessibilityLabel("조율 일정 추가 하기")
                        .accessibilityAddTraits(.isButton)
                    }
                )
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
            // 커스텀 뒤로가기 버튼 적용
            .customBackButton()
            .toolbar(.hidden, for: .bottomBar)
            .scrollContentBackground(.hidden)
            .navigationBarHidden(false)
            
        }
        .toolbar(.hidden, for: .tabBar)
        .hideKeyboardOnTap()
        .hideFloatingTabBar(forNow: false , forNext: true)
        //스와이프-뒤로 제스처 활성화
        .background(EnableSwipeBack())
    }
    
}
