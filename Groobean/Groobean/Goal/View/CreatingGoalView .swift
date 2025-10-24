//
//  CreatingGoalView .swift
//  Groobean
//
//  Created by 박선린 on 8/14/25.
//

import SwiftUI

struct CreatingGoalView: View {
    @Environment(\.dismiss) var dismiss
    @State var viewModel = CreatingGoalViewModel()
    var updateGoalData: () -> Void
    @State var markup : Bool = false
    var body: some View {
        VStack {
            if !markup {
                ScrollView {
                    VStack {
                        Text("목표 제목")
                            .font(.caption)
                            .foregroundColor(.gray)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.leading, 10)
                            .padding(.top, 10)
                        TextField("목표 제목을 입력해주세요.", text: $viewModel.goalTitle)
                            .font(.title)
                            .fontWeight(.semibold)
                            .foregroundColor(Constants.Colors.textColor)
                            .frame(maxWidth: .infinity)
                            .multilineTextAlignment(.center) // 가운데 정렬
                            .padding(5)
                        Divider()
                            .padding(.horizontal, 10)
                            .padding(.bottom, 50)
                        
                        VStack {
                            ForEach($viewModel.goalSection) { section in
                                HStack {
                                    // 현재 섹션의 "표시용 번호" 계산 (ID → index)
                                    let displayIndex = (viewModel.goalSection.firstIndex(where: { $0.id == section.id }) ?? 0) + 1
                                    TextField("섹션 \(displayIndex) 제목을 입력해주세요", text: section.title)
                                        .font(.system(size: 17))
                                        .foregroundColor(Constants.Colors.textColor)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        .padding(.leading, 10)
                                        .padding(.top, 10)
                                    Button {
                                        if viewModel.goalSection.count > 1 {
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
                                
                                VStack(spacing: 0) {
                                    VStack(spacing: 1) {
                                        ForEach(section.items) { item in
                                            HStack {
                                                TextField("세부 목표", text: item.title)
                                                    .font(.system(size: 14))
                                                    .frame(maxWidth: .infinity)
                                                    .padding(10)
                                                    .padding(.leading, 5)
                                                    .background(Constants.Colors.backgroundColor)
                                                    .foregroundStyle(Constants.Colors.textColor)
                                            }
                                            .background(Constants.Colors.primaryColor)
                                            .overlay {
                                                ZStack {
                                                    HStack {
                                                        Spacer()
                                                        Button {
                                                            viewModel.deleteGoalItem(sectionId: section.id, itemId: item.id)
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
                                        
                                    }
                                    .cornerRadius(Constants.CornerRadius.block)
                                    .background(.clear)
                                    
                                    DashedDivider()
                                    Button {
                                        viewModel.addGoalItem(sectionId: section.id)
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
                                .overlay(RoundedRectangle(cornerRadius: Constants.CornerRadius.longButton).stroke(Constants.Colors.primaryColor, lineWidth: Constants.Sizes.borderLineWidth))
                                .padding(.vertical, 10)
                        }
                        Button {
                            viewModel.createGoal()
                            updateGoalData()
                            dismiss()
                        } label: {
                            Text("목표 등록하기")
                                .font(.headline)
                                .foregroundStyle(Constants.Colors.textColor)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Constants.Colors.primaryColor)
                                .clipShape(RoundedRectangle(cornerRadius: Constants.CornerRadius.longButton))
                                .padding(.vertical, 10)
                        }
                        .padding(.top,30)
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 110)
                }
            } else {
                MarkUpCreatingGoalView(viewModel: $viewModel.markupViewModel)
                    .padding(.bottom, 110)
            }
        }
        .scrollDismissesKeyboard(.interactively)
        .navigationBarBackButtonHidden(true)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbarBackground(Color.white, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "chevron.left")
                        .tint(.black)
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
        .hideFloatingTabBarStacked()
    }
}

#Preview {
    CreatingGoalView(updateGoalData: GoalListViewModel().afterGoalUpdate)
}
