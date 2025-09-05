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
    @State var markup : Bool = false
    var body: some View {
        VStack {
            if markup {
                MarkUpCreatingGoalView(viewModel: $viewModel.markupViewModel)
            }
            if !markup {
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
                                    Text("섹션 \(displayIndex)")
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        .padding(.leading, 10)
                                        .padding(.top, 10)
                                    Button {
                                        if viewModel.draft.sectionItems.count > 1 {
                                            viewModel.deleteSection(sectionId: section.id)
                                        }
                                    } label: {
                                        Image(systemName: "trash")
                                            .foregroundStyle(.red)
                                            .padding(5)
                                    }
                                    .background(Constants.Colors.backgroundColor)
                                    .padding(.trailing ,15)
                                }
                                
                                VStack(spacing: 0) {
                                    TextField("섹션 제목", text: $section.title)
                                        .multilineTextAlignment(.center) // 가운데 정렬
                                        .font(.title3)
                                        .padding(5) // 내부 여백
                                        .background(Constants.Colors.backgroundColor)
                                        .cornerRadius(10) // ✅ 모서리 둥글게
                                        .padding(.top)
                                    VStack(spacing: 1) {
                                        ForEach($section.items) { $item in
                                            HStack {
                                                TextField("강의 제목", text: $item.title)
                                                    .font(.callout)
                                                    .frame(maxWidth: .infinity)
                                                    .padding(10)
                                                    .background(Constants.Colors.backgroundColor)
                                                    .foregroundStyle(Constants.Colors.textColor)
                                                Button {
                                                    viewModel.deleteGoalItem(sectionId: $section.wrappedValue.id, itemId: $item.wrappedValue.id)
                                                } label: {
                                                    Image(systemName: "minus.circle")
                                                        .foregroundStyle(.red)
                                                        .padding(5)
                                                }
                                            }
                                            .background(Constants.Colors.backgroundColor)
                                        }
                                        
                                        Button {
                                            viewModel.addGoalItem(sectionId: $section.wrappedValue.id)
                                        } label: {
                                            Text("해당 섹션에 강의 추가하기")
                                                .font(.callout)
                                                .frame(maxWidth: .infinity)
                                                .padding(10)
                                                .background(Constants.Colors.backgroundColor)
                                                .foregroundStyle(Constants.Colors.textColor)
                                        }
                                    }
                                    .cornerRadius(12)
                                    .padding(.vertical)
                                    .background(.clear)
                                }
                                .padding(.horizontal)
                                .background(Constants.Colors.primaryColor)
                                .cornerRadius(17)
                            }
                        }
                        .padding(.bottom, 20)
                        
                        
                        Button {
                            viewModel.addSection()
                        } label: {
                            Text("섹션 추가하기")
                                .font(.callout)
                                .foregroundStyle(Constants.Colors.textColor)
                                .frame(maxWidth: .infinity)
                                .padding(10)
                                .background(Constants.Colors.backgroundColor)
                                .overlay(RoundedRectangle(cornerRadius: 10).stroke(Constants.Colors.primaryColor, lineWidth: 2))
                                .padding(.vertical, 10)
                        }
                        Button {
                            viewModel.updateGoal()
                            dismiss()
                        } label: {
                            Text("수정 완료")
                                .font(.headline)
                                .foregroundStyle(Constants.Colors.textColor)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Constants.Colors.primaryColor)
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                                .padding(.vertical, 10)
                        }
                        .padding(.top,30)
                        
                        Button {
                            if viewModel.isChanged() {
                                showCancelAlert = true
                            } else {
                                dismiss()
                            }
                        } label: {
                            Text("취소")
                                .font(.headline)
                                .foregroundStyle(.red)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(.red.opacity(0.1))
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                        }
                        .alert("변경사항", isPresented: $showCancelAlert) {
                            Button("저장 안함", role: .destructive) {
                                viewModel.cancelUpdate()
                                dismiss()
                            }
                            Button("취소", role: .cancel) {
                                print("취소 선택됨")
                            }
                        } message: {
                            Text("변경사항이 저장되지 않았습니다.")
                        }
                        .padding(.top,30)
                    }
                    .padding(.horizontal)
                }
                .scrollDismissesKeyboard(.interactively)
            }
        }
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button {
                    if markup == true {
                        viewModel.markupViewModel.parse()
                        viewModel.convertInstance()
                        if viewModel.isChanged() == true {
                            showCancelAlert = true
                        }
                    } else if !markup && viewModel.isChanged() {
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
                        viewModel.cancelUpdate()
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
                    if markup {
                        viewModel.markupViewModel.parse()
                        viewModel.convertInstance()
                    }
                    if !markup {
                        viewModel.convertMarkupGoal()
                    }
                    withAnimation(.spring(response: 0.1, dampingFraction: 1.8)) {
                        markup.toggle()
                    }
                } label: {
                    Text(markup ? "기본" : "마크업")
                        .foregroundStyle(Constants.Colors.textColor)
                }
            }
        }
    }
}

#Preview {
    GoalAchievementDetailEditingView(viewModel: GoalAchievementDetailEditingViewModel(goal: .constant(Goal.goalDummy1), updateGoalData: GoalListViewModel().afterGoalUpdate))
}

