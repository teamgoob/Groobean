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
                scheduleId: model.documentId,                         // 실제 식별자 속성명으로 맞추기
                groupId: AuthManager.shared.currentUserData?.selectedGroupId, // 그룹 전체 인원 폴백 조회용
                isCreator: (Auth.auth().currentUser?.uid == model.createdByUid), // 생성자 권한 체크
                onCheckAttendance: {
                    // 출석 체크 액션 — 생성자만 활성화
                    // TODO: 저장소/서비스 로직(예: AttendanceRepository) 호출로 교체
                    print("출석 체크 실행")
                }
            )
            .padding(.top, 16)
            .padding(.horizontal, 30)
            .frame(maxWidth: .infinity, alignment: .leading)
            
        }
        

        


        
        
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        //탭바 숨김
        .hideFloatingTabBarStacked()
        .toolbar(.hidden, for: .tabBar)
        .customBackButton(title: "", color: Constants.Colors.primaryColor)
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
    let isCreator: Bool
    let onCheckAttendance: () -> Void
    
    @StateObject private var vm = ParticipantsViewModel()
    
    // 표시 타이틀(투표 인원 / 전체 인원)
    private var sectionTitle: String {
        switch vm.source {
        case .votes: return "참여 인원"
        case .groupAll: return "전체 인원"
        }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("\(sectionTitle) (\(vm.participants.count))")
                    .font(.headline)
                    .foregroundColor(Constants.Colors.primaryColor)
                Spacer()
                // 출석 체크 버튼 — 생성자만 활성화
                Button {
                    onCheckAttendance()
                } label: {
                    Label("출석 체크", systemImage: "checkmark.circle")
                        .font(.subheadline)
                }
                .buttonStyle(.borderedProminent)
                .tint(Constants.Colors.primaryColor)
                .disabled(!isCreator)
                .opacity(isCreator ? 1 : 0.4) // 생성자가 아니라면 흐리게 표시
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
            // 한국어 주석: 화면 진입 시 조율 투표 참여자 로드
            vm.loadParticipants(scheduleId: scheduleId, groupId: groupId)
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
    
    // 한국어 주석: 프로젝트 스키마에 맞게 Firestore 경로를 수정하세요.
    // 예시 경로: /votes/{scheduleId}/dates/{dayKey}/members/{uid}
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
                    let name = data["displayName"] as? String ?? "이름 없음"
                    let photo = data["photoURL"] as? String
                    return Participant(
                        id: uid,
                        displayName: name,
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
    
    // 그룹 전체 멤버 로드(폴백)
    private func loadGroupMembers(groupId: String) {
        // TODO: 프로젝트의 실제 그룹 멤버 경로로 교체 (/groups/{groupId}/members 등)
        let db = Firestore.firestore()
        db.collection("groups")
            .document(groupId)
            .collection("members")
            .getDocuments { [weak self] snapshot, error in
                guard let self else { return }
                if let error {
                    print("그룹 멤버 로드 실패: \(error)")
                    DispatchQueue.main.async {
                        self.isLoading = false
                        self.participants = []
                        self.source = .groupAll
                    }
                    return
                }
                let members: [Participant] = snapshot?.documents.compactMap { doc in
                    let data = doc.data()
                    let uid = doc.documentID
                    let name = data["displayName"] as? String ?? "이름 없음"
                    let photo = data["photoURL"] as? String
                    return Participant(
                        id: uid,
                        displayName: name,
                        photoURL: URL(string: photo ?? "")
                    )
                } ?? []
                DispatchQueue.main.async {
                    self.source = .groupAll
                    self.participants = members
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
