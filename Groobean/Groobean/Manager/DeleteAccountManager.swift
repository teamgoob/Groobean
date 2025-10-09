//
//  DeleteAccountManager.swift
//  Groobean
//
//  Created by 박선린 on 10/1/25.
//
import Foundation


class DeleteAccountManager: ObservableObject {
    // 값이 바뀌면 SwiftUI 뷰에 자동 반영됨
    @Published var showSheet = false
    @Published var isDeletedAccount: Bool = false
    
    static let shared = DeleteAccountManager()
    private init() {}
}
