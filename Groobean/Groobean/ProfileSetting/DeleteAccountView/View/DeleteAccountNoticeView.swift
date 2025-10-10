//
//  DeleteAccountNoticeView.swift
//  Groobean
//
//  Created by 박선린 on 10/1/25.
//

import SwiftUI

struct DeleteAccountNoticeView: View {
    @StateObject private var manager = DeleteAccountManager.shared
    var body: some View {
        if manager.isDeletedAccount == false {
            VStack {
                Spacer()
                Image("kongdol")
                    .resizable()
                    .frame(width: 140, height: 140)
                ProgressView()
                Text("회원정보 삭제가 진행 중입니다.")
                    .font(.headline)
                    .foregroundColor(Constants.Colors.textColor)
                Spacer()
            }
        } else if manager.isDeletedAccount == true {
            VStack {
                Spacer()
                Spacer()
                Image("kongdol")
                    .resizable()
                    .frame(width: 140, height: 140)
                
                Text("회원탈퇴가 완료되었습니다.")
                    .font(.headline)
                    .foregroundColor(Constants.Colors.textColor)
                Text("그동안 저희 서비스를 이용해주셔서 감사합니다.")
                    .font(.headline)
                    .foregroundColor(Constants.Colors.textColor)
                Spacer()
                Button {
                    manager.showSheet = false
                } label: {
                    HStack {
                        Text("완료")
                            .font(.headline)
                            .foregroundColor(Constants.Colors.textColor)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Constants.Colors.primaryColor)
                            .cornerRadius(Constants.CornerRadius.longButton)
                    }
                }
                .padding()
                Spacer()
            }
        }
        
        
    }
}

#Preview {
    DeleteAccountNoticeView()
}
