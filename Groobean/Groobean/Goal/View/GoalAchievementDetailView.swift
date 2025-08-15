//
//  GoalAchievementDetailView.swift
//  Groobean
//
//  Created by 박선린 on 8/12/25.
//

import SwiftUI

struct GoalAchievementDetailView: View {
    @Environment(\.dismiss) var dismiss
    
    var onUpdateList: () -> Void // dismiss와 함꼐 동작할 클로저(리스트업데이트)
    @State var viewModel: GoalAchievementDetailViewModel
    
    var body: some View {
        ScrollView {
            ForEach(viewModel.goal.sectionItems, id: \.self) { section in
                Text(section.title)
                    .font(.caption)
                    .foregroundColor(.gray)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.leading, 10)
                    .frame(maxWidth: .infinity)
                    .background(Constants.Colors.backgroundColor)
                    .padding(.top, 20)
                VStack {
                    ForEach(section.items) { item in
                        HStack {
                            Button {
                                print("임시함수")
                            } label: {
                                Image(systemName: "circle")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 20, height: 20)
                                    .foregroundStyle(.orange)
                                Text(item.title)
                                    .foregroundColor(Constants.Colors.textColor)
                                Spacer()
                                if item.groupGoal {
                                    Image(systemName: "flag.fill")
                                        .foregroundStyle(.red)
                                }
                            }
                        }
                        .padding(.vertical, 5)
                    }
                }
                .padding()
                .overlay(RoundedRectangle(cornerRadius: 17).stroke(.gray, lineWidth: 3))
            }
            .padding(.horizontal)
        }
        .navigationBarBackButtonHidden(true)
        // iOS 17+ : 상단 바 배경을 보이게/투명도 제어(필요 시 스타일링)
        .toolbarBackground(.visible, for: .navigationBar)     // 네비바 배경 보이기
        .toolbarBackground(Color(.systemBackground), for: .navigationBar) // 배경색 지정
        .toolbar {
            // MARK: - 왼쪽: 뒤로가기 버튼 (필요 시 표시)
            ToolbarItem(placement: .topBarLeading) {
                // hideBackButton == false 인 경우에만 표시
                
                    Button {
                        // 화면을 닫는 동작(네비게이션 스택에서 pop)
                        dismiss()
                    } label: {
                        // 시스템 아이콘 'chevron.left' 사용
                        Image(systemName: "chevron.left")
                            .foregroundStyle(Color(.black))
                            .font(.system(size: 17, weight: .semibold)) // 아이콘 크기/굵기
                            .frame(width: 36, height: 36)               // 터치 영역 확보
                            .contentShape(Rectangle())                  // 탭 인식 영역 확장
                            .accessibilityLabel("뒤로가기")              // 접근성 라벨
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
            
            // MARK: - 오른쪽: 메뉴 버튼 (여러 액션을 그 자리에서 펼치기)
            ToolbarItem(placement: .topBarTrailing) {
                // SwiftUI Menu 컴포넌트 사용
                Menu {
                    // menuItems 배열의 각 항목을 버튼으로 렌더링
                    
                    Button(role: .destructive) {
                        // 삭제 동작
                        viewModel.showDeleteAlert = true
                    } label: {
                        HStack {
                            Text("삭제")
                                .font(.caption)
                                .padding(.leading, 8)
                            Image(systemName: "trash")
                                .resizable()
                                .frame(width: 18, height: 18)
                                .foregroundStyle(Color.red)
                        }
                        .background(Constants.Colors.backgroundColor)
                        
                    }
                } label: {
                    // 점 3개 아이콘(세로) 모양 (ellipsis를 90도 회전)
                    Image(systemName: "ellipsis")
                        .foregroundStyle(Color(.black))
                        .rotationEffect(.degrees(90))
                        .font(.system(size: 18, weight: .semibold))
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
                        onUpdateList()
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
}

//#Preview {
//    GoalAchievementDetailView(goal: Goal.goalDummy1, onUpdateList: GoalListViewModel().fetchGroupGoals)
//}

 
private struct ToolbarMenuItem: Identifiable {
    // ForEach 식별자: 타이틀을 기반으로 간단히 생성
    var id: String { title }
    // 메뉴에 노출할 텍스트
    let title: String
    // SFSymbol 이름(옵션)
    let systemImage: String?
    // 선택 시 실행할 동작
    let action: () -> Void
    
    // 편의 이니셜라이저 (아이콘 없이도 생성 가능)
    init(title: String, systemImage: String? = nil, action: @escaping () -> Void) {
        self.title = title
        self.systemImage = systemImage
        self.action = action
    }
}
