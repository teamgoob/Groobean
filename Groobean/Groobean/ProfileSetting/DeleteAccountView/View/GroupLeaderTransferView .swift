//
//  GroupLeaderTransferView .swift
//  Groobean
//
//  Created by 박선린 on 10/7/25.
//

import SwiftUI
import FirebaseFirestore
struct GroupLeaderTransferView: View {
    @Environment(\.dismiss) var dismiss
    let groupData: GroupData
    @State var showConfirmAlert = false
    @State var selectedMemberNickName: String = ""
    @State var selectedMemberID: String = ""
    @State var isLoading: Bool = false
    var body: some View {
        ZStack {
            VStack(alignment: .leading, spacing: 16) {
                // 안내 타이틀
                VStack(alignment: .leading, spacing: 1) {
                    Text("그룹장 위임")
                        .font(.title3)
                        .bold()
                    Text("그룹장으로 위임할 멤버를 선택해주세요.")
                        .font(.system(size: 13))
                        .foregroundColor(Constants.Colors.lightGrayColor)
                }
                .padding(.bottom, 8)
                ScrollView {
                    VStack(spacing: 0) {
                        let filteredMembers = groupData.members
                            .filter { $0.value != "탈퇴회원" } // 조건 통과한 항목만
                            .map { ($0.key, $0.value) }
                        ForEach(filteredMembers, id: \.0) { members in
                            if members.0 != AuthManager.shared.currentUser?.uid {
                                VStack(spacing: 0) {
                                    Button {
                                        if selectedMemberNickName == String(members.1), selectedMemberID == String(members.0) {
                                            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                                self.selectedMemberNickName = ""
                                                self.selectedMemberID = ""
                                            }
                                        } else {
                                            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                                self.selectedMemberNickName = String(members.1)
                                                self.selectedMemberID = String(members.0)
                                            }
                                        }
                                    } label: {
                                        HStack {
                                            Text(members.1)
                                                .font(.system(size: 15))
                                                .foregroundStyle(Constants.Colors.textColor)
                                                .lineLimit(1)
                                                .frame(maxWidth: .infinity, alignment: .leading)
                                                .padding(.leading, 3)
                                            Spacer()
                                            
                                            //                                        Button {
                                            //                                            if selectedMemberNickName == String(members.1), selectedMemberID == String(members.0) {
                                            //                                                withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                            //                                                    self.selectedMemberNickName = ""
                                            //                                                    self.selectedMemberID = ""
                                            //                                                }
                                            //                                            } else {
                                            //                                                withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                            //                                                    self.selectedMemberNickName = String(members.1)
                                            //                                                    self.selectedMemberID = String(members.0)
                                            //                                                }
                                            //                                            }
                                            //                                        } label: {
                                            if selectedMemberID == members.0 {
                                                Image(systemName: "circle.fill")
                                                    .foregroundStyle(Constants.Colors.primaryColor)
                                            } else {
                                                Image(systemName: "checkmark.circle")
                                                    .foregroundStyle(Constants.Colors.primaryColor)
                                            }
                                            //                                        }
                                            
                                            
                                            
                                        }
                                        .padding(10)
                                    }//
                                    if let last = filteredMembers.last, filteredMembers.count >= 3 &&
                                        last.0 != members.0 {
                                        Divider()
                                    }
                                    
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                            }
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .overlay(RoundedRectangle(cornerRadius: Constants.CornerRadius.block).stroke(Constants.Colors.primaryColor, lineWidth: Constants.Sizes.borderLineWidth))
                    .padding(5)
                    Spacer()
                }
            }
            .frame(maxWidth: .infinity)
            .padding()
            
            VStack {
                Spacer()
                Button {
                    showConfirmAlert = true
                } label: {
                    Text($selectedMemberNickName.wrappedValue == "" ? "그룹장을 위임할 멤버를 선택해주세요." : "\($selectedMemberNickName.wrappedValue)에게 그룹장 위임")
                        .font(.headline)
                        .foregroundColor(Constants.Colors.textColor)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Constants.Colors.primaryColor)
                        .cornerRadius(Constants.CornerRadius.block)
                        .padding()
                }
            }
        }
        .hideFloatingTabBarStacked()
        .navigationBarBackButtonHidden(true)
        .background(EnableSwipeBack())
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button(action: {
                    dismiss()
                }) {
                    Image(systemName: "chevron.left")
                        .foregroundStyle(Constants.Colors.textColor)
                }
            }
        }
        .alert("정말 위임하시겠습니까?", isPresented: $showConfirmAlert) {
            Button("위임하기", role: .destructive) {
                Task {
                    isLoading = true
                    await groupLeaderTransfer(newOwnerID: selectedMemberID, groupData: groupData)
                    dismiss()
                    isLoading = false
                }

            }
            Button("취소", role: .cancel) { }
        } message: {
            Text("이 멤버에게 그룹장 권한이 이전되며, \n 이후에는 그룹을 관리할 수 없습니다.")
        }
        .fullScreenCover(isPresented: $isLoading) {
            isLoadingView
        }
    }
    
    private func groupLeaderTransfer(newOwnerID: String, groupData: GroupData) async {
        let db = Firestore
            .firestore()
            .collection("groups")
            .document(groupData.id)
        do {
            try await db.updateData([
                        "ownerId": newOwnerID   // 바꿀 필드와 새 값
                    ])
        } catch {
            print("DEBUG: Failed to load current group data with error \(error.localizedDescription)")
        }
    }
    
    var isLoadingView: some View {
        VStack {
            VStack {
                Spacer()
                Image("kongdol")
                    .resizable()
                    .frame(width: 140, height: 140)
                ProgressView()
                Text("그룹장을 위임하고 있습니다...")
                    .font(.headline)
                    .foregroundColor(Constants.Colors.textColor)
                Spacer()
            }
        }
    }
}

#Preview {
    GroupLeaderTransferView(groupData: GroupData(id: "1", name: "1", ownerId: "1", members: ["1": "1"], createdAt: Date()))
}
