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
    @State var isBlankSection : Bool = false
    var body: some View {
        VStack {
            if !markup {
                VStack {
                    ScrollView {
                        VStack {
                            // MARK: - 목표 제목 입력 필드
                            VStack {
                                // 텍스트필드
                                HStack {
                                    TextField("목표 제목을 입력해주세요.", text: $viewModel.goalTitle)
                                        .font(.title2)
                                        .fontWeight(.semibold)
                                        .foregroundStyle(Constants.Colors.textColor)
                                        .multilineTextAlignment(.center) // 가운데 정렬
                                        .padding(5)
                                        .padding(.leading, 15)
                                    Image(systemName: "pencil")
                                        .resizable()
                                        .frame(width: 15, height: 15)
                                        .foregroundStyle(viewModel.goalTitle.isEmpty ? Constants.Colors.lightGrayColor : Constants.Colors.textColor)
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
                            
                            
                            // MARK: - 섹션 및 세부 목표 작성 리스트
                            VStack {
                                ForEach($viewModel.goalSection) { section in
                                    // 섹션 제목 작성 필드
                                    HStack {
                                        // 현재 섹션의 "표시용 번호" 계산 (ID → index)
                                        let displayIndex = (viewModel.goalSection.firstIndex(where: { $0.id == section.id }) ?? 0) + 1
                                        // 텍스트필드
                                        TextField("섹션 \(displayIndex) 제목을 입력해주세요", text: section.title)
                                            .font(.system(size: 17))
                                            .foregroundColor(Constants.Colors.textColor)
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                            .padding(.leading, 10)
                                        // 섹션 삭제 버튼
                                        Button {
                                            if viewModel.goalSection.count > 1 {
                                                viewModel.goalSectionOrderChanging(section: section.wrappedValue, option: .moveUp)
                                            }
                                        } label: {
                                            Image(systemName: "chevron.up")
                                                .resizable()
                                                .frame(width: 13, height: 8)
                                                .foregroundStyle(Constants.Colors.lightGrayColor)
                                        }
                                        Button {
                                            if viewModel.goalSection.count > 1 {
                                                viewModel.goalSectionOrderChanging(section: section.wrappedValue, option: .moveDown)
                                            }
                                        } label: {
                                            Image(systemName: "chevron.down")
                                                .resizable()
                                                .frame(width: 13, height: 8)
                                                .foregroundStyle(Constants.Colors.lightGrayColor)
                                        }
                                        Button {
                                            if viewModel.goalSection.count > 1 {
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
                    }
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
                    // MARK: - 목표 등록 버튼
                    Button {
                        if viewModel.isBlackCheck() == true {
                            isBlankSection = true
                        } else {
                            viewModel.createGoal()
                            updateGoalData()
                            dismiss()
                        }
                    } label: {
                        Text("목표 등록하기")
                            .floatingCapsuleStyle()
                            .padding(.horizontal, 30)
                            .padding(.top, 5)
                            .padding(.bottom)
                    }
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
                    Text(markup ? "기본" : "#마크업")
                        .foregroundStyle(Constants.Colors.textColor)
                }
            }
        }
        .hideFloatingTabBarStacked()
        .toastMessage(isPresented: $isBlankSection, message: .constant("비어있는 항목이 있습니다."))
    }
}

#Preview {
    CreatingGoalView(updateGoalData: GoalListViewModel().afterGoalUpdate)
}
