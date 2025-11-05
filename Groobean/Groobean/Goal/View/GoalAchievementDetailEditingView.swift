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
                    VStack {
                        // MARK: - 목표 제목 입력 필드
                        VStack {
                            // 텍스트필드
                            HStack {
                                TextField("목표 제목을 입력해주세요.", text: $viewModel.draft.title)
                                    .font(.title2)
                                    .fontWeight(.semibold)
                                    .foregroundStyle(Constants.Colors.textColor)
                                    .multilineTextAlignment(.center) // 가운데 정렬
                                    .padding(5)
                                    .padding(.leading, 15)
                                Image(systemName: "pencil")
                                    .resizable()
                                    .frame(width: 15, height: 15)
                                    .foregroundStyle(viewModel.draft.title.isEmpty ? Constants.Colors.lightGrayColor : Constants.Colors.textColor)
                            }
                            .padding(.horizontal, 10)
                            // 구분선
                            Rectangle()
                                .frame(height: 1)
                                .frame(maxWidth: .infinity)
                                .foregroundStyle(Constants.Colors.textColor)
                        }
                        .padding(.top, 30)
                        .padding(.bottom, 40)
                    }
                    
                    // MARK: - 섹션 및 세부 목표 작성 리스트
                    VStack {
                        ForEach($viewModel.draft.sectionItems) { section in
                            // 섹션 제목 작성 필드
                            HStack {
                                // 현재 섹션의 "표시용 번호" 계산 (ID → index)
                                let displayIndex = (viewModel.draft.sectionItems.firstIndex(where: { $0.id == section.wrappedValue.id }) ?? 0) + 1
                                // 텍스트필드
                                TextField("섹션 \(displayIndex) 제목을 입력해주세요", text: section.title)
                                    .font(.system(size: 17))
                                    .foregroundColor(Constants.Colors.textColor)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(.leading, 10)
                                // 섹션 삭제 버튼
                                Button {
                                    viewModel.goalSectionOrderChanging(section: section.wrappedValue, option: .moveUp)
                                } label: {
                                    Image(systemName: "chevron.up")
                                        .resizable()
                                        .frame(width: 13, height: 8)
                                        .foregroundStyle(Constants.Colors.lightGrayColor)
                                }
                                Button {
                                    viewModel.goalSectionOrderChanging(section: section.wrappedValue, option: .moveDown)
                                } label: {
                                    Image(systemName: "chevron.down")
                                        .resizable()
                                        .frame(width: 13, height: 8)
                                        .foregroundStyle(Constants.Colors.lightGrayColor)
                                }
                                Button {
                                    if viewModel.draft.sectionItems.count > 1 {
                                        viewModel.deleteSection(sectionId: section.id)
                                    }
                                } label: {
                                    Image(systemName: "trash")
                                        .resizable()
                                        .frame(width: 12, height: 12)
                                        .foregroundStyle(Constants.Colors.redColor)
                                }
                            }
                            .padding(.horizontal)
                            
                            VStack(spacing: 0) {
                                VStack(spacing: 1) {
                                    ForEach(section.items) { item in
                                        HStack {
                                            TextField("세부 목표", text: item.title)
                                                .font(.system(size: 14))
                                                .frame(maxWidth: .infinity)
                                                .padding(10)
                                                .background(Constants.Colors.backgroundColor)
                                                .foregroundStyle(Constants.Colors.textColor)
                                            Spacer()
                                            Button {
                                                if section.items.count > 1 {
                                                    viewModel.goalSectionItemsOrderChanging(section: section.wrappedValue, itemId: item.id, option: .moveUp)
                                                }
                                            } label: {
                                                Image(systemName: "chevron.up")
                                                    .resizable()
                                                    .frame(width: 13, height: 8)
                                                    .foregroundStyle(Constants.Colors.lightGrayColor)
                                            }
                                            Button {
                                                if section.items.count > 1 {
                                                    viewModel.goalSectionItemsOrderChanging(section: section.wrappedValue, itemId: item.id, option: .moveDown)
                                                }
                                            } label: {
                                                Image(systemName: "chevron.down")
                                                    .resizable()
                                                    .frame(width: 13, height: 8)
                                                    .foregroundStyle(Constants.Colors.lightGrayColor)
                                            }

                                            Button {
                                                viewModel.deleteGoalItem(sectionId: section.id, itemId: item.id)
                                            } label: {
                                                Image(systemName: "trash")
                                                    .resizable()
                                                    .frame(width: 12, height: 12)
                                                    .foregroundStyle(Constants.Colors.redColor)
                                                    .background(.clear)
                                            }
                                        }
                                        .padding(.horizontal)
                                        .overlay {
                                            ZStack {
                                                VStack {
                                                    Spacer()
                                                    if item.id != section.items.last?.id {
                                                        DashedDivider(dash: [3,2])
                                                            .padding(.horizontal, 16)
                                                    }
                                                }
                                            }
                                        }
                                    }
                                }
                                .cornerRadius(Constants.CornerRadius.block)
                                .background(.clear)
                                
                                DashedDivider(dash: [3,2])
                                    .padding(.horizontal, 16)
                                Button {
                                    viewModel.addGoalItem(sectionId: section.id)
                                } label: {
                                    Image(systemName: "plus.circle")
                                        .foregroundColor(Constants.Colors.primaryColor)
                                        .font(.title2)
                                        .padding(.vertical, 6)
                                }
                            }
                            .cornerRadius(Constants.CornerRadius.block)
                            .overlay {
                                RoundedRectangle(cornerRadius: Constants.CornerRadius.block)
                                    .stroke(Constants.Colors.primaryColor,
                                            lineWidth: Constants.Sizes.borderLineWidth)
                            }
                            .padding(.bottom, 30)
                        }
                    }
                }
                .padding(.horizontal, 30)
                        
