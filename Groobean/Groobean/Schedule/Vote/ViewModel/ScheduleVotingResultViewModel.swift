//
//  ScheduleResultViewModel.swift
//  Groobean
//
//  Created by kaeun on 9/26/25.
//

import SwiftUI
import FirebaseFirestore

// MARK: - ViewModel (MVVM)
final class ScheduleVotingResultViewModel: ObservableObject {
    // 표시할 날짜들 (하루 단위로 정규화 + 중복 제거 + 오름차순)
    @Published var dates: [Date] = []

    // 슬롯별 투표자 아바타 URL 맵 (날짜별로 보관)
    // key: 하루 기준 날짜(startOfDay), value: 해당 날짜의 슬롯→프로필 URL 배열
    typealias VoterAvatarMap = [TimeSlot: [String]]
    @Published var votersByDate: [Date: VoterAvatarMap] = [:]

    // InlineTimeList에는 특정 날짜의 [TimeSlot: [URL]] 맵만 넘겨야 하므로,
    // 편의 접근자 제공 (없는 경우 빈 맵 반환)
    func votersBySlot(for date: Date) -> VoterAvatarMap {
        let day = Calendar.current.startOfDay(for: date)
        return votersByDate[day] ?? [:]
    }

    // Firestore 날짜 문서 키(예: "yy.MM.dd (E)") 포맷 접근자
    private func dayKeyString(for date: Date) -> String {
        DateFormatter.pendingSchedule.string(from: date)
    }

    // =날짜를 '하루의 시작(자정)'으로 정규화
    private func normalize(_ date: Date) -> Date {
        Calendar.current.startOfDay(for: date)
    }
    
    // 슬롯별 집계 타입 (날짜별로 슬롯→인원수)
    typealias SlotCountMap = [TimeSlot: Int]
    
    // VM 안에 집계 상태 추가
    @Published var voteCountsByDate: [Date: SlotCountMap] = [:]
    
    // 날짜별로 이미 로딩한 적이 있는지 여부 캐시 (증분 로딩용)
    private var loadedAggregateDays = Set<Date>()
    private var loadedVoterDays = Set<Date>()
    
    // Firestore 접근을 뷰모델에서 직접 하지 않고 저장소(Repository)로 위임
    private let repository: ScheduleVoteRepository
    // 한글 주석: 런타임에 식별자(gid/sid)를 주입/갱신할 수 있도록 변경
    @Published var scheduleId: String
    @Published var groupId: String

    // MARK: - 외부에서 그룹/스케줄 ID 안전 주입
    @MainActor
    func setGroupIdIfNeeded(_ newId: String?) {
        let gid = newId?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard !gid.isEmpty else { return }
        if self.groupId.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || self.groupId != gid {
            self.groupId = gid
            #if DEBUG
            print("🟢 [ResultVM] groupId 갱신: \(gid)")
            #endif
        }
    }

    @MainActor
    func setScheduleIdIfNeeded(_ newId: String?) {
        let sid = newId?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard !sid.isEmpty else { return }
        if self.scheduleId.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || self.scheduleId != sid {
            self.scheduleId = sid
            #if DEBUG
            print("🟢 [ResultVM] scheduleId 갱신: \(sid)")
            #endif
        }
    }
    
    // 프로필 URL 캐싱 서비스 (공용 ProfileService 사용)
    private let profileService = ProfileService.shared
    
    
    init(schedule: PendingScheduleModel, groupId: String, repository: ScheduleVoteRepository = FirestoreScheduleVoteRepository.shared) {
        self.repository = repository
        self.scheduleId = schedule.documentId ?? ""
        self.groupId = groupId
        // 시/분이 다른 동일 날짜가 여러 개 들어올 수 있어 '하루' 기준으로 통합
        let cal = Calendar.current
        let normalized = schedule.expectedDates.map { cal.startOfDay(for: $0) }
        let unique = Array(Set(normalized))
        self.dates = unique.sorted()
    }
    
    // MARK: - 증분 로딩: 특정 날짜만 집계/아바타 로딩
    // 뷰에서 날짜가 바뀔 때 필요한 날짜만 로딩하기 위한 보조 메서드
    func ensureData(for date: Date) async {
        await loadAggregate(forDay: date)
        await loadVotersBySlot(forDay: date)
    }

