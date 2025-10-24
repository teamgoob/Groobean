//
//  NextGoalSettingView.swift
//  Groobean
//
//  Created by 박선린 on 8/26/25.
//

import SwiftUI

struct NextGoalSettingView: View {
    @Environment(\.dismiss) var dismiss
    @State var viewModel: NextGoalSettingViewModel
    @State var showAlert = false
    
    var body: some View {
        ScrollView {
            VStack {
                ForEach(viewModel.goal.sectionItems) { section in
                    Text(section.title)
                        .font(.caption)
                        .foregroundColor(.gray)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.leading, 10)
                        .frame(maxWidth: .infinity)
                        .background(Constants.Colors.backgroundColor)
                        .padding(.top, 20)
                    VStack(spacing: 14) {
                        ForEach(section.items) { item in
                                Button {
                                    viewModel.ChangeGroupGoal(itemId: item.id)
                                } label: {
                                    HStack(spacing:1) {
                                        if viewModel.goal.groupGoal == item.id {
                                            Image(systemName: "flag.fill")
                                                .resizable()
                                                .scaledToFit()
                                                .frame(width: 20, height: 20)
                                                .foregroundStyle(Constants.Colors.primaryColor)
                                                .padding(.horizontal, 5)
                                        } else {
                                            Image(systemName: "flag")
                                                .resizable()
                                                .scaledToFit()
                                                .frame(width: 20, height: 20)
                                                .foregroundStyle(.green.opacity(0.6))
                                                .padding(.horizontal, 5)
                                        }
                                        Text(item.title)
                                            .foregroundColor( Constants.Colors.textColor)
                                        Spacer()
                                    }
                                    .padding(.vertical, 5)
                                }
                        }
                    }
                    .padding()
                    .overlay(RoundedRectangle(cornerRadius: 17).stroke(Constants.Colors.primaryColor, lineWidth: Constants.Sizes.borderLineWidth))
                }
            }
            .padding(.horizontal)
            .padding(.bottom, 110)
        }
        .background(EnableSwipeBack())
        .navigationBarBackButtonHidden(true)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbarBackground(Color(Constants.Colors.primaryColor), for: .navigationBar)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                    Button {
                        if viewModel.isChanged() {
                            showAlert = true
                        } else {
                            dismiss()
                        }
                    } label: {
                        Image(systemName: "chevron.left")
                            .foregroundStyle(Constants.Colors.textColor)
                            .font(.system(size: 17, weight: .semibold)) // 아이콘 크기/굵기
                            .frame(width: 36, height: 36)               // 터치 영역 확보
                            .contentShape(Rectangle())                  // 탭 인식 영역 확장
                            .accessibilityLabel("뒤로가기")              // 접근성 라벨
                    }
                    .alert("변경사항 있음", isPresented: $showAlert) {
                        Button("저장 안함", role: .destructive) {
                            print("저장 안함 선택")
                            viewModel.cancelUpdate()
                            dismiss()
                        }
                        Button("저장", role: .cancel) {
                            viewModel.updateGoal()
                            dismiss()
                        }
                    } message: {
                        Text("변경된 내용이 존재합니다.")
                    }
            }
            
            // MARK: - 가운데: 제목 (principal 위치를 사용하면 가운데 정렬)
            ToolbarItem(placement: .principal) {
                // 제목 라벨
                Text(viewModel.goal.title)
                    .font(.headline)          // 제목 폰트
                    .lineLimit(1)             // 한 줄로 제한
                    .truncationMode(.tail)    // 길면 말줄임
                    .accessibilityAddTraits(.isHeader) // 헤더 역할 지정(접근성)
            }
            
            
            ToolbarItem(placement: .topBarTrailing) {
                // 목표 변경 업데이트
                Button {
                    viewModel.updateGoal()
                    } label: {
                        Text("저장")
                            .foregroundStyle(viewModel.isDataChangedValue ? Color(Constants.Colors.redColor) : Color(Constants.Colors.textColor))
                            .fontWeight(viewModel.isDataChangedValue ? .bold : .light) // 아이콘 크기
                            .frame(width: 36, height: 36)               // 터치 영역 확보
                            .contentShape(Rectangle())                  // 탭 인식 영역 확장
                            .accessibilityLabel("저장하기")              // 접근성 라벨
                }
            }
            
        
        }
        .toastMessage(isPresented: $viewModel.updateCompeleted, message: .constant("다음 목표 수정 완료"))
        .hideFloatingTabBarStacked()
    }
}
//
//#Preview {
//    NextGoalSettingView(viewModel: <#NextGoalSettingViewModel#>, updateGoalData: <#() -> Void#>)
//}
