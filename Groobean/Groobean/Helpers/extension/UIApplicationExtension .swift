//
//  UIApplication .swift
//  Groobean
//
//  Created by 박선린 on 9/17/25.
//

import UIKit

extension UIApplication {
    // 키보드 강제 내림
    func hideKeyboard() {
        sendAction(#selector(UIResponder.resignFirstResponder),
                   to: nil, from: nil, for: nil)
    }
}

