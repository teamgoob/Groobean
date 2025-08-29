//
//  EnableSwipeBack.swift
//  Groobean
//
//  Created by 박선린 on 8/20/25.
//

import SwiftUI
import UIKit

// MARK: - 커스텀네비바(툴바)사용시 pop제스처 활성화
// 사용 방법: 바디 안에서 최상단 뷰에게 모디파이어로 .background(EnableSwipeBack())  추가
struct EnableSwipeBack: UIViewControllerRepresentable {
    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIViewController(context: Context) -> UIViewController {
        let vc = UIViewController()
        // navigationController에 올라간 뒤 접근
        DispatchQueue.main.async {
            if let nav = vc.navigationController,
               let pop = nav.interactivePopGestureRecognizer {
                pop.isEnabled = true
                pop.delegate = context.coordinator
            }
        }
        return vc
    }
    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {}

    final class Coordinator: NSObject, UIGestureRecognizerDelegate {
        func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool { true }
    }
}