    // 특정 날짜의 집계만 로딩 (이미 로딩했다면 건너뜀)
    func loadAggregate(forDay date: Date) async {
        let day = normalize(date)
        let gid = groupId.trimmingCharacters(in: .whitespacesAndNewlines)
        let sid = scheduleId.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !gid.isEmpty, !sid.isEmpty else {
            print("⚠️ [ResultVM] loadAggregate(forDay:): 빈 ID(gid:'\(gid)' sid:'\(sid)') → 조회 생략")
            return
        }
        // 이미 로딩된 날짜면 스킵
        if loadedAggregateDays.contains(day) { return }
        let map = await repository.fetchAggregatedCounts(groupId: gid, scheduleId: sid, date: day)
        await MainActor.run {
            // 날짜별 집계 맵만 갱신
            self.voteCountsByDate[day] = map
            self.loadedAggregateDays.insert(day)
        }
    }

    // 특정 날짜의 투표자 아바타만 로딩 (이미 로딩했다면 건너뜀)
    func loadVotersBySlot(forDay date: Date) async {
        let day = normalize(date)
        let gid = groupId.trimmingCharacters(in: .whitespacesAndNewlines)
        let sid = scheduleId.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !gid.isEmpty, !sid.isEmpty else {
            print("⚠️ [ResultVM] loadVotersBySlot(forDay:): 빈 ID(gid:'\(gid)' sid:'\(sid)') → 조회 생략")
            return
        }
        // 이미 로딩된 날짜면 스킵
        if loadedVoterDays.contains(day) { return }

        let db = Firestore.firestore()
        let dayKey = dayKeyString(for: day)
        do {
            // 경로: /groups/{groupId}/voteEntries where scheduleId == X AND dayKey == Y
            let col = db.collection("groups").document(gid).collection("voteEntries")
            let snap = try await col
                .whereField("scheduleId", isEqualTo: sid)
                .whereField("dayKey", isEqualTo: dayKey)
                .getDocuments()

            // uid → 해당 uid가 선택한 슬롯들
            var slotsByUID: [String: [TimeSlot]] = [:]
            var allUIDs: [String] = []

            for doc in snap.documents {
                let data = doc.data()
                guard let uid = data["uid"] as? String,
                      let rawSlots = data["slots"] as? [[String: Any]] else { continue }
                let slots = rawSlots.compactMap { TimeSlot.fromDictionary($0) }
                if slots.isEmpty { continue }
                slotsByUID[uid] = slots
                allUIDs.append(uid)
            }

            // uid → url 배치 조회 (그룹 우선)
            let urlMap = await profileService.urls(for: allUIDs, groupId: gid)

            // 슬롯별로 URL 배열 구성
            var map: VoterAvatarMap = [:]
            for (uid, slots) in slotsByUID {
                let url = urlMap[uid] ?? "" // 없으면 빈 문자열로 기본 이미지 처리
                for slot in slots {
                    map[slot, default: []].append(url)
                }
            }

            let safeMap = map
            await MainActor.run {
                self.votersByDate[day] = safeMap
                self.loadedVoterDays.insert(day)
            }
        } catch {
            print("❌ [loadVotersBySlot(forDay:)] \(dayKey) 로드 실패:", error)
            await MainActor.run {
                self.votersByDate[day] = [:]
                self.loadedVoterDays.insert(day)
            }
        }
    }

    // 집계 로딩 메서드(Repository 제거, Firestore 직접 접근)
    // - votes 컬렉션 스키마 가정:
    //   { scheduleId: String, date: Date(자정 정규화), slots: [String] /* TimeSlot.rawValue */ }
    func loadAggregates(for schedule: PendingScheduleModel) async {
        // 왜 바꾸나: 실제 집계 스키마는 /schedules/{scheduleId}/voteAggregates/{dayKey} 이므로,
        // 기존의 top-level "/votes" 쿼리 방식은 0명으로 나옴.
        // 무엇이 달라지나: Repository의 fetchAggregatedCounts를 날짜별로 호출해 정확한 맵을 생성.
        var result: [Date: SlotCountMap] = [:]
        for day in dates { // dates는 이미 startOfDay로 정규화됨
            let map = await repository.fetchAggregatedCounts(groupId: groupId, scheduleId: scheduleId, date: day) // 그룹 경로 사용
            result[day] = map
        }

        // 안전하게 복사본 생성
        let safeResult = result
        
        // 메인 스레드에서 UI 상태 업데이트
        await MainActor.run {
            self.voteCountsByDate = safeResult
        }
    }

