//
//  AttendanceManager.swift
//  Groobean
//
//  Created by 최명수 on 2025/8/22.
//

import SwiftUI
import FirebaseFirestore

// MARK: - AttendanceManager 클래스
// 출석 정보 저장 및 불러오기 메서드 관리
@Observable
final class AttendanceManager {
    // 싱글톤 구현
    static let shared = AttendanceManager()
    
    // 싱글톤 구현을 위한 private initializer
    private init() {}
    
    // 현재 출석 상태를 관리하기 위해 오늘 출석 정보를 확인하는 메서드
    func checkAttendance() async -> Bool {
        let db = Firestore.firestore()
        // 현재 선택 중인 그룹 ID
        let groupID = AuthManager.shared.currentUserData?.selectedGroupId ?? "testGroupId"
        // 현재 사용자 ID
        let userID = AuthManager.shared.currentUserData?.id ?? "testUserId"
        
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM"
        // Firebase에 저장된 형태로 조회하기 위해 현재 날짜 연월 문자열 생성
        let yearMonth = formatter.string(from: Date())
        // Firebase에 저장된 형태로 조회하기 위해 오늘 날짜 저장
        let today = Calendar.current.component(.day, from: Date())
        let docRef = db.collection("groups")
                        .document(groupID)
                        .collection("group-activity")
                        .document("attendance")
                        .collection("attendance-by-person")
                        .document(userID)
                        .collection(yearMonth)
                        .document("days")
        
        do {
            // 사용자의 이번 달 출석 정보를 불러와 오늘 날짜가 있는지 확인
            if let data = try await docRef.getDocument().data(), let days = data["days"] as? [Int] {
                return Set(days).contains(today)
            } else { return false }
        } catch {
            // Firebase Firestore에서 출석 정보 불러오기 실패 시
            print("DEBUG: Failed to load attendance data with error \(error.localizedDescription)")
            return false
        }
    }
    
    // 출석하기 버튼 선택 시 새로운 출석 정보를 서버에 저장하는 메서드
    func saveAttendance() async {
        let db = Firestore.firestore()
        // 현재 선택 중인 그룹 ID
        let groupID = AuthManager.shared.currentUserData?.selectedGroupId ?? "testGroupId"
        // 현재 사용자 ID
        let userID = AuthManager.shared.currentUserData?.id ?? "testUserId"
        
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM"
        // 연월 정보를 이용해 Firebase에 저장하기 위해 현재 날짜 연월 문자열 생성
        let yearMonth = formatter.string(from: Date())
        // 오늘 날짜를 이용해 Firebase에 저장하기 위해 오늘 날짜 저장
        let today = Calendar.current.component(.day, from: Date())
        
        
        do {
            // Firebase Firestore의 groups 컬렉션 내 현재 선택한 groupID를 키 값으로 하는 도큐먼트 선택
            // 도큐먼트 하위 group-activity 컬렉션 내 attendance 도큐먼트 선택
            
            // 1. 도큐먼트 하위 attendance-by-person 컬렉션 내 userID를 키 값으로 하는 도큐먼트 선택
            //    도큐먼트 하위 현재 연월(ex. "2025-08") 컬렉션 내 days 도큐먼트의 배열에 오늘 날짜 추가
            
            try await db.collection("groups")
                        .document(groupID)
                        .collection("group-activity")
                        .document("attendance")
                        .collection("attendance-by-person")
                        .document(userID)
                        .collection(yearMonth)
                        .document("days")
                        .setData([
                            "days": FieldValue.arrayUnion([today])
                        ], merge: true)
            
            // 2. 도큐먼트 하위 attendance-by-date 컬렉션 내 현재 연월(ex. "2025-08")을 키 값으로 하는 도큐먼트 선택
            //    도큐먼트 하위 오늘 날짜(ex. "20") 컬렉션 내 users 도큐먼트의 배열에 userID 추가
            
            try await db.collection("groups")
                        .document(groupID)
                        .collection("group-activity")
                        .document("attendance")
                        .collection("attendance-by-date")
                        .document(yearMonth)
                        .collection("\(today)")
                        .document("users")
                        .setData([
                            "users": FieldValue.arrayUnion([userID])
                        ], merge: true)
            
        } catch {
            // Firebase Firestore 출석 정보 업로드 실패 시
            print("DEBUG: Failed to upload attendance data with error \(error.localizedDescription)")
        }
    }
}
