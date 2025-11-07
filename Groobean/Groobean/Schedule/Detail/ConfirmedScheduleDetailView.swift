//
//  ConfirmScheduleDetailView.swift
//  Groobean
//
//  Created by kaeun on 10/24/25.
//

import SwiftUI
import FirebaseAuth
import FirebaseFirestore

struct ConfirmedScheduleDetailView: View {
    
    let model: ConfirmedScheduleModel
    
    var body: some View {
        
        // MARK: - 타이틀
        VStack(spacing: 2) {
            Text(model.title) // 조율일정에서 받아온 타이틀
                .font(.title2).fontWeight(.semibold)
                .foregroundColor(Constants.Colors.primaryColor)
                .frame(maxWidth: .infinity, alignment: .center)
                .lineLimit(1)            // 한 줄로 제한
                .truncationMode(.tail)   // 길면 말줄임표 처리
                .padding(.top, 8)
                .padding(.vertical, 30)
                .padding(.horizontal, 30)
        }
        .background(Color(Constants.Colors.tintColor))
        
        ScrollView{
            
            // MARK: - 약속 날짜
            VStack(alignment: .center, spacing: 8) {
                Text("약속 날짜")
                    .foregroundColor(Constants.Colors.textColor)
                
                // 날짜 표시 행: 좌측 정렬 + 스페이서로 행 자체를 넓힘
                HStack {
                    Spacer()
                    Text(DateFormatter.dateOnly.string(from: model.finalDate))
                        .foregroundColor(Color(Constants.Colors.textColor))
                    Spacer()
                }
                .padding(16)
                .frame(maxWidth: .infinity) // 콘텐츠 행이 가로로 확장되도록 먼저 설정
                .background(
                    // 배경은 확장된 콘텐츠 행에 붙여야 전체 폭을 따라감

                    RoundedRectangle(cornerRadius: 12)
                        .fill(.white)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .strokeBorder(Constants.Colors.tintColor.opacity(1), lineWidth: 2)
                                .shadow(color: Color("#333333").opacity(0.4),
                                        radius: 4,
                                        x: 2,
                                        y: 2)
                        )
                )
            }
            .padding(.top, 16)
            .padding(.horizontal, 30) // 양옆 여백(마진)만 남기고 거의 가득 차도록
            .frame(maxWidth: .infinity, alignment: .leading)
            
            // MARK: - 약속 시간
            VStack(alignment: .center, spacing: 8) {
                Text("약속 시간")
                    .foregroundColor(Constants.Colors.textColor)
                
                // 확정일정 만들때 지정했던 시간
                HStack{
                    Spacer()
                    // 만약 종료 시간까지 설정했다면 종료 시간까지표시
                    Text(ConfirmedTimeFormatter.timeLine(start: model.finalDate, end: model.finalEndDate))
                        .foregroundColor(Color(Constants.Colors.textColor))
                    Spacer()
                }
                .padding()
                .frame(maxWidth: .infinity) // 콘텐츠 행이 가로로 확장되도록 먼저 설정
                .background(
                    // 배경은 확장된 콘텐츠 행에 붙여야 전체 폭을 따라감

                    RoundedRectangle(cornerRadius: 12)
                        .fill(.white)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .strokeBorder(Constants.Colors.tintColor.opacity(1), lineWidth: 2)
                                .shadow(color: Color("#333333").opacity(0.4),
                                        radius: 4,
                                        x: 2,
                                        y: 2)
                        )
                )
            }
            .padding(.top, 16)
            .padding(.horizontal, 30) // 양옆 여백(마진)만 남기고 거의 가득 차도록
            .frame(maxWidth: .infinity, alignment: .leading)
            