    // 한글 주석: 특정 날짜의 집계 카운트를 서버에서 읽어서 캐시에 반영
    func loadAggregates(for date: Date) async {
        let gid = groupId.trimmingCharacters(in: .whitespacesAndNewlines)
        let sid = scheduleId.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !gid.isEmpty, !sid.isEmpty else {
            print("⚠️ [ResultVM] loadAggregates(for:): 빈 ID(gid:'\(gid)' sid:'\(sid)') → 조회 생략")
            return
        }
        let map = await repository.fetchAggregatedCounts(groupId: gid, scheduleId: sid, date: date)
        await MainActor.run {
            self.voteCountsByDate[date] = map
        }
    }

    // MARK: - 실시간 대체: 강제 재로딩(1회 fetch) + 낙관적 갱신

    /// 캐시 여부와 무관하게 해당 날짜의 투표자 아바타 맵을 강제 재로딩
    func reloadVotersBySlot(for date: Date) async {
        let day = normalize(date)
        let gid = groupId.trimmingCharacters(in: .whitespacesAndNewlines)
        let sid = scheduleId.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !gid.isEmpty, !sid.isEmpty else {
            print("⚠️ [ResultVM] reloadVotersBySlot: 빈 ID(gid:'\(gid)' sid:'\(sid)') → 조회 생략")
            return
        }
        let db = Firestore.firestore()
        let dayKey = dayKeyString(for: day)
        do {
            let col = db.collection("groups").document(gid).collection("voteEntries")
            let snap = try await col
                .whereField("scheduleId", isEqualTo: sid)
                .whereField("dayKey", isEqualTo: dayKey)
                .getDocuments()

            var slotsByUID: [String: [TimeSlot]] = [:]
            var allUIDs: [String] = []
            for doc in snap.documents {
                let data = doc.data()
                guard let uid = data["uid"] as? String,
                      let rawSlots = data["slots"] as? [[String: Any]] else { continue }
                let slots = rawSlots.compactMap { TimeSlot.fromDictionary($0) }
                if slots.isEmpty { continue }
                slotsByUID[uid] = slots
                allUIDs.append(uid)
            }

            let urlMap = await profileService.urls(for: allUIDs, groupId: gid)

            var map: VoterAvatarMap = [:]
            for (uid, slots) in slotsByUID {
                let url = urlMap[uid] ?? ""
                for slot in slots {
                    map[slot, default: []].append(url)
                }
            }

            let safeMap = map
            await MainActor.run {
                self.votersByDate[day] = safeMap
            }
        } catch {
            print("⚠️ [reloadVotersBySlot] \(dayKey) 실패:", error)
        }
    }

    // MARK: - 단일 슬롯만 부분 갱신 (voteEntries + ProfileService)
    @MainActor
    func loadVotersFor(slot: TimeSlot, date: Date) async {
        let day = normalize(date)
        // Repository 유틸을 활용해 해당 슬롯에 투표한 uid/썸네일을 조회
        let thumbs = await FirestoreScheduleVoteRepository.shared
            .fetchVotersForSlot(groupId: groupId,
                                scheduleId: scheduleId,
                                date: day,
                                slot: slot)
        // uid만 추출 후 ProfileService 배치 조회 (그룹 우선)
        let uids = thumbs.map { $0.uid }
        let urlMap = await profileService.urls(for: uids, groupId: groupId)

        var currentMap = votersByDate[day] ?? [:]
        currentMap[slot] = uids.compactMap { urlMap[$0] }
        votersByDate[day] = currentMap
    }

    /// 사용자가 방금 투표한 슬롯에 대해, 내 아바타를 즉시 반영(낙관적 갱신)
    func applyOptimisticMyAvatar(for date: Date, slots: Set<TimeSlot>) async {
        let day = Calendar.current.startOfDay(for: date)
        let myUID = AuthManager.shared.currentUserData?.id ?? ""
        let myURL = await profileService.url(for: myUID, groupId: groupId) ?? ""
        
        await MainActor.run {
            var map = self.votersByDate[day] ?? [:]
            for slot in slots {
                var arr = map[slot] ?? []
                // 이미 같은 URL이 있으면 중복 추가하지 않음
                if !arr.contains(myURL) {
                    arr.append(myURL)
                }
                map[slot] = arr
            }
            self.votersByDate[day] = map
        }
    }

