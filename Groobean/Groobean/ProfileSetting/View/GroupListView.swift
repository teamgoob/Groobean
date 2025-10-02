//
//  GroupListView.swift
//  Groobean
//
//  Created by 박선린 on 8/4/25.
//

import SwiftUI

struct GroupListView: View {
    @Binding var userData: UserData?
    
    var body: some View {
        ScrollView {
            Button {
                if let userData = userData {
                    userData.groupIds.forEach { print($0) }
                }
            } label: {
                Text("그룹 아이디 확인 하기 버튼, 클릭시 print() 실행")
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(.red)
                    .padding()
                
            }

            Text("그룹 목록")
            Divider()
                .background(Color.gray)
                .padding(.horizontal)
            VStack {
                // MARK: TestCode - 더미데이터에서 그룹 아이디로 그룹 리스트 구현 테스트
            if let userData = userData {
                ForEach(userData.groupIds, id: \.self) { groupId in
                    Button {
                        print("groupId: \(groupId)")
                    } label: {
                        HStack {
                            if let groupInfo = GroupData.dummys[groupId] {
                                Text(groupInfo.name)
                                    .foregroundStyle(Constants.Colors.textColor)
                                Spacer()
                                if userData.id == groupInfo.ownerId {
                                    Text("관리자")
                                        .foregroundStyle(Constants.Colors.textColor)
                                } else {
                                    Text("그룹원")
                                        .foregroundStyle(Constants.Colors.textColor)
                                }
                            }
                        }
                        .background(Constants.Colors.backgroundColor)
                    }

                 }
                }
            }
            .padding(20)
            .padding(.bottom, 110)
            
            Spacer()
                
            
            Button {
                print()
            } label: {
                Text("새 그룹 생성")
                    .font(.title)
                    .fontWeight(.semibold)
                    .foregroundStyle(Constants.Colors.textColor.opacity(0.7))
                    .foregroundStyle(.green)
                    .frame(height: 50)
                    .frame(maxWidth: .infinity)
                    .background(Constants.Colors.primaryColor)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    
            }
            .padding(.horizontal, 20)
            

        }
    }
}

#Preview {
    GroupListView(userData: .constant(UserData.dummy))
}
