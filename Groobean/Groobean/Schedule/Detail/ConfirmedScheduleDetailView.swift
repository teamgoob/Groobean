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
    
    init(model: ConfirmedScheduleModel) {
        self.model = model
        _showActionSheet = State(initialValue: false)
        _goToEdit = State(initialValue: false)
        _showNoPermissionAlert = State(initialValue: false)
        _permissionAlertMessage = State(initialValue: "")
        _canEditCache = State(initialValue: false)
        // 라이브 상태 초기값을 모델로 세팅
        _liveTitle = State(initialValue: model.title)
        _liveDescription = State(initialValue: model.description)
        _liveFinalDate = State(initialValue: model.finalDate)
        _liveFinalEndDate = State(initialValue: model.finalEndDate)
    }
    
    let model: ConfirmedScheduleModel
    @State private var showActionSheet = false
    @State private var goToEdit = false  // 수정 화면으로 네비게이션 푸시 트리거
    // 편집 권한 안내용 상태
    @State private var showNoPermissionAlert = false
    @State private var permissionAlertMessage: String = ""
    // 로컬 권한 캐시(오너/생성자 여부): preflight 성공 시에만 true로 설정
    @State private var canEditCache = false
    
    // 편집 후 즉시 반영을 위한 로컬 상태 (서버/리스너 반영 전이라도 화면에 먼저 보여줌)
    @State private var liveTitle: String
    @State private var liveDescription: String?
    @State private var liveFinalDate: Date
    @State private var liveFinalEndDate: Date?
    
    // 편집 화면 목적지 뷰(의존성 생성 포함)
    private var editDestination: some View {
        // 현재 선택된 그룹 ID를 가져와 편집 뷰모델에 주입
        let groupId = AuthManager.shared.currentUserData?.selectedGroupId ?? ""
        // 싱글톤 레포지토리 인스턴스 사용
        let repo = ConfirmedScheduleRepository.shared as ConfirmedScheduleRepositoryType
        // 편집용 뷰모델 생성
        let vm = ConfirmedScheduleEditViewModel(
            model: model,
            groupId: groupId,
            repository: repo
        )
        // 편집 뷰 반환
        return ConfirmedScheduleDetailEditView(model: model, vm: vm) { start, end, content in
            // 한국어 주석: 저장 성공 직후, 부모 상세 화면의 라이브 값을 즉시 갱신하여 dismiss 직후에도 반영되도록 함
            self.liveFinalDate = start
            self.liveFinalEndDate = end
            self.liveDescription = content
            // 제목/아이콘 편집 시에는 리스너/재조회로 동기화 (아래 onChange에서 fetch)
        }
    }
    
    // 편집 권한 사전 체크: 그룹 오너 또는 생성자인지 확인 후 편집 화면으로 이동
    @MainActor
    private func preflightEditPermissionAndRoute() {
        // 이전 상태 초기화 (잔여 true로 인한 오작동 방지)
        goToEdit = false
        canEditCache = false

        Task { @MainActor in
            // 현재 사용자 UID
            let currentUid = AuthManager.shared.currentUser?.uid ?? ""
            guard !currentUid.isEmpty else {
                permissionAlertMessage = "로그인이 필요합니다."
                showNoPermissionAlert = true
                return
            }

            // 선택된 그룹 ID 사용 (모델에 groupId가 없다면 현재 선택값으로 대체)
            let groupId = AuthManager.shared.currentUserData?.selectedGroupId ?? ""
            guard !groupId.isEmpty else {
                permissionAlertMessage = "그룹 정보가 없습니다."
                showNoPermissionAlert = true
                return
            }

            do {
                // 그룹 오너(ownerId) 확인
                let groupSnap = try await Firestore.firestore().collection("groups").document(groupId).getDocument()
                let ownerId = groupSnap.data()? ["ownerId"] as? String
                let isAdmin = (ownerId == currentUid)

                // 확정 일정 문서에서 createdByUid 확인 (없으면 명시적으로 거부)
                let docSnap = try await Firestore.firestore()
                    .collection("groups").document(groupId)
                    .collection("confirmedSchedules").document(model.documentId)
                    .getDocument()
                guard let data = docSnap.data() else {
                    permissionAlertMessage = "일정 정보를 불러올 수 없습니다."
                    showNoPermissionAlert = true
                    return
                }
                let createdByUid = (data["createdByUid"] as? String)?.nilIfEmpty

                // 최종 판정: 오너 또는 생성자만 허용
                let allowed = isAdmin || (createdByUid == currentUid)
                if allowed {
                    // 시트 닫은 뒤 네비게이션 트리거 (UI 레이스 방지)
                    canEditCache = true
                    showActionSheet = false
                    goToEdit = true
                } else {
                    permissionAlertMessage = "수정 권한이 없습니다. 관리자 또는 일정 작성자만 수정할 수 있습니다."
                    showNoPermissionAlert = true
                    goToEdit = false
                }
            } catch {
                permissionAlertMessage = "권한 확인 중 오류가 발생했습니다. 잠시 후 다시 시도해 주세요."
                showNoPermissionAlert = true
                goToEdit = false
            }
        }
    }

    var body: some View {
        
        // MARK: - 타이틀
        VStack(spacing: 2) {
            Text(liveTitle) // 조율일정에서 받아온 타이틀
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
        .onAppear {
            // 화면 진입 시 항상 초기화
            goToEdit = false
            canEditCache = false
        }
        .onChange(of: goToEdit) { wasEditing in
            // 한국어 주석: 편집 화면에서 돌아온 직후 최신 스냅샷을 한 번 더 동기화하여 제목/아이콘 변경까지 보장
            if wasEditing == false {
                Task { await reloadFromServer() }
            }
        }
        
        ScrollView{
            
            // MARK: - 약속 날짜
            VStack(alignment: .center, spacing: 8) {
                Text("약속 날짜")
                    .foregroundColor(Constants.Colors.textColor)
                
                // 날짜 표시 행: 좌측 정렬 + 스페이서로 행 자체를 넓힘
                HStack {
                    Spacer()
                    Text(DateFormatter.dateOnly.string(from: liveFinalDate))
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
                    Text(ConfirmedTimeFormatter.timeLine(start: liveFinalDate, end: liveFinalEndDate))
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
                    Text((liveDescription?.isEmpty == false ? liveDescription : nil) ?? "일정 내용이 없습니다.")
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
            
        }

        .customBackButton(title: "조율 중인 일정", color: Constants.Colors.primaryColor, hideTabBar: false)
        .manageTabBarDepth(hideOnAppear: true, restoreOnDisappear: false) // 진입 시 숨김, 뒤로가기 복원책임없음
        //스와이프-뒤로 제스처 활성화
        .background(EnableSwipeBack())
        // MARK: - 네비게이션 바 그림자 or 헤어라인 삭제
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)

        .toolbar(.hidden, for: .tabBar)
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    showActionSheet = true
                } label: {
                    Image(systemName: "ellipsis")
                        .rotationEffect(.degrees(90)) // 가로 ... → 세로 ⋮ 회전
                        .foregroundColor(Constants.Colors.primaryColor)
                        .fontWeight(.ultraLight)
                }
            }
        }
        .confirmationDialog("옵션", isPresented: $showActionSheet) {
            Button("수정하기") {
                // 권한 확인 후 라우팅 (그룹 오너/생성자만 허용)
                preflightEditPermissionAndRoute()
            }
            
            Button("달력으로 옮기기") {
                print("달력으로 옮기기 선택됨")
            }

            Button("취소", role: .cancel) {}

        }
        // iOS 17+ 권장 API: Boolean 기반 네비게이션 전환
        .navigationDestination(isPresented: $goToEdit) {
            // 편집 화면 목적지
            editDestination
        }