            // MARK: - 일정 내용
            VStack(alignment: .center, spacing: 8) {
                Text("일정 내용")
                    .foregroundColor(Constants.Colors.textColor)
                
                // 확정일정 만들때 적었던 내용
                HStack{
                    Spacer()
                    Text(model.description ?? "일정 내용이 없습니다.")
                        .foregroundColor(Color(Constants.Colors.textColor))
                    Spacer()
                }
                .padding()
                .frame(maxWidth: .infinity, minHeight: 100) // 콘텐츠 행이 가로로 확장되도록 먼저 설정
                .background(
                    // 배경은 확장된 콘텐츠 행에 붙여야 전체 폭을 따라감

                    RoundedRectangle(cornerRadius: 12)
                        .fill(.white)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .strokeBorder(Constants.Colors.tintColor.opacity(1), lineWidth: 2)
                                .shadow(color: Color("#333333").opacity(0.4),
                                        radius: 4,
                                        x: 2,
                                        y: 2)
                        )
                )
            }
            .padding(.top, 16)
            .padding(.horizontal, 30) // 양옆 여백(마진)만 남기고 거의 가득 차도록
            .frame(maxWidth: .infinity, alignment: .leading)

            // MARK: - 참여 인원
            ParticipantsSection(
                scheduleId: model.documentId,
                groupId: AuthManager.shared.currentUserData?.selectedGroupId,
                createdByUid: model.createdByUid,
                onCheckAttendance: { uid in
                    // 본인 또는 생성자에 의한 출석 체크
                    // TODO: AttendanceRepository 등을 통해 실제 출석 기록 저장
                    print("참여 확인 : \(uid)")
                }
            )
            .padding(.top, 16)
            .padding(.horizontal, 30)
            .frame(maxWidth: .infinity, alignment: .leading)
            
        }
        


        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .customBackButton(title: "조율 중인 일정", color: Constants.Colors.primaryColor, hideTabBar: false)
        .manageTabBarDepth(hideOnAppear: true, restoreOnDisappear: false) // 진입 시 숨김, 뒤로가기 복원책임없음
        .toolbar(.hidden, for: .tabBar)
        //스와이프-뒤로 제스처 활성화
        .background(EnableSwipeBack())
        .toolbarBackground(
            Color(Constants.Colors.tintColor)
        )
        .toolbarBackground(.visible, for: .navigationBar)
    }
    
}
//
//#Preview {
//    ConfirmScheduleDetailView(model: ConfirmedScheduleModel)
//}


// MARK: - 참여 인원 섹션 (조율일정에서 투표한 인원만)
private struct ParticipantsSection: View {
    let scheduleId: String
    let groupId: String?
    let createdByUid: String?
    let onCheckAttendance: (String) -> Void

    @StateObject private var vm = ParticipantsViewModel()
    @State private var showParticipantsSheet = false
    
    // 표시 타이틀(투표 인원 / 전체 인원)
    private var sectionTitle: String {
        switch vm.source {
        case .votes: return "참여 인원"
        case .groupAll: return "전체 인원"
        }
    }
    
    // 한국어 주석: 헤더 괄호 안의 숫자는 '출석 완료' 인원만 카운트
    private var displayedCount: Int {
        vm.attended.count
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("\(sectionTitle) (\(displayedCount))")
                    .font(.headline)
                    .foregroundColor(Constants.Colors.primaryColor)
                Spacer()
                // 참여 인원 모달 열기 버튼 (누르면 목록/출석 모달 표시)
                Button {
                    showParticipantsSheet = true
                } label: {
                    Label("참여 인원", systemImage: "person.3.fill")
                        .font(.subheadline)
                }
                .buttonStyle(.borderedProminent)
                .tint(Constants.Colors.primaryColor)
            }
            
            if vm.isLoading {
                ProgressView()
                    .frame(maxWidth: .infinity, alignment: .center)
            } else if vm.participants.isEmpty {
                Text("참여 인원이 없습니다.")
                    .foregroundColor(.gray)
                    .font(.footnote)
            } else {
                // 아바타 + 이름 리스트 (세로)
                VStack(alignment: .leading, spacing: 12) {
                    ForEach(vm.participants) { p in
                        HStack(spacing: 12) {
                            AvatarView(url: p.photoURL)
                                .frame(width: 32, height: 32)
                            
                            Text(p.displayName)
                                .foregroundColor(Constants.Colors.textColor)
                                .font(.subheadline)
                            
                            Spacer()
                        }
                    }
                }
                .padding(16)
                .frame(maxWidth: .infinity)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.white)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .strokeBorder(Constants.Colors.tintColor.opacity(1), lineWidth: 2)
                                .shadow(color: Color("#333333").opacity(0.4),
                                        radius: 4,
                                        x: 2,
                                        y: 2)
                        )
                )
            }
        }
        .onAppear {
            // 한국어 주석: groupId 유효성 확인용 디버그 로그
            print("[Participants] onAppear - scheduleId=\(scheduleId), groupId=\(groupId ?? "nil")")
            // 한국어 주석: 모달에서 기본으로 "그룹 전체 인원"을 보여주도록 우선 로드
            vm.loadGroupFirst(scheduleId: scheduleId, groupId: groupId)
        }
        .sheet(isPresented: $showParticipantsSheet) {
            ParticipantsSheetView(
                vm: vm,
                creatorUid: createdByUid,
                onCheckAttendance: onCheckAttendance
            )
            // 사용성: 중간·큰 두 단계 지원
            .presentationDetents([.medium, .large])
            .presentationDragIndicator(.visible)
        }
    }
}

