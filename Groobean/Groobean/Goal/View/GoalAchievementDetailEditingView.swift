//
//  GoalAchievementDetailEditingView.swift
//  Groobean
//
//  Created by 박선린 on 8/20/25.
//

import SwiftUI

struct GoalAchievementDetailEditingView: View {
    @Environment(\.dismiss) var dismiss
    @State var viewModel: GoalAchievementDetailEditingViewModel
    @State var showCancelAlert = false
    var updateCompletion: (() -> Void)
    var body: some View {
        VStack {
            ScrollView {
                VStack {
                    Text("목표 제목")
                        .font(.caption)
                        .foregroundColor(.gray)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.leading, 10)
                        .padding(.top, 10)
                    TextField("목표 제목을 입력해주세요.", text: $viewModel.draft.title)
                        .font(.title)
                        .fontWeight(.semibold)
                        .foregroundColor(Constants.Colors.textColor)
                        .frame(maxWidth: .infinity)
                        .multilineTextAlignment(.center) // 가운데 정렬
                        .padding(5)
                    Divider()
                        .padding(.horizontal, 10)
                        .padding(.bottom, 50)
                    ForEach($viewModel.draft.sectionItems) { $section in
                        VStack {
                            HStack {
                                // 현재 섹션의 "표시용 번호" 계산 (ID → index)
                                let displayIndex = (viewModel.draft.sectionItems.firstIndex(where: { $0.id == $section.wrappedValue.id }) ?? 0) + 1
                                TextField("섹션 \(displayIndex) 제목을 입력해주세요", text: $section.title)
                                    .font(.system(size: 17))
                                    .foregroundColor(Constants.Colors.textColor)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(.leading, 10)
                                    .padding(.top, 10)
                                Button {
                                    if viewModel.draft.sectionItems.count > 1 {
                                        viewModel.deleteSection(sectionId: section.id)
                                    }
                                } label: {
                                    Image(systemName: "trash")
                                        .foregroundStyle(Constants.Colors.redColor)
                                        .padding(5)
                                }
                                .background(Constants.Colors.backgroundColor)
                                .padding(.trailing ,15)
                            }
                            
                            VStack(spacing: 0) {                                VStack(spacing: 1) {
                                ForEach($section.items) { $item in
                                    HStack {
                                        TextField("세부 목표", text: $item.title)
                                            .font(.system(size: 14))
                                            .frame(maxWidth: .infinity)
                                            .padding(10)
                                            .padding(.leading, 5)
                                            .background(Constants.Colors.backgroundColor)
                                            .foregroundStyle(Constants.Colors.textColor)
                                    }
                                    .background(Constants.Colors.backgroundColor)
                                    .overlay {
                                        ZStack {
                                            HStack {
                                                Spacer()
                                                Button {
                                                    viewModel.deleteGoalItem(sectionId: $section.wrappedValue.id, itemId: $item.wrappedValue.id)
                                                } label: {
                                                    Image(systemName: "minus.circle")
                                                        .foregroundStyle(Constants.Colors.redColor)
                                                        .padding(5)
                                                        .padding(.trailing, 5)
                                                        .background(.clear)
                                                }
                                            }
                                            VStack {
                                                Spacer()
                                                if item.id != section.items.last?.id {
                                                    Divider()
                                                        .background(Constants.Colors.primaryColor)
                                                }
                                            }
                                        }
                                    }
                                }
                                .cornerRadius(Constants.CornerRadius.block)
                                .background(.clear)
                                
                                DashedDivider()
                                Button {
                                    viewModel.addGoalItem(sectionId: $section.wrappedValue.id)
                                } label: {
                                    Image(systemName: "plus.circle")
                                        .foregroundColor(Constants.Colors.primaryColor)
                                        .font(.title2)
                                        .padding(.vertical, 4)
                                }
                            }
                            .cornerRadius(Constants.CornerRadius.block)
                            .overlay {
                                RoundedRectangle(cornerRadius: Constants.CornerRadius.block)
                                    .stroke(Constants.Colors.primaryColor,
                                            lineWidth: Constants.Sizes.borderLineWidth)
                            }
                            }
                        }
                        .padding(.bottom, 50)
                    }
                        
                        Button {
                            viewModel.addSection()
                        } label: {
                            Text("섹션 추가하기")
                                .font(.system(size: 16))
                                .foregroundStyle(Constants.Colors.textColor)
                                .frame(maxWidth: .infinity)
                                .padding(10)
                                .background(Constants.Colors.backgroundColor)
                                .overlay(RoundedRectangle(cornerRadius: Constants.CornerRadius.longButton).stroke(Constants.Colors.primaryColor, lineWidth: Constants.Sizes.borderLineWidth))
                                .padding(.vertical, 10)
                        }
                    
                    HStack {
                        Button {
                            if viewModel.isChanged() {
                                showCancelAlert = true
                            } else {
                                dismiss()
                            }
                        } label: {
                            Text("취소")
                                .font(.headline)
                                .foregroundStyle(Constants.Colors.redColor)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Constants.Colors.redColor.opacity(0.1))
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                                .overlay(RoundedRectangle(cornerRadius: Constants.CornerRadius.longButton).stroke(Constants.Colors.redColor, lineWidth: Constants.Sizes.borderLineWidth))
                        }
                        .alert("변경사항", isPresented: $showCancelAlert) {
                            Button("저장 안함", role: .destructive) {
                                dismiss()
                            }
                            Button("취소", role: .cancel) {
                                print("취소 선택됨")
                            }
                        } message: {
                            Text("변경사항이 저장되지 않았습니다.")
                        }
                        
                        Button {
                            viewModel.updateGoal()
                            dismiss()
                            updateCompletion()
                        } label: {
                            Text("수정 완료")
                                .font(.headline)
                                .foregroundStyle(Constants.Colors.textColor)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Constants.Colors.primaryColor)
                                .clipShape(RoundedRectangle(cornerRadius: Constants.CornerRadius.longButton))
                                .padding(.vertical, 10)
                        }
                    }
                    .padding(.top, 30)
                }
                .padding(.horizontal)
                .padding(.bottom, 110)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .navigationBarBackButtonHidden(true)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbarBackground(Color.white, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button {
                    if viewModel.isChanged() {
                        showCancelAlert = true
                    } else {
                        dismiss()
                    }
                    
                } label: {
                    Image(systemName: "chevron.left")
                        .tint(.black)
                }
                .alert("변경사항", isPresented: $showCancelAlert) {
                    Button("저장 안함", role: .destructive) {
                        dismiss()
                    }
                    Button("취소", role: .cancel) {
                        print("취소 선택됨")
                    }
                } message: {
                    Text("변경사항이 저장되지 않았습니다.")
                }
            }
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    viewModel.cancelUpdate()
                } label: {
                    Text("취소")
                        .foregroundStyle(Constants.Colors.textColor)
                }
            }
            
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    viewModel.updateGoal()
                    dismiss()
                    updateCompletion()
                } label: {
                    Text("저장")
                        .foregroundStyle(Constants.Colors.textColor)
                }
            }
        }
        .hideFloatingTabBarStacked()
    }
}


#Preview {
    //    GoalAchievementDetailEditingView(viewModel: GoalAchievementDetailEditingViewModel(goal: .constant(Goal.goalDummy1))
}

