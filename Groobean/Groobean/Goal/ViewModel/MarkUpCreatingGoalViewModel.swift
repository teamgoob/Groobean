//
//  ㅇ.swift
//  Groobean
//
//  Created by 박선린 on 9/4/25.
//
import SwiftUI

@Observable
final class MarkUpCreatingGoalViewModel {
    var exText: String = """
    ### 목표 제목(강의 제목)
    ## 1번목표 제목(섹션1)
    # 1번목표 첫번째강의 제목(강의)
    # 1번목표 두번째강의 제목(강의)
    # 1번목표 세번째강의 제목(강의)
    """
    var inputText: String = ""

    var parsedGoal: Goal? = nil   // 파싱 결과 저장
    
    func parse() {
        guard let groupID = AuthManager.shared.currentUserData?.selectedGroupId else { return }
        parsedGoal = MarkupGoalParser.parseGoal(from: inputText, groupId: groupID)
    }
}