// MARK: - 참여 인원 모달 시트
private struct ParticipantsSheetView: View {
    @ObservedObject var vm: ParticipantsViewModel
    let creatorUid: String?
    let onCheckAttendance: (String) -> Void
    @Environment(\.dismiss) private var dismiss

    // 현재 로그인한 사용자 UID
    private var myUid: String? { Auth.auth().currentUser?.uid }

    var body: some View {
        NavigationView {
            Group {
                if vm.isLoading {
                    ProgressView()
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
                } else if vm.participants.isEmpty {
                    Text("참여 인원이 없습니다.")
                        .foregroundColor(.gray)
                        .font(.footnote)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
                } else {
                    List {
                        ForEach(vm.participants) { p in
                            HStack(spacing: 12) {
                                AvatarView(url: p.photoURL)
                                    .frame(width: 32, height: 32)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(p.displayName)
                                        .foregroundColor(Constants.Colors.textColor)
                                        .font(.subheadline)
                                    // 역할 표기(가독성)
                                    let isCreatorHere = (p.id == creatorUid)
                                    let isOwnerHere = (p.id == GroupManager.shared.currentGroupData?.ownerId)
                                    Text(
                                        p.id == myUid ? "내 계정"
                                        : (isCreatorHere ? "게시글 생성자"
                                           : (isOwnerHere ? "관리자" : "참여자"))
                                    )
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                                }
                                Spacer()
                                // 한국어 주석: 권한 규칙
                                // - 현재 사용자가 '게시글 생성자(createdByUid)' 또는 '그룹 관리자(오너)'이면 모든 행에 대해 출석 처리 가능
                                // - 그 외 일반 사용자는 '내 계정' 행에만 출석하기 가능
                                let isCreator = (myUid != nil && myUid == creatorUid)
                                let isAdmin: Bool = {
                                    // 그룹 오너(관리자) 판정: GroupManager의 현재 그룹 오너와 비교
                                    if let myUid {
                                        return GroupManager.shared.currentGroupData?.ownerId == myUid
                                    }
                                    return false
                                }()
                                let canManageOthers = isCreator || isAdmin

                                let targetUid = p.id
                                let already = vm.attended.contains(targetUid)
                                if canManageOthers || (myUid == targetUid) {
                                    Button {
                                        onCheckAttendance(targetUid)
                                        // 로컬 상태 갱신: 이미 출석된 사용자로 표시
                                        vm.attended.insert(targetUid)
                                    } label: {
                                        if already {
                                            Label("출석 완료", systemImage: "checkmark.circle.fill")
                                        } else {
                                            Label((canManageOthers && myUid != targetUid) ? "출석 처리" : "출석하기",
                                                  systemImage: "checkmark.circle")
                                        }
                                    }
                                    .buttonStyle(.borderedProminent)
                                    .tint(Constants.Colors.primaryColor)
                                    .disabled(already)
                                } else {
                                    // 한국어 주석: 권한이 없는 행은 안내만 표시
                                    Label("권한 없음", systemImage: "lock.fill")
                                        .labelStyle(.titleAndIcon)
                                        .foregroundColor(.secondary)
                                }
                            }
                        }
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle("참여 인원")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("닫기") { dismiss() }
                }
            }
        }
    }
}

// MARK: - 아바타 뷰 (URL이 없으면 기본 이미지)
private struct AvatarView: View {
    let url: URL?
    var body: some View {
        Group {
            if let url {
                AsyncImage(url: url) { image in
                    image.resizable().scaledToFill()
                } placeholder: {
                    ProgressView()
                }
            } else {
                // 기본 이미지: 프로젝트 에셋 또는 SF 심볼
                Image(systemName: "person.crop.circle.fill")
                    .resizable()
                    .scaledToFill()
            }
        }
        .clipShape(Circle())
    }
}

// 데이터 출처(투표 인원 / 그룹 전체)
private enum ParticipantsSource {
    case votes
    case groupAll
}