//            .scrollContentBackground(.hidden)
        .navigationBarHidden(false)
        .toolbar(.hidden, for: .bottomBar)
        .toolbarBackground(Color(Constants.Colors.tintColor), for: .navigationBar)
        
        // 권한 안내 알림
        .alert("수정 불가", isPresented: $showNoPermissionAlert) {
            Button("확인", role: .cancel) { showNoPermissionAlert = false }
        } message: {
            Text(permissionAlertMessage)
        }
    }
    
    // 한국어 주석: 편집 화면에서 돌아온 직후 최신 데이터를 한 번 더 서버에서 받아와 제목/아이콘 등 누락된 필드까지 동기화
    private func reloadFromServer() async {
        let groupId = AuthManager.shared.currentUserData?.selectedGroupId ?? ""
        guard !groupId.isEmpty else { return }
        do {
            let snap = try await Firestore.firestore()
                .collection("groups").document(groupId)
                .collection("confirmedSchedules").document(model.documentId)
                .getDocument()
            guard let data = snap.data() else { return }
            // 필드 동기화
            if let title = data["title"] as? String { self.liveTitle = title }
            if let desc = data["description"] as? String { self.liveDescription = desc } else { self.liveDescription = nil }
            if let ts = data["finalDate"] as? Timestamp { self.liveFinalDate = ts.dateValue() }
            if let te = data["finalEndDate"] as? Timestamp { self.liveFinalEndDate = te.dateValue() } else { self.liveFinalEndDate = nil }
        } catch {
            // 에러는 조용히 무시(화면 표시에는 이미 onConfirm 값이 반영됨)
            print("[DetailView reloadFromServer] error: \(error)")
        }
    }
    
}
//
//#Preview {
//    ConfirmScheduleDetailView(model: ConfirmedScheduleModel)
//}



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


// MARK: - String nilIfEmpty helper
private extension String {
    /// 공백/개행을 제거했을 때 비어 있으면 nil, 아니면 원본 문자열 반환
    var nilIfEmpty: String? {
        let trimmed = trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : self
    }
}
