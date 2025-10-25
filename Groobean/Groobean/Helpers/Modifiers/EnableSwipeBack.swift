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
    @Environment(\.hideFloatingTabBarDepth) private var depth
    @Environment(\.hideFloatingTabBar) private var hideFloatingTabBar

    func makeCoordinator() -> Coordinator {
        Coordinator(depth: depth, hideFloatingTabBar: hideFloatingTabBar)
    }

    func makeUIViewController(context: Context) -> UIViewController {
        let vc = UIViewController()
        // navigationController에 올라간 뒤 접근
        DispatchQueue.main.async {
            if let nav = vc.navigationController,
               let pop = nav.interactivePopGestureRecognizer {
                pop.isEnabled = true
                pop.delegate = context.coordinator
                // 제스처 시작 감지를 위한 타겟 추가
                pop.addTarget(context.coordinator, action: #selector(Coordinator.handleSwipe(_:)))
            }
        }
        return vc
    }
    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {}

    final class Coordinator: NSObject, UIGestureRecognizerDelegate {
        @Binding var depth: Int
        @Binding var hideFloatingTabBar: Bool
        private var didReduceDepth = false

        init(depth: Binding<Int>, hideFloatingTabBar: Binding<Bool>) {
            self._depth = depth
            self._hideFloatingTabBar = hideFloatingTabBar
        }

        func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool { true }

        @objc func handleSwipe(_ gesture: UIGestureRecognizer) {
            guard let panGesture = gesture as? UIPanGestureRecognizer else { return }
            let translationX = panGesture.translation(in: panGesture.view).x
            let velocityX = panGesture.velocity(in: panGesture.view).x

            if gesture.state == .began || gesture.state == .changed {

                // 오른쪽으로 스와이프 중 (velocity > 0)
                if translationX > 20 && velocityX > 0 && !didReduceDepth {
                    // 탭바 올림
                    didReduceDepth = true
                    depth = max(0, depth - 1)
                    if depth == 0 {
                        hideFloatingTabBar = false
                    }
                }

                // 왼쪽으로 방향 전환 (velocity < 0) - 즉시 탭바 내림
                if didReduceDepth && velocityX < -50 {
                    didReduceDepth = false
                    depth += 1
                    hideFloatingTabBar = true
                }

            } else if gesture.state == .ended {
                // 스와이프 종료 시 충분히 이동하지 않았다면 복원
                if didReduceDepth && translationX < 100 {
                    didReduceDepth = false
                    depth += 1
                    hideFloatingTabBar = true
                }

            } else if gesture.state == .cancelled || gesture.state == .failed {
                // 명시적 취소
                if didReduceDepth {
                    didReduceDepth = false
                    depth += 1
                    hideFloatingTabBar = true
                }
            }
        }
    }
}
