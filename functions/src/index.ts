import {setGlobalOptions} from "firebase-functions";
import {onCall, HttpsError} from "firebase-functions/v2/https";
import * as admin from "firebase-admin";
import * as logger from "firebase-functions/logger";

// Firebase Admin 초기화
admin.initializeApp();

// 비용 제어를 위한 최대 인스턴스 수 설정
setGlobalOptions({maxInstances: 10});

// 알림 데이터 인터페이스 정의
interface NotificationData {
  type: string;
  data: {
    targetUserId?: string;
    postId?: string;
    commentId?: string;
    commenterName?: string;
    authorName?: string;
    authorUserId?: string;
    userId?: string;
    groupId?: string;
    inviterName?: string;
    inviteId?: string;
    scheduleId?: string;
    schedulerName?: string;
  };
  targetGroupId?: string;
  targetUserId?: string;
}

/**
 * Push Notification 전송 함수
 *
 * 지원하는 알림 타입:
 * - comments: 댓글 알림 (특정 사용자에게)
 * - new_posts: 새글 알림 (그룹 전체에게)
 * - group_invite: 그룹 초대 알림
 * - schedule_creation: 조율일정 생성 알림
 * - schedule_confirmation: 일정 확정 알림
 */
export const sendPushNotification = onCall(async (request) => {
  const data = request.data;

  try {
    // 요청 데이터 검증
    if (!data.type) {
      throw new HttpsError("invalid-argument", "알림 타입이 필요합니다.");
    }

    logger.info("Push notification 전송 요청:", data);

    const notificationType = data.type;

    // 알림 타입에 따른 처리
    switch (notificationType) {
    case "comments":
      return await sendCommentNotification(data);
    case "new_posts":
      return await sendNewPostNotification(data);
    case "group_invite":
      return await sendGroupInviteNotification(data);
    case "schedule_creation":
      return await sendScheduleCreationNotification(data);
    case "schedule_confirmation":
      return await sendScheduleConfirmationNotification(data);
    default:
      throw new HttpsError("invalid-argument",
        `지원하지 않는 알림 타입: ${notificationType}`);
    }
  } catch (error) {
    logger.error("Push notification 전송 실패:", error);
    throw new HttpsError("internal", `알림 전송 실패: ${error}`);
  }
});

/**
 * 댓글 알림 전송 (특정 사용자에게)
 * @param {NotificationData} data 알림 데이터
 * @return {Promise<object>} 전송 결과
 */
async function sendCommentNotification(data: NotificationData) {
  const {targetUserId} = data.data || data;

  if (!targetUserId) {
    throw new HttpsError("invalid-argument",
      "targetUserId가 필요합니다.");
  }

  // 사용자의 FCM 토큰 가져오기
  const tokenDoc = await admin.firestore()
    .collection("deviceTokens")
    .doc(targetUserId)
    .get();

  if (!tokenDoc.exists) {
    logger.warn(`사용자 ${targetUserId}의 토큰이 없습니다.`);
    return {success: false, message: "토큰 없음"};
  }

  const tokenData = tokenDoc.data();
  const fcmToken = tokenData?.fcmToken;

  if (!fcmToken) {
    return {success: false, message: "FCM 토큰 없음"};
  }

  // 알림 설정 확인
  const settingsDoc = await admin.firestore()
    .collection("userNotificationSettings")
    .doc(targetUserId)
    .get();

  const settings = settingsDoc.data();
  if (!settings?.isAllEnabled || !settings?.comments) {
    logger.info(`사용자 ${targetUserId}의 댓글 알림이 비활성화됨`);
    return {success: false, message: "알림 설정 비활성화"};
  }

  // FCM 메시지 전송
  const message = {
    token: fcmToken,
    notification: {
      title: "새 댓글",
      body: `${data.data.commenterName}님이 댓글을 남겼습니다.`,
    },
    data: {
      type: "comments",
      postId: data.data.postId || "",
      commentId: data.data.commentId || "",
      groupId: data.data.groupId || "",
    },
  };

  await admin.messaging().send(message);
  logger.info(`댓글 알림 전송 완료: ${targetUserId}`);

  return {success: true, message: "댓글 알림 전송 완료"};
}

