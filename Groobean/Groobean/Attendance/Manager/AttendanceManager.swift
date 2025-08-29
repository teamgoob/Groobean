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
    // 현재 출석 상태를 관리하기 위해 오늘 출석 정보를 확인하는 메서드
    func checkAttendanceForToday() async -> Bool {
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
                        .document(yearMonth)
                        .collection(userID)
                        .document("days")
        
        do {
            // 사용자의 이번 달 출석 정보를 불러와 오늘 날짜가 있는지 확인
            if let data = try await docRef.getDocument().data(), let days = data["days"] as? [Int] {
                return Set(days).contains(today)
            } else { return false }
        } catch {
            // Firebase Firestore에서 출석 정보 불러오기 실패 시
            print("DEBUG: Failed to load attendance data for checking with error \(error.localizedDescription)")
            return false
        }
    }
    
    // 출석하기 버튼 선택 시 새로운 출석 정보를 서버에 저장하는 메서드
    func saveAttendanceForToday() async {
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
            
            // 1. 도큐먼트 하위 attendance-by-person 컬렉션 내 yearMonth를 키 값으로 하는 도큐먼트 선택
            //    도큐먼트 하위 현재 userID 컬렉션 내 days 도큐먼트의 배열에 오늘 날짜 추가
            
            try await db.collection("groups")
                        .document(groupID)
                        .collection("group-activity")
                        .document("attendance")
                        .collection("attendance-by-person")
                        .document(yearMonth)
                        .collection(userID)
                        .document("days")
                        .setData([
                            "days": FieldValue.arrayUnion([today])
                        ], merge: true)
            
            // 하위 컬렉션 이름으로 사용되는 userID의 목록을 저장하기 위해 상위 도큐먼트에 members를 키 값으로 userID 배열 저장
            try await db.collection("groups")
                        .document(groupID)
                        .collection("group-activity")
                        .document("attendance")
                        .collection("attendance-by-person")
                        .document(yearMonth)
                        .setData([
                            "members": FieldValue.arrayUnion([userID])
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
    
    // MARK: - 월간 출석 정보
    // 사용자가 이번 달에 출석한 날짜 세트를 불러오는 메서드
    func loadAttendanceDataForCurrentMonth() async -> Set<Int> {
        let db = Firestore.firestore()
        // 현재 선택 중인 그룹 ID
        let groupID = AuthManager.shared.currentUserData?.selectedGroupId ?? "testGroupId"
        // 현재 사용자 ID
        let userID = AuthManager.shared.currentUserData?.id ?? "testUserId"
        
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM"
        // Firebase에 저장된 형태로 조회하기 위해 현재 날짜 연월 문자열 생성
        let yearMonth = formatter.string(from: Date())
        let docRef = db.collection("groups")
                        .document(groupID)
                        .collection("group-activity")
                        .document("attendance")
                        .collection("attendance-by-person")
                        .document(yearMonth)
                        .collection(userID)
                        .document("days")
        
        do {
            // 사용자의 이번 달 출석 정보를 불러와 세트로 변환하여 반환
            if let data = try await docRef.getDocument().data(), let days = data["days"] as? [Int] {
                return Set(days)
            } else { return [] }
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
        
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM"
        // Firebase에 저장된 형태로 조회하기 위해 현재 날짜 연월 문자열 생성
        let yearMonth = formatter.string(from: Date())
        
        // 해당 월에 출석 정보가 있는 멤버 목록을 불러오기 위한 Document Reference
        let memberDocRef = db.collection("groups")
                        .document(groupID)
                        .collection("group-activity")
                        .document("attendance")
                        .collection("attendance-by-person")
                        .document(yearMonth)
        
        // 출석 순위 정보를 저장하기 위한 배열
        var memberList: [AttendanceMemberListData] = []
        
        do {
            // 해당 월에 출석 정보가 존재하는 멤버 목록 불러오기
            if let data = try await memberDocRef.getDocument().data(), let attendedMemberList = data["members"] as? [String] {
                for attendedMember in attendedMemberList {
                    // 각 멤버의 상세 정보 불러오기
                    guard let memberData = await AuthManager.shared.loadUserData(userId: attendedMember) else { return [] }
                    // 각 멤버의 출석일수 불러오기
                    let attendedDaysDoc = try await db.collection("groups")
                                        .document(groupID)
                                        .collection("group-activity")
                                        .document("attendance")
                                        .collection("attendance-by-person")
                                        .document(yearMonth)
                                        .collection(attendedMember)
                                        .document("days")
                                        .getDocument()
                    let attendedDays = attendedDaysDoc.data()?["days"] as? [Int] ?? []
                    let attendanceCount = attendedDays.count
                    
                    // 멤버 상세 정보와 출석일수를 이용하여 데이터 생성
                    let member = AttendanceMemberListData(id: memberData.id, name: memberData.name, nickname: memberData.nickname, profileImageUrl: memberData.profileImageUrl, attendanceCount: attendanceCount, rank: 0)
                    
                    // 생성한 데이터를 출석 순위 배열에 추가
                    memberList.append(member)
                }
            }
            // 출석 순위 배열을 정렬하고, 순위를 부여하여 반환
            return getRankedMemberList(by: memberList)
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
    // 그룹 내 출석 정보가 존재하는 연월 리스트를 반환하는 메서드
    func loadAvailableYearMonthList() async -> [AttendanceYearMonthData] {
        let db = Firestore.firestore()
        // 현재 선택 중인 그룹 ID
        let groupID = AuthManager.shared.currentUserData?.selectedGroupId ?? "testGroupId"
        do {
            // 그룹 내 출석 정보가 존재하는 연월 정보를 저장하고 있는 Documents 저장
            let yearMonthDocs = try await db.collection("groups")
                                            .document(groupID)
                                            .collection("group-activity")
                                            .document("attendance")
                                            .collection("attendance-by-person")
                                            .getDocuments()
            // documentID를 이용하여 얻은 연월 문자열로 AttendanceYearMonthData 데이터를 생성하여 배열로 반환
            return yearMonthDocs.documents.compactMap { AttendanceYearMonthData(string: $0.documentID) }
        } catch {
            print("DEBUG: Failed to load available year month data with error \(error.localizedDescription)")
            return []
        }
    }
    
    // 현재 사용자가 선택한 연월에 출석한 날짜 목록을 반환하는 메서드
    func loadAttendedDaysForSelectedYearMonth(for yearMonth: String) async -> Set<Int> {
        let db = Firestore.firestore()
        // 현재 선택 중인 그룹 ID
        let groupID = AuthManager.shared.currentUserData?.selectedGroupId ?? "testGroupId"
        // 현재 사용자 ID
        let userID = AuthManager.shared.currentUserData?.id ?? "testUserId"
        let docRef = db.collection("groups")
                        .document(groupID)
                        .collection("group-activity")
                        .document("attendance")
                        .collection("attendance-by-person")
                        .document(yearMonth)
                        .collection(userID)
                        .document("days")
        
        do {
            // 사용자의 선택 연월 출석 정보를 불러와 세트 형태로 변환하여 반환
            if let data = try await docRef.getDocument().data(), let days = data["days"] as? [Int] {
                return Set(days)
            } else { return [] }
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
        let docRef = db.collection("groups")
                        .document(groupID)
                        .collection("group-activity")
                        .document("attendance")
                        .collection("attendance-by-date")
                        .document(yearMonth)
                        .collection("\(day)")
                        .document("users")
        
        // 반환을 위한 AttendanceCalendarModalData 배열
        var memberList: [AttendanceCalendarModalData] = []
        
        do {
            // 선택한 날짜에 출석한 멤버 정보 불러오기
            if let data = try await docRef.getDocument().data(), let members = data["users"] as? [String] {
                // 불러온 멤버 정보를 이용하여 AttendanceCalendarModalData 데이터를 생성하여 배열에 추가
                for member in members {
                    guard let memberData = await AuthManager.shared.loadUserData(userId: member) else { return [] }
                    memberList.append(AttendanceCalendarModalData(id: memberData.id, name: memberData.name, nickname: memberData.nickname, profileImageUrl: memberData.profileImageUrl))
                }
                return memberList
            } else { return [] }
        } catch {
            // Firebase Firestore에서 출석 정보 불러오기 실패 시
            print("DEBUG: Failed to load attendance data for selected date with error \(error.localizedDescription)")
            return []
        }
    }
    
    // MARK: - 사용자 출석 정보 삭제
    // 특정 사용자가 생성한 특정 그룹의 출석 정보를 모두 삭제하는 메서드
    func deleteAttendanceData(userId: String, groupId: String) async {
        let db = Firestore.firestore()
        
        // 1. attendance-by-person 삭제
        // attendance-by-person 컬렉션까지의 경로
        let attendanceByPersonRef = db.collection("groups")
                                .document(groupId)
                                .collection("group-activity")
                                .document("attendance")
                                .collection("attendance-by-person")
        
        do {
            // attendance-by-person 하위 도큐먼트 모음
            let yearMonthSnapshot = try await attendanceByPersonRef.getDocuments()
            print(yearMonthSnapshot.count)
            for yearMonthDoc in yearMonthSnapshot.documents {
                // 각각의 도큐먼트 ID 얻기
                let yearMonth = yearMonthDoc.documentID
                // members 배열에서 userID 삭제
                try await attendanceByPersonRef.document(yearMonth).updateData(["members": FieldValue.arrayRemove([userId])])
                
                // userID 컬렉션의 도큐먼트 모두 삭제
                let daysRef = attendanceByPersonRef.document(yearMonth).collection(userId).document("days")
                try await daysRef.delete()
            }
        } catch {
            print("DEBUG: Failed to remove userID from attendance-by-person data with error \(error.localizedDescription)")
        }
        
        // 2. attendance-by-date 삭제
        // attendance-by-date 컬렉션까지의 경로
        let attendanceByDateRef = db.collection("groups")
            .document(groupId)
            .collection("group-activity")
            .document("attendance")
            .collection("attendance-by-date")
        
        do {
            // attendance-by-date 하위 도큐먼트 모음
            let monthSnapshot = try await attendanceByDateRef.getDocuments()
            print(monthSnapshot.count)
            for monthDoc in monthSnapshot.documents {
                // 각각의 도큐먼트 ID 얻기
                let month = monthDoc.documentID
                let daysRef = attendanceByDateRef.document(month)
                print(month)
                // 모든 날짜에 대해 반복 수행
                for day in 1...31 {
                    let dayString = String(format: "%02d", day)
                    // 연월 도큐먼트 하위 날짜 컬렉션의 users 도큐먼트에 접근
                    let usersRef = daysRef.collection(dayString).document("users")
                    // 해당 날짜 컬렉션이 존재하지 않는 경우, 건너뛰기
                    guard let _ = try await usersRef.getDocument().data() else { continue }
                    // 해당 날짜 컬렉션이 존재하는 경우, users 도큐먼트의 users 배열에서 userId 삭제
                    try await usersRef.updateData(["users": FieldValue.arrayRemove([userId])])
                    print("dd: \(dayString)")
                }
            }
        } catch {
            print("!!!!!!!!!!!!!!")
            print("DEBUG: Failed to remove userID from attendance-by-date data with error \(error.localizedDescription)")
        }
    }
}
