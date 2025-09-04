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
    
    // MARK: - 오늘 출석 정보
    // 출석하기 버튼 선택 시 새로운 출석 정보를 서버에 저장하는 메서드
    func saveAttendanceForToday() async {
        let db = Firestore.firestore()
        // 현재 선택 중인 그룹 ID
        let groupID = AuthManager.shared.currentUserData?.selectedGroupId ?? "testGroupId"
        // 현재 사용자 ID
        let userID = AuthManager.shared.currentUserData?.id ?? "testUserId"
        // 오늘 날짜 출석 정보 생성
        let attendanceData = AttendanceData(userId: userID, groupId: groupID, date: Date())
        
        do {
            // Firestore에 생성한 출석 정보 저장
            try db.collection("groups")
                .document(groupID)
                .collection("attendance")
                .document(attendanceData.documentId)
                .setData(from: attendanceData) { error in
                    guard let error = error else { return }
                    print("DEBUG: Failed to upload attendance data with error \(error.localizedDescription)")
                }
        } catch {
            // Firebase Firestore 출석 정보 업로드 실패 시
            print("DEBUG: Failed to upload attendance data with error \(error.localizedDescription)")
        }
    }
    
    // MARK: - 월간 출석 정보
    // 사용자가 이번 달에 출석한 날짜 세트를 불러오는 메서드
    func loadAttendanceDataForCurrentMonth() async -> Set<Int> {
        let db = Firestore.firestore()
        // 현재 선택 중인 그룹 ID
        let groupID = AuthManager.shared.currentUserData?.selectedGroupId ?? "testGroupId"
        // 현재 사용자 ID
        let userID = AuthManager.shared.currentUserData?.id ?? "testUserId"
        
        // Firebase에 저장된 형태로 조회하기 위해 현재 날짜 연월 문자열 생성
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM"
        let yearMonth = formatter.string(from: Date())
        
        do {
            // 사용자의 이번 달 출석 정보 snapshot
            let snapshot = try await db.collection("groups")
                .document(groupID)
                .collection("attendance")
                .whereField("userId", isEqualTo: userID)
                .whereField("yearMonth", isEqualTo: yearMonth)
                .getDocuments()
            
            // 사용자의 이번 달 출석 날짜 정보를 배열로 불러오기
            let daysArray = try snapshot.documents.compactMap {
                try $0.data(as: AttendanceData.self).day
            }
            
            // 불러온 날짜 배열을 세트로 변환하여 반환
            return Set(daysArray)
        } catch {
            // Firebase Firestore에서 출석 정보 불러오기 실패 시
            print("DEBUG: Failed to load attendance data for current month with error \(error.localizedDescription)")
            return []
        }
    }
    
    // MARK: - 이번 달 출석 순위표
    // 그룹의 이번 달 출석 순위 배열을 불러오는 메서드
    func loadAttendanceRankingForCurrentMonth() async -> [AttendanceMemberListData] {
        let db = Firestore.firestore()
        // 현재 선택 중인 그룹 ID
        let groupID = AuthManager.shared.currentUserData?.selectedGroupId ?? "testGroupId"
        
        // Firebase에 저장된 형태로 조회하기 위해 현재 날짜 연월 문자열 생성
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM"
        let yearMonth = formatter.string(from: Date())
        
        do {
            // 그룹의 이번 달 출석 정보 snapshot
            let snapshot = try await db.collection("groups")
                .document(groupID)
                .collection("attendance")
                .whereField("yearMonth", isEqualTo: yearMonth)
                .getDocuments()
            
            // 멤버별 출석일수 계산을 위한 딕셔너리
            var memberAttendanceDict: [String: AttendanceMemberListData] = [:]
            
            for document in snapshot.documents {
                let attendanceData = try document.data(as: AttendanceData.self)
                // 해당 멤버에 대해 처음 수행하는 경우, 출석일수를 1로 하여 딕셔너리 value 생성
                if memberAttendanceDict[attendanceData.userId] == nil {
                    guard let memberData = await AuthManager.shared.loadUserData(userId: attendanceData.userId) else { continue }
                    memberAttendanceDict[attendanceData.userId] = AttendanceMemberListData(userData: memberData, attendanceCount: 1, rank: 0)
                } else {
                    // 이미 출석일수가 존재하는 경우 출석일수를 증가시킴
                    memberAttendanceDict[attendanceData.userId]?.attendanceCount += 1
                }
            }
            
            // 멤버 리스트에 출석일수에 따른 순위를 매겨 반환
            return getRankedMemberList(by: Array(memberAttendanceDict.values))
        } catch {
            print("DEBUG: Failed to load attendance ranking data with error \(error.localizedDescription)")
            return []
        }
    }
    
    // 출석 정보를 가진 멤버 리스트를 출석한 날짜 수에 따라 정렬한 뒤, 그에 따른 순위를 매겨 반환하는 메서드
    private func getRankedMemberList(by memberList: [AttendanceMemberListData]) -> [AttendanceMemberListData] {
        // 출석 정보를 가진 멤버 리스트를 출석한 날짜 수에 따라 정렬
        var sortedMemberList = memberList.sorted { $0.attendanceCount > $1.attendanceCount }
        
        var currentRank = 1
        var lastAttendCount = -1
        var skipCount = 0
        
        // 출석한 날짜 수가 같은 경우 같은 순위를 가지도록 구현
        for (index, member) in sortedMemberList.enumerated() {
            if member.attendanceCount == lastAttendCount {
                sortedMemberList[index].rank = currentRank
                skipCount += 1
            } else {
                currentRank += skipCount
                sortedMemberList[index].rank = currentRank
                skipCount = 1
                lastAttendCount = member.attendanceCount
            }
        }
        
        return sortedMemberList
    }
    
    // MARK: - 월간 출석 달력
    // 현재 달력에 표시 중인 연월에 출석한 날짜 목록을 반환하는 메서드
    func loadAttendedDaysForSelectedYearMonth(for yearMonth: String) async -> Set<Int> {
        let db = Firestore.firestore()
        // 현재 선택 중인 그룹 ID
        let groupID = AuthManager.shared.currentUserData?.selectedGroupId ?? "testGroupId"
        // 현재 사용자 ID
        let userID = AuthManager.shared.currentUserData?.id ?? "testUserId"
        
        do {
            // 사용자의 해당 월 출석 정보 snapshot
            let snapshot = try await db.collection("groups")
                .document(groupID)
                .collection("attendance")
                .whereField("userId", isEqualTo: userID)
                .whereField("yearMonth", isEqualTo: yearMonth)
                .getDocuments()
            
            // 사용자의 해당 월 출석 날짜 정보를 배열로 불러오기
            let daysArray = try snapshot.documents.compactMap {
                try $0.data(as: AttendanceData.self).day
            }
            
            // 불러온 날짜 배열을 세트로 변환하여 반환
            return Set(daysArray)
        } catch {
            // Firebase Firestore에서 출석 정보 불러오기 실패 시
            print("DEBUG: Failed to load attendance data for selected year month with error \(error.localizedDescription)")
            return []
        }
    }
    
    // MARK: - 특정 날짜에 출석한 멤버 목록 시트 뷰
    // 선택한 날짜에 출석한 멤버 목록을 반환하는 메서드
    func loadMemberListForSelectedDate(in yearMonth: String, on day: Int) async -> [AttendanceCalendarModalData] {
        let db = Firestore.firestore()
        // 현재 선택 중인 그룹 ID
        let groupID = AuthManager.shared.currentUserData?.selectedGroupId ?? "testGroupId"
        
        do {
            // 그룹의 선택한 날짜 출석 정보 snapshot
            let snapshot = try await db.collection("groups")
                .document(groupID)
                .collection("attendance")
                .whereField("yearMonth", isEqualTo: yearMonth)
                .whereField("day", isEqualTo: day)
                .getDocuments()
            
            // 반환을 위한 AttendanceCalendarModalData 타입 배열
            var attendedMemberList: [AttendanceCalendarModalData] = []
            
            // 해당 날짜에 출석한 멤버 ID를 이용해 각 멤버의 UserData를 불러오고, 해당 UserData로 반환할 데이터를 생성하여 배열에 추가
            for document in snapshot.documents {
                let attendanceData = try document.data(as: AttendanceData.self)
                guard let memberData = await AuthManager.shared.loadUserData(userId: attendanceData.userId) else { continue }
                attendedMemberList.append(AttendanceCalendarModalData(userData: memberData))
            }
            
            // 특정 날짜에 출석한 멤버 목록 반환
            return attendedMemberList
        } catch {
            print("DEBUG: Failed to load attendance data for selected date with error \(error.localizedDescription)")
            return []
        }
    }
    
    // MARK: - 사용자 출석 정보 삭제
    // 특정 사용자가 생성한 특정 그룹의 출석 정보를 모두 삭제하는 메서드
    func deleteAttendanceData(userId: String, groupId: String) async {
        let db = Firestore.firestore()
        
        do {
            // 해당 사용자의 선택한 그룹 내 출석 정보 snapshot
            let snapshot = try await db.collection("groups")
                .document(groupId)
                .collection("attendance")
                .whereField("userId", isEqualTo: userId)
                .getDocuments()
            
            // 해당 사용자의 선택한 그룹 내 모든 출석 정보 삭제
            for document in snapshot.documents {
                try await document.reference.delete()
            }
        } catch {
            print("DEBUG: Failed to remove \(userId)'s attendance data from server with error \(error.localizedDescription)")
        }
    }
}