    // MARK: - 슬롯별 투표자 아바타 로딩
    // 각 멤버 문서 필드 예:
    // - profileImageUrl: String
    // - slots: [[ "hour": Int, "quarter": Int ]]
    func loadVotersBySlot() async {
        var result: [Date: VoterAvatarMap] = [:]
        let db = Firestore.firestore()
        
        for day in dates {
            let dayKey = dayKeyString(for: day)
            do {
                let membersRef = db
                    .collection("groups").document(groupId)
                    .collection("pendingSchedules").document(scheduleId)
                    .collection("votes").document(dayKey)
                    .collection("members")
                
                let snapshot = try await membersRef.getDocuments()
                var map: VoterAvatarMap = [:]
                
                for doc in snapshot.documents {
                    let data = doc.data()
                    let profileImageUrl = data["profileImageUrl"] as? String
                    let slots = data["slots"] as? [[String: Any]] ?? []
                    
                    // 각 멤버가 투표한 모든 슬롯에 대해 해당 멤버의 아바타 URL을 누적
                    for slotDict in slots {
                        if let slot = TimeSlot.fromDictionary(slotDict) {
                            let urlToAppend = (profileImageUrl?.isEmpty == false) ? profileImageUrl! : ""
                            map[slot, default: []].append(urlToAppend)
                        }
                    }
                }
                
                result[day] = map
            } catch {
                print("❌ [loadVotersBySlot] \(dayKey) 로드 실패:", error)
                // 실패한 날짜는 빈 맵으로라도 저장해 뷰 갱신 일관성 유지
                result[day] = [:]
            }
        }
        
        // Swift 6 동시성 규칙 대응 - 변경 가능한 지역 변수(result)를 캡처하지 않도록
        // 불변 상수 스냅샷(safeResult)을 만든 뒤 MainActor에서 할당
        let safeResult = result
        await MainActor.run {
            self.votersByDate = safeResult        }
    }
    
    
    // 날짜별 나의 선택 슬롯 (하이라이트용) – 뷰가 재생성돼도 유지됨
    @Published var mySelectionsByDate: [Date: Set<TimeSlot>] = [:]
    
    // 한글 주석: 시트에서 선택한 시간대를 저장(이 VM이 보유한 gid/sid 사용)
    func saveMyVotes(for date: Date, slots: Set<TimeSlot>) async {
        let dayKey = Calendar.current.startOfDay(for: date)

        let gid = groupId.trimmingCharacters(in: .whitespacesAndNewlines)
        let sid = scheduleId.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !gid.isEmpty, !sid.isEmpty else {
            print("⚠️ [ResultVM] saveMyVotes(for:slots:): 빈 ID(gid:'\(gid)' sid:'\(sid)') → 저장 생략")
            return
        }
        guard !slots.isEmpty else {
            print("⚠️ [ResultVM] saveMyVotes(for:slots:): 선택 슬롯 없음 → 저장 생략")
            return
        }

        await repository.saveVotes(groupId: gid, scheduleId: sid, date: dayKey, slots: slots)

        await MainActor.run {
            self.mySelectionsByDate[dayKey] = slots
            NotificationCenter.default.post(
                name: .didSubmitVotes,
                object: nil,
                userInfo: ["scheduleId": sid, "groupId": gid]
            )
            #if DEBUG
            print("🟢 [ResultVM] didSubmitVotes posted — gid:\(gid) sid:\(sid) day:\(DateFormatter.pendingSchedule.string(from: dayKey))")
            #endif
        }
    }
    
// 사용 예:
// 1) 화면 진입 시 전체 선로딩이 필요하면:
// Task { await vm.loadAggregates(for: schedule); await vm.loadVotersBySlot() }
//
// 2) 날짜 변경 시 증분 로딩(권장):
// .onChange(of: selectedDate) { newValue in
//     Task { await vm.ensureData(for: newValue) }
// }
//
// 3) 최초 선택 날짜 진입 시:
// .task { await vm.ensureData(for: selectedDate) }
}