// MARK: - 참여 인원 ViewModel
private final class ParticipantsViewModel: ObservableObject {
    @Published var isLoading: Bool = false
    @Published var participants: [Participant] = []
    @Published var source: ParticipantsSource = .votes
    
    // 한국어 주석: 이미 출석 처리된 사용자 UID들(서버 동기화 필요)
    @Published var attended: Set<String> = []
    
    // TODO: 서버 스키마에 맞춰 출석(attendance) 서브컬렉션/필드와 함께 로드하여 attended 초기화
    // 주의: 헤더 카운트는 attended 기반이므로, 서버에 저장된 출석 상태를 초기 로드 시 attended에 반영해야 정확합니다.
    
    // 한국어 주석: 기본 진입점은 loadGroupFirst 입니다. 이 메서드는 폴백 용도로만 호출됩니다.
    func loadParticipants(scheduleId: String, groupId: String?) {
        isLoading = true
        
        // TODO: 프로젝트의 실제 스키마로 교체
        // 아래는 예시로 단일 컬렉션 /votes/{scheduleId}/members 를 가정
        let db = Firestore.firestore()
        db.collection("votes")
            .document(scheduleId)
            .collection("members")
            .getDocuments { [weak self] snapshot, error in
                guard let self else { return }
                if let error {
                    print("참여 인원 로드 실패: \(error)")
                    self.isLoading = false
                    self.participants = []
                    return
                }

                let result: [Participant] = snapshot?.documents.compactMap { doc in
                    let data = doc.data()
                    let uid = doc.documentID
                    // 한국어 주석: 닉네임 우선 → 없다면 displayName → 그래도 없으면 '닉네임 없음'
                    let nickname = (data["nickname"] as? String)?.nilIfEmpty
                    let fallbackName = (data["displayName"] as? String)?.nilIfEmpty
                    let nameToShow = nickname ?? fallbackName ?? "닉네임 없음"
                    let photo = data["photoURL"] as? String
                    return Participant(
                        id: uid,
                        displayName: nameToShow,
                        photoURL: URL(string: photo ?? "")
                    )
                } ?? []

                let voters = result
                if voters.isEmpty, let groupId {
                    // 한국어 주석: 투표 인원이 없으면 그룹 전체 인원으로 폴백
                    self.loadGroupMembers(groupId: groupId)
                    return
                }
                DispatchQueue.main.async {
                    self.source = .votes
                    self.participants = voters
                    self.isLoading = false
                }
            }
    }

    // 한국어 주석: 그룹 전체 인원을 우선 로드(요구사항 반영), 실패 시 투표 인원으로 폴백
    func loadGroupFirst(scheduleId: String, groupId: String?) {
        isLoading = true
        if let groupId {
            loadGroupMembers(groupId: groupId)
        } else {
            // 그룹 ID가 없으면 투표 인원 기준으로 최소한의 정보라도 표기
            loadParticipants(scheduleId: scheduleId, groupId: groupId)
        }
    }
    