//                    Button {
//                        viewModel.addSection()
//                    } label: {
//                        Text("섹션 추가하기")
//                            .font(.system(size: 16))
//                            .foregroundStyle(Constants.Colors.textColor)
//                            .frame(maxWidth: .infinity)
//                            .padding(10)
//                            .background(Constants.Colors.backgroundColor)
//                            .overlay(RoundedRectangle(cornerRadius: Constants.CornerRadius.longButton).stroke(Constants.Colors.primaryColor, lineWidth: Constants.Sizes.borderLineWidth))
//                            .padding(.vertical, 10)
//                    }
                    
//                    HStack {
//                        Button {
//                            if viewModel.isChanged() {
//                                showCancelAlert = true
//                            } else {
//                                dismiss()
//                            }
//                        } label: {
//                            Text("취소")
//                                .font(.headline)
//                                .foregroundStyle(Constants.Colors.redColor)
//                                .frame(maxWidth: .infinity)
//                                .padding()
//                                .background(Constants.Colors.redColor.opacity(0.1))
//                                .clipShape(RoundedRectangle(cornerRadius: 10))
//                                .overlay(RoundedRectangle(cornerRadius: Constants.CornerRadius.longButton).stroke(Constants.Colors.redColor, lineWidth: Constants.Sizes.borderLineWidth))
//                        }
//                        .alert("변경사항", isPresented: $showCancelAlert) {
//                            Button("저장 안함", role: .destructive) {
//                                dismiss()
//                            }
//                            Button("취소", role: .cancel) {
//                                print("취소 선택됨")
//                            }
//                        } message: {
//                            Text("변경사항이 저장되지 않았습니다.")
//                        }
//                        
//                        Button {
//                            viewModel.updateGoal()
//                            dismiss()
//                            updateCompletion()
//                        } label: {
//                            Text("수정 완료")
//                                .font(.headline)
//                                .foregroundStyle(Constants.Colors.textColor)
//                                .frame(maxWidth: .infinity)
//                                .padding()
//                                .background(Constants.Colors.primaryColor)
//                                .clipShape(RoundedRectangle(cornerRadius: Constants.CornerRadius.longButton))
//                                .padding(.vertical, 10)
//                        }
//                    }
//                    .padding(.top, 30)

//                .padding(.bottom, 110)
            }
//            .scrollDismissesKeyboard(.interactively)
            // MARK: - 섹션 추가 버튼
//                    Spacer()
            Button {
                viewModel.addSection()
            } label: {
                HStack {
                    Text("섹션 추가하기")
                        .font(.callout)
                        .foregroundStyle(Constants.Colors.textColor)
                        .padding(.vertical, 10)
                        .padding(.horizontal, 5)
                        .background(Constants.Colors.backgroundColor)
                    Image(systemName: "plus.circle")
                        .resizable()
                        .frame(width: 20, height: 20)
                        .foregroundStyle(Constants.Colors.textColor)
                }
            }
            // 구분선
            Rectangle()
                .frame(height: 1)
                .frame(maxWidth: .infinity)
                .foregroundStyle(Constants.Colors.lightGrayColor)
                .padding(.horizontal, 30)
            
            // MARK: - 목표 취소 및 등록 버튼
            HStack {
                Button {
                    if viewModel.isChanged() {
                        showCancelAlert = true
                    } else {
                        dismiss()
                    }
                } label: {
                    Text("취소")
                        .foregroundColor(Constants.Colors.textColor)
                        .padding(.vertical, 14)
                        .padding(.horizontal, 24)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .fill(Constants.Colors.backgroundColor)
                        )
                        .cornerRadius(16)
                        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Constants.Colors.primaryColor, lineWidth: Constants.Sizes.borderLineWidth))
                        .shadow(color: .black.opacity(0.2), radius: 12, x: 0, y: 6)
                        .shadow(color: .black.opacity(0.08), radius: 2, x: 0, y: 1)
                        .scaleEffect(true ? 0.97 : 1.0)
                        .animation(.easeOut(duration: 0.15), value:  true)
                        .padding(.top, 5)
                        .padding(.bottom)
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
                        .floatingCapsuleStyle()
                        .padding(.top, 5)
                        .padding(.bottom)
                }
            }
            .padding(.horizontal, 30)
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

