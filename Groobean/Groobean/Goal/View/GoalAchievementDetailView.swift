//
//  GoalAchievementDetailView.swift
//  Groobean
//
//  Created by 박선린 on 8/12/25.
//
import SwiftUI
import Observation

struct GoalAchievementDetailView: View {
    @Environment(\.dismiss) var dismiss
    @State var viewModel: GoalAchievementDetailViewModel
    @State var showAlert = false
    var updateUserProgressData: () -> Void
    var updateGoalData: () -> Void
    
    var body: some View {
        ScrollView {
            LazyVStack {
                ForEach(viewModel.goal.sectionItems) { section in
                    Text(section.title)
                        .font(.caption)
                        .foregroundColor(.gray)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.leading, 10)
                        .background(Constants.Colors.backgroundColor)
                        .padding(.top, 20)
                    VStack(spacing: 14) {
                        ForEach(section.items) { item in
                            HStack(spacing:1) {
                                Button {
                                    viewModel.toggleItemCompletion(itemId: item.id)
                                } label: {
                                    if viewModel.userProgressData.completedItems.contains(item.id) {
                                        Image(systemName: "checkmark.circle.fill")
                                            .resizable()
                                            .scaledToFit()
                                            .frame(width: 20, height: 20)
                                            .foregroundStyle(Constants.Colors.primaryColor)
                                    } else {
                                        Image(systemName: "circle")
                                            .resizable()
                                            .scaledToFit()
                                            .frame(width: 20, height: 20)
                                            .foregroundStyle(.green.opacity(0.6))
                                    }
                                    Text(item.title)
                                        .foregroundColor(viewModel.userProgressData.completedItems.contains(item.id) ? Color(.gray) : Constants.Colors.textColor)
                                    Spacer()
                                    if item.id == viewModel.goal.groupGoal {
                                        Image(systemName: "flag.fill")
                                            .foregroundStyle(.red)
                                    }
                                }
                            }
                            .padding(.vertical, 5)
                            
                            if section.items.last?.id != item.id {
                                Divider()
                                    .padding(.horizontal)
                            }
                        }
                    }
                    .padding()
                    .overlay(RoundedRectangle(cornerRadius: Constants.CornerRadius.block).stroke(Constants.Colors.primaryColor, lineWidth: Constants.Sizes.borderLineWidth))
                }
                .padding(.horizontal)
            }
        .padding(.bottom, 110)
//        .toastMessage(isPresented: $viewModel.updateComplete, message: .constant("업데이트 완료"))
        }
        .background(EnableSwipeBack())
        .navigationBarBackButtonHidden(true)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbarBackground(Color(Constants.Colors.primaryColor), for: .navigationBar)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbarBackground(Color.white, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                    Button {
                        if viewModel.isDataChangedValue {
                            showAlert = true
                        } else {
                            dismiss()
                        }
                    } label: {
                        Image(systemName: "chevron.left")
                            .foregroundStyle(Color(.black))
                            .font(.system(size: 17, weight: .semibold)) // 아이콘 크기/굵기
                            .frame(width: 36, height: 36)               // 터치 영역 확보
                            .contentShape(Rectangle())                  // 탭 인식 영역 확장
                            .accessibilityLabel("뒤로가기")              // 접근성 라벨
                    }
                    .alert("변경사항 있음", isPresented: $showAlert) {
                        Button("저장 안함", role: .destructive) {
                            print("저장 안함 선택")
                            viewModel.cancelChangesUserProgressData()
                            dismiss()
                        }
                        Button("저장", role: .cancel) {
                            viewModel.updateUserProgressData()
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
            
            // MARK: - 가운데: 제목 (principal 위치를 사용하면 가운데 정렬)
            ToolbarItem(placement: .topBarTrailing) {
                // 개인 진도 업데이트
                Button {
                        viewModel.updateUserProgressData()
                } label: {
                    Text("저장")
                        .foregroundStyle(viewModel.isDataChangedValue ? Color(.red) : Color(Constants.Colors.textColor))
                        .fontWeight(viewModel.isDataChangedValue ? .bold : .light) // 아이콘 크기
                        .frame(width: 36, height: 36)               // 터치 영역 확보
                        .contentShape(Rectangle())                  // 탭 인식 영역 확장
                        .accessibilityLabel("저장하기")              // 접근성 라벨
                }
            }
            
            // MARK: - 오른쪽: 메뉴 버튼 (여러 액션을 그 자리에서 펼치기)
            if viewModel.isOwner() { // 그룹장에게만 보이는 버튼
                    ToolbarItem(placement: .topBarTrailing) {
                        // SwiftUI Menu 컴포넌트 사용
                        Menu {
                            NavigationLink {
                                NextGoalSettingView(viewModel: NextGoalSettingViewModel(goal: $viewModel.goal, updateGoalData: updateGoalData))
                            } label: {
                                HStack {
                                    Text("다음 목표 설정")
                                        .font(.caption)
                                        .padding(.leading, 8)
                                    Image(systemName: "flag.fill")
                                        .resizable()
                                        .frame(width: 10, height: 10)
                                        .foregroundStyle(Color.red)
                                }
                                .background(Constants.Colors.backgroundColor)
                                
                            }
                            
                            NavigationLink {
                                GoalAchievementDetailEditingView( viewModel: GoalAchievementDetailEditingViewModel(goal: $viewModel.goal,updateGoalData: updateGoalData)) {
                                    self.viewModel.updateComplete.toggle()
                                }
                            } label: {
                                HStack {
                                    Text("수정하기")
                                        .font(.caption)
                                        .padding(.leading, 8)
                                    Image(systemName: "pencil.slash")
                                        .resizable()
                                        .frame(width: 10, height: 10)
                                        .foregroundStyle(Color.red)
                                }
                                .background(Constants.Colors.backgroundColor)
                                
                            }
                            
                            Button(role: .destructive) {
                                // 삭제 동작
                                viewModel.showDeleteAlert = true
                            } label: {
                                HStack {
                                    Text("삭제하기")
                                        .font(.caption)
                                        .padding(.leading, 8)
                                    Image(systemName: "trash")
                                        .resizable()
                                        .frame(width: 10, height: 10)
                                        .foregroundStyle(Color.red)
                                }
                                .background(Constants.Colors.backgroundColor)
                                
                            }
                        } label: {
                            // 점 3개 아이콘(세로) 모양 (ellipsis를 90도 회전)
                            Image(systemName: "ellipsis")
                                .foregroundStyle(Color(.black))
                                .rotationEffect(.degrees(90))
                                .font(.system(size: 14))
                                .frame(width: 36, height: 36)          // 터치 영역
                                .contentShape(Rectangle())
                                .accessibilityLabel("메뉴")             // 접근성 라벨
                        }
                        .alert("목표 삭제", isPresented: $viewModel.showDeleteAlert) {
                            Button("목표 삭제", role: .destructive) {
                                print("목표 삭제 시작")
                                viewModel.deleteGoal()
                                print("목표 삭제 완료")
                                dismiss()
                                updateGoalData()
                            }
                            Button("취소", role: .cancel) {
                                print("취소 선택됨")
                            }
                        } message: {
                            Text("\(viewModel.goal.title)을 삭제하시겠습니까?")
                        }
                        
                    }
            }
        }
        .toastMessage(isPresented: $viewModel.updateComplete, message: .constant("업데이트 완료"))
        .hideFloatingTabBarStacked()
    }
}

#Preview {
    GoalAchievementDetailView(viewModel: GoalAchievementDetailViewModel(goal: Goal.goalDummy1, userProgressData: .constant(UserGoalProgressModel.dummy1)), updateUserProgressData: GoalListViewModel().updateUserProgressAfterfunc, updateGoalData: GoalListViewModel().afterGoalUpdate)
}

 

