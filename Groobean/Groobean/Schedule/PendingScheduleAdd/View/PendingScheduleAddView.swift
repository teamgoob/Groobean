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
    
    //상위에 전달하는 클로저
    var onAdd: (PendingSchedule) -> Void
    
    @ObservedObject var formData = PendingScheduleFormViewModel()
    @State private var isEditing = false
    
    @Environment(\.dismiss) private var dismiss
    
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
                            let newSchedule = PendingSchedule(
                                id: UUID(), //모델이 UUID 기반 id를 요구하므로 신규 생성 시 UUID 할당
                                icon: "calendar",
                                title: formData.title,
//                                subtitle: nil,
                                tab: .pending,
                                style: .votePending,
                                expectedDates: formData.expectedDates,
                                voteStartDate: formData.voteStartDate,
                                voteEndDate: formData.voteEndDate,
                                description: formData.description
                            )
                            onAdd(newSchedule)
                            dismiss()
                        }) {
                            Text("조율 일정 추가 하기")
                                .foregroundColor(Constants.Colors.primaryColor)
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(Constants.Colors.tintColor)
                                .cornerRadius(16)
                                .padding(.horizontal, 20)
                                .shadow(radius: 3)
                        }
                        .padding(.bottom, 30)
                        .frame(height: 50)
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
            .modifier(DismissButtonModifier())
            .toolbar(.hidden, for: .bottomBar)
            .scrollContentBackground(.hidden)
            .navigationBarHidden(false)
        }
        .toolbar(.hidden, for: .tabBar)
    }
    
}
