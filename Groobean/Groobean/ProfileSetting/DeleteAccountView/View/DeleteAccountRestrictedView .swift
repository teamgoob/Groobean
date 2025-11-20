//
//  DeleteAccountRestrictedView .swift
//  Groobean
//
//  Created by 박선린 on 10/7/25.
//

import SwiftUI
import FirebaseFirestore

struct DeleteAccountRestrictedView: View {
    @Binding var isOwnerGroups: [GroupData]
    @State var showAutoLeaderTransfer: Bool = false
    @State var showManualLeaderTransfer: Bool = false
    
    @State var randomTransferGroupOwnerTapped: Bool = false
    @State var selectedGroup: GroupData?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // 안내 타이틀
            VStack(alignment: .leading, spacing: 1) {
                Text("그룹장 위임 안내")
                    .font(.title3)
                    .bold()
                Text("그룹장인 그룹이 존재합니다. 아래 그룹의 그룹장 위임 후 진행해주세요.")
                    .font(.system(size: 13))
                    .foregroundColor(Constants.Colors.lightGrayColor)
                Text("그룹원이 그룹장 본인 한명인 경우 그룹 삭제를 진행해주세요.")
                    .font(.system(size: 13))
                    .foregroundColor(Constants.Colors.lightGrayColor)
            }
            .padding(.bottom, 8)
            VStack(spacing: 0) {
                ForEach(isOwnerGroups) { group in
                    VStack(spacing: 0) {
                        HStack {
                            Text(group.name)
                                .font(.system(size: 15))
                                .lineLimit(1)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.leading, 3)
                            Spacer()
                            
                            if (group.members.filter { $0.value != "탈퇴회원" }
                                .map { $0.key }.count >= 2) {
                                Button {
                                    selectedGroup = group
                                    randomTransferGroupOwnerTapped.toggle()
                                    // randomTransferGroupOwner(group)
                                } label: {
                                    Text("자동위임")
                                        .foregroundStyle(Constants.Colors.textColor)
                                        .font(.system(size: 13))
                                        .padding(.horizontal)
                                        .padding(.vertical, 5)
                                        .background(Constants.Colors.primaryColor)
                                        .cornerRadius(Constants.CornerRadius.smallButton)
                                }
                                .alert("정말 자동으로 위힘하시겠습니까?", isPresented: $randomTransferGroupOwnerTapped) {
                                    Button("위임", role: .destructive) {
                                        if let groupData = selectedGroup {
                                            randomTransferGroupOwner(groupData)
                                            selectedGroup = nil
                                            if let index = isOwnerGroups.firstIndex(where: { $0.id == groupData.id }) {
                                                isOwnerGroups.remove(at: index)
                                            }
                                        }
                                    }
                                    Button("취소", role: .cancel) { }
                                } message: {
                                    Text("탈퇴 후에는 계정을 복구할 수 없습니다.")
                                }
                                
                                
                                NavigationLink {
                                    GroupLeaderTransferView(groupData: group)
                                } label: {
                                    Text("수동위임")
                                        .foregroundStyle(Constants.Colors.textColor)
                                        .font(.system(size: 13))
                                        .padding(.horizontal)
                                        .padding(.vertical, 5)
                                        .background(Constants.Colors.primaryColor)
                                        .cornerRadius(Constants.CornerRadius.smallButton)
                                }
                            } else {
                                Text("위임 불가능한 그룹")
//                                    .foregroundStyle(Constants.Colors.textColor)
                                    .foregroundStyle(Constants.Colors.redColor)
                                    .font(.system(size: 13))
                                    .padding(.horizontal)
                                    .padding(.vertical, 5)
//                                    .background(Constants.Colors.redColor)
                                    .cornerRadius(Constants.CornerRadius.smallButton)
                            }
                        }
                        .padding(10)
                        if isOwnerGroups.last?.id != group.id {
                            Divider()
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    
                }
            }
            .overlay(RoundedRectangle(cornerRadius: Constants.CornerRadius.block).stroke(Constants.Colors.primaryColor, lineWidth: Constants.Sizes.borderLineWidth))
        }
        .hideFloatingTabBarStacked()
        .frame(maxWidth: .infinity)
        .padding()
    }
    
    func randomTransferGroupOwner(_ groupData: GroupData) {
        Task {
            let activeUserIDs = groupData.members.filter { $0.value != "탈퇴회원" }
                .map { $0.key }
            guard activeUserIDs.count >= 2  else { return }
            let newOwner = activeUserIDs.randomElement() ?? ""
            let db = Firestore
                .firestore()
                .collection("groups")
                .document(groupData.id)
            do {
                try await db.updateData([
                            "ownerId": newOwner   // 바꿀 필드와 새 값
                        ])
                        print("✅ 그룹장이 성공적으로 변경되었습니다.")
                for (index, isOwnerGroupData) in isOwnerGroups.enumerated() {
                    if isOwnerGroupData.id == groupData.id {
                        self.isOwnerGroups.remove(at: index)
                    }
                }
                
            } catch {
                print("DEBUG: Failed to load current group data with error \(error.localizedDescription)")
            }
        }
    }
}
//
//#Preview {
//    DeleteAccountRestrictedView(isOwnerGroups: [GroupData(id: "1", name: "1", ownerId: "1", members: ["1": "1"], createdAt: Date()), GroupData(id: "2", name: "2", ownerId: "2", members: ["1": "2"], createdAt: Date())])
//}