/**
 * 새글 알림 전송 (그룹 전체에게, 작성자 제외)
 * @param {NotificationData} data 알림 데이터
 * @return {Promise<object>} 전송 결과
 */
async function sendNewPostNotification(data: NotificationData) {
  const {targetGroupId} = data;
  const authorUserId = data.data?.authorUserId || data.data?.userId;

  if (!targetGroupId) {
    throw new HttpsError("invalid-argument",
      "targetGroupId가 필요합니다.");
  }

  // 그룹 정보 가져오기
  const groupDoc = await admin.firestore()
    .collection("groups")
    .doc(targetGroupId)
    .get();

  if (!groupDoc.exists) {
    throw new HttpsError("not-found", "그룹을 찾을 수 없습니다.");
  }

  const groupData = groupDoc.data();
  const members = groupData?.members || {};
  const memberIds = Object.keys(members);

  logger.info(`그룹 ${targetGroupId}의 멤버: ${memberIds.length}명`);

  // 각 멤버에게 알림 전송 (작성자 제외)
  const sendPromises = memberIds
    .filter((memberId) => memberId !== authorUserId) // 작성자 제외
    .map(async (memberId) => {
      try {
        // 멤버의 FCM 토큰 가져오기
        const tokenDoc = await admin.firestore()
          .collection("deviceTokens")
          .doc(memberId)
          .get();

        if (!tokenDoc.exists) {
          return {memberId, success: false, reason: "토큰 없음"};
        }

        const tokenData = tokenDoc.data();
        const fcmToken = tokenData?.fcmToken;

        if (!fcmToken) {
          return {memberId, success: false, reason: "FCM 토큰 없음"};
        }

        // 알림 설정 확인
        const settingsDoc = await admin.firestore()
          .collection("userNotificationSettings")
          .doc(memberId)
          .get();

        const settings = settingsDoc.data();
        if (!settings?.isAllEnabled || !settings?.newPosts) {
          return {memberId, success: false, reason: "알림 설정 비활성화"};
        }

        // FCM 메시지 전송
        const message = {
          token: fcmToken,
          notification: {
            title: "새 게시글",
            body: `${data.data.authorName}님이 새 게시글을 작성했습니다.`,
          },
          data: {
            type: "new_posts",
            postId: data.data.postId || "",
            groupId: targetGroupId,
          },
        };

        await admin.messaging().send(message);
        return {memberId, success: true};
      } catch (error) {
        logger.error(`멤버 ${memberId}에게 알림 전송 실패:`, error);
        return {memberId, success: false, reason: String(error)};
      }
    });

  const results = await Promise.all(sendPromises);
  const successCount = results.filter((r) => r.success).length;

  logger.info(`새글 알림 전송 완료: ${successCount}/${results.length}명`);

  return {
    success: true,
    message: `새글 알림 전송 완료: ${successCount}/${results.length}명`,
    results,
  };
}

/**
 * 그룹 초대 알림 전송
 * @param {NotificationData} data 알림 데이터
 * @return {Promise<object>} 전송 결과
 */
async function sendGroupInviteNotification(data: NotificationData) {
  const {targetUserId} = data;

  if (!targetUserId) {
    throw new HttpsError("invalid-argument",
      "targetUserId가 필요합니다.");
  }

  const tokenDoc = await admin.firestore()
    .collection("deviceTokens")
    .doc(targetUserId)
    .get();

  if (!tokenDoc.exists || !tokenDoc.data()?.fcmToken) {
    return {success: false, message: "토큰 없음"};
  }

  const settingsDoc = await admin.firestore()
    .collection("userNotificationSettings")
    .doc(targetUserId)
    .get();

  const settings = settingsDoc.data();
  if (!settings?.isAllEnabled || !settings?.groupInvite) {
    return {success: false, message: "알림 설정 비활성화"};
  }

  const tokenData = tokenDoc.data();
  if (!tokenData?.fcmToken) {
    return {success: false, message: "FCM 토큰 없음"};
  }

  const message = {
    token: tokenData.fcmToken,
    notification: {
      title: "그룹 초대",
      body: `${data.data.inviterName}님이 그룹에 초대했습니다.`,
    },
    data: {
      type: "group_invite",
      inviteId: data.data.inviteId || "",
      groupId: data.data.groupId || "",
    },
  };

  await admin.messaging().send(message);
  return {success: true, message: "그룹 초대 알림 전송 완료"};
}

