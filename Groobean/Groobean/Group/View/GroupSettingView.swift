//
//  GroupSettingView.swift
//  Groobean
//
//  Created by 최명수 on 2025/9/17.
//

import SwiftUI

// MARK: - 그룹별 설정 뷰
// 특정 그룹에 대한 설정 목록
struct GroupSettingView: View {
    let groupId: String
    var body: some View {
        Text(groupId)
        //  커스텀 뒤로 가기 버튼
            .customBackButton()
    }
}

#Preview {
    GroupSettingView(groupId: "TeamGroobean")
}