    // 그룹 전체 멤버 로드(그룹 문서의 members 필드 우선)
    private func loadGroupMembers(groupId: String) {
        // 한국어 주석: groupId가 비어 있으면 GroupManager의 현재 그룹에서 폴백
        let effectiveGroupId: String? = groupId.isEmpty
        ? GroupManager.shared.currentGroupData?.id
        : groupId
        
        guard let gid = effectiveGroupId, !gid.isEmpty else {
            print("[Participants] groupId 가 비어 있어 그룹 멤버를 불러올 수 없습니다.")
            DispatchQueue.main.async {
                self.isLoading = false
                self.participants = []
                self.source = .groupAll
            }
            return
        }
        
        let db = Firestore.firestore()
        db.collection("groups")
            .document(gid)
            .getDocument { [weak self] snap, error in
                guard let self else { return }
                if let error {
                    print("[Participants] 그룹 문서 로드 실패: \(error)")
                    DispatchQueue.main.async {
                        self.isLoading = false
                        self.participants = []
                        self.source = .groupAll
                    }
                    return
                }

                guard let data = snap?.data() else {
                    print("[Participants] 그룹 문서 데이터 없음")
                    DispatchQueue.main.async {
                        self.isLoading = false
                        self.participants = []
                        self.source = .groupAll
                    }
                    return
                }

                // 한국어 주석: 그룹 단위 닉네임 매핑(그룹별 별명 지원)
                var nicknameByUid: [String: String] = [:]

                // 한국어 주석: members 필드가 딕셔너리([uid: Any]) 또는 배열([uid])일 수 있어 모두 대응
                var uids: [String] = []
                if let dict = data["members"] as? [String: Any] {
                    uids = Array(dict.keys)
                    // 딕셔너리 값에 닉네임이 들어있는 경우 지원:
                    // - 값이 문자열이면 그 값을 닉네임으로 사용
                    // - 값이 서브딕셔너리면 nickname 키를 우선 사용
                    for (uid, val) in dict {
                        if let nick = val as? String, let trimmed = nick.nilIfEmpty {
                            nicknameByUid[uid] = trimmed
                        } else if let sub = val as? [String: Any] {
                            if let nick = (sub["nickname"] as? String)?.nilIfEmpty {
                                nicknameByUid[uid] = nick
                            } else if let name = (sub["displayName"] as? String)?.nilIfEmpty {
                                nicknameByUid[uid] = name
                            }
                        }
                    }
                } else if let arr = data["members"] as? [String] {
                    uids = arr
                } else {
                    print("[Participants] members 필드를 찾을 수 없습니다. (data keys: \(Array(data.keys)))")
                }

                if uids.isEmpty {
                    DispatchQueue.main.async {
                        self.isLoading = false
                        self.participants = []
                        self.source = .groupAll
                    }
                    return
                }

                // 한국어 주석: /users/{uid}에서 displayName, photoURL 보강 시도 (없으면 UID로 대체)
                // Firestore whereField(in:)은 최대 10개 제한 → 10개 단위로 청크 처리
                let chunks = stride(from: 0, to: uids.count, by: 10).map { Array(uids[$0..<min($0+10, uids.count)]) }
                var aggregated: [Participant] = []

                let group = DispatchGroup()
                for chunk in chunks {
                    group.enter()
                    db.collection("users")
                        .whereField(FieldPath.documentID(), in: chunk)
                        .getDocuments { snap, err in
                            defer { group.leave() }
                            if let err {
                                print("[Participants] users 쿼리 실패: \(err)")
                                // 실패 시 해당 청크는 UID만으로 대체
                                let fallback: [Participant] = chunk.map { uid in
                                    let name = nicknameByUid[uid] ?? "닉네임 없음"
                                    return Participant(id: uid, displayName: name, photoURL: nil)
                                }
                                aggregated.append(contentsOf: fallback)
                                return
                            }
                            var list: [Participant] = []
                            let foundIds: Set<String> = Set(snap?.documents.map { $0.documentID } ?? [])
                            // 쿼리로 찾은 사용자
                            for doc in snap?.documents ?? [] {
                                let d = doc.data()
                                // 한국어 주석: 그룹 닉네임(nicknameByUid) → 프로필 닉네임 → 프로필 displayName → 마지막으로 '닉네임 없음'
                                let profNick = (d["nickname"] as? String)?.nilIfEmpty
                                let profName = (d["displayName"] as? String)?.nilIfEmpty
                                let resolvedName = nicknameByUid[doc.documentID] ?? profNick ?? profName ?? "닉네임 없음"
                                let photo = d["photoURL"] as? String
                                list.append(Participant(
                                    id: doc.documentID,
                                    displayName: resolvedName,
                                    photoURL: URL(string: photo ?? "")
                                ))
                            }
                            // 쿼리에서 누락된 UID는 UID 그대로 보강
                            let missing = chunk.filter { !foundIds.contains($0) }.map { uid in
                                let name = nicknameByUid[uid] ?? "닉네임 없음"
                                return Participant(id: uid, displayName: name, photoURL: nil)
                            }
                            aggregated.append(contentsOf: list + missing)
                        }
                }

                group.notify(queue: .main) {
                    // 정렬: 표시 안정성을 위해 이름순
                    let sorted = aggregated.sorted { $0.displayName.localizedCaseInsensitiveCompare($1.displayName) == .orderedAscending }
                    self.participants = sorted
                    self.source = .groupAll
                    self.isLoading = false
                }
            }
    }
}

// MARK: - 참여 인원 모델
private struct Participant: Identifiable {
    let id: String
    let displayName: String
    let photoURL: URL?
}

// MARK: - String nilIfEmpty helper
private extension String {
    /// 공백/개행을 제거했을 때 비어 있으면 nil, 아니면 원본 문자열 반환
    var nilIfEmpty: String? {
        let trimmed = trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : self
    }
}