/**
 * 조율일정 생성 알림 전송
 * @param {NotificationData} data 알림 데이터
 * @return {Promise<object>} 전송 결과
 */
async function sendScheduleCreationNotification(data: NotificationData) {
  const {targetGroupId} = data;

  if (!targetGroupId) {
    throw new HttpsError("invalid-argument",
      "targetGroupId가 필요합니다.");
  }

  // 그룹 멤버들에게 알림 전송 (새글 알림과 유사한 로직)
  const groupDoc = await admin.firestore()
    .collection("groups")
    .doc(targetGroupId)
    .get();

  if (!groupDoc.exists) {
    throw new HttpsError("not-found", "그룹을 찾을 수 없습니다.");
  }

  const groupData = groupDoc.data();
  const members = groupData?.members || {};
  const memberIds = Object.keys(members);

  const sendPromises = memberIds.map(async (memberId) => {
    try {
      const tokenDoc = await admin.firestore()
        .collection("deviceTokens")
        .doc(memberId)
        .get();

      if (!tokenDoc.exists || !tokenDoc.data()?.fcmToken) {
        return {memberId, success: false};
      }

      const settingsDoc = await admin.firestore()
        .collection("userNotificationSettings")
        .doc(memberId)
        .get();

      const settings = settingsDoc.data();
      if (!settings?.isAllEnabled || !settings?.scheduleCreation) {
        return {memberId, success: false};
      }

      const tokenData = tokenDoc.data();
      if (!tokenData?.fcmToken) {
        return {memberId, success: false};
      }

      const message = {
        token: tokenData.fcmToken,
        notification: {
          title: "새 조율일정",
          body: `${data.data.schedulerName}님이 일정을 생성했습니다.`,
        },
        data: {
          type: "schedule_creation",
          scheduleId: data.data.scheduleId || "",
          groupId: targetGroupId,
        },
      };

      await admin.messaging().send(message);
      return {memberId, success: true};
    } catch (error) {
      return {memberId, success: false};
    }
  });

  const results = await Promise.all(sendPromises);
  return {success: true, results};
}

/**
 * 일정 확정 알림 전송
 * @param {NotificationData} data 알림 데이터
 * @return {Promise<object>} 전송 결과
 */
async function sendScheduleConfirmationNotification(data: NotificationData) {
  const {targetGroupId} = data;

  if (!targetGroupId) {
    throw new HttpsError("invalid-argument",
      "targetGroupId가 필요합니다.");
  }

  const groupDoc = await admin.firestore()
    .collection("groups")
    .doc(targetGroupId)
    .get();

  if (!groupDoc.exists) {
    throw new HttpsError("not-found", "그룹을 찾을 수 없습니다.");
  }

  const groupData = groupDoc.data();
  const members = groupData?.members || {};
  const memberIds = Object.keys(members);

  const sendPromises = memberIds.map(async (memberId) => {
    try {
      const tokenDoc = await admin.firestore()
        .collection("deviceTokens")
        .doc(memberId)
        .get();

      if (!tokenDoc.exists || !tokenDoc.data()?.fcmToken) {
        return {memberId, success: false};
      }

      const settingsDoc = await admin.firestore()
        .collection("userNotificationSettings")
        .doc(memberId)
        .get();

      const settings = settingsDoc.data();
      if (!settings?.isAllEnabled || !settings?.scheduleConfirmation) {
        return {memberId, success: false};
      }

      const tokenData = tokenDoc.data();
      if (!tokenData?.fcmToken) {
        return {memberId, success: false};
      }

      const message = {
        token: tokenData.fcmToken,
        notification: {
          title: "일정 확정",
          body: "일정이 확정되었습니다.",
        },
        data: {
          type: "schedule_confirmation",
          scheduleId: data.data.scheduleId || "",
          groupId: targetGroupId,
        },
      };

      await admin.messaging().send(message);
      return {memberId, success: true};
    } catch (error) {
      return {memberId, success: false};
    }
  });

  const results = await Promise.all(sendPromises);
  return {success: true, results};
}
