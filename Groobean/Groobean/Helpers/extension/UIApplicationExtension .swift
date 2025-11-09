//
//  UIApplication .swift
//  Groobean
//
//  Created by 박선린 on 9/17/25.
//

import UIKit
import SwiftUI



extension UIApplication {
    /// 현재 First Responder를 내려 키보드를 숨김
    func hideKeyboard() {
        sendAction(#selector(UIResponder.resignFirstResponder),
                   to: nil, from: nil, for: nil)
    }
}

// 아무 영역을 탭했을 때 키보드를 내리는 View 확장
extension View {
    /// 빈 공간 탭 제스처를 동시에 인식하여 키보드를 숨김
    func hideKeyboardOnTapTap() -> some View {
        self.contentShape(Rectangle())
            .simultaneousGesture(
                TapGesture().onEnded {
                    UIApplication.shared.hideKeyboard()
                }
            )
    }
}
