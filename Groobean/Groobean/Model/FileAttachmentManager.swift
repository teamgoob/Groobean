//
//  FileAttachmentManager.swift
//  Groobean
//
//  Created by 문주성 on 8/7/25.
//

import Foundation

/// 첨부 파일을 나타내는 모델
struct FileAttachmentManager: Identifiable {
    /// 첨부 파일의 고유 식별자
    let id: UUID
    
    /// 원본 파일 데이터
    let originalData: Data
    
    /// 초기화
    /// - Parameters:
    ///   - id: 첨부 파일의 고유 식별자 (기본값: 새로운 UUID)
    ///   - originalData: 원본 파일 데이터
    init(id: UUID = UUID(), originalData: Data) {
        self.id = id
        self.originalData = originalData
    }
}
