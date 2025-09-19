//
//  StringExtension.swift
//  Groobean
//
//  Created by 박선린 on 9/18/25.
//
import Foundation

extension String {
    /// 문자열이 비어있거나 공백 문자만으로 이루어져 있는지 확인하는 메서드
    var isBlank: Bool {
        return self.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
}
