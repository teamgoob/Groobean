import {setGlobalOptions} from "firebase-functions";
import {onCall, HttpsError} from "firebase-functions/v2/https";
import * as admin from "firebase-admin";
import * as logger from "firebase-functions/logger";

// Firebase Admin 초기화
admin.initializeApp();

// 비용 제어를 위한 최대 인스턴스 수 설정
setGlobalOptions({maxInstances: 10});

/**
 * 중복된 fcmToken을 제거하여 같은 토큰에 여러 번 알림이 가는 것을 방지
 * @param {Array} devices Firestore에서 조회한 디바이스 문서 배열
 * @return {Array} 중복이 제거된 디바이스 문서 배열
 */
function deduplicateTokens(
  devices: admin.firestore.QueryDocumentSnapshot[]
): admin.firestore.QueryDocumentSnapshot[] {
  const seenTokens = new Set<string>();
  const uniqueDevices: admin.firestore.QueryDocumentSnapshot[] = [];

  for (const device of devices) {
    const token = device.data()?.fcmToken;

    // 토큰이 없거나 이미 처리한 토큰이면 건너뜀
    if (!token || seenTokens.has(token)) {
      if (token && seenTokens.has(token)) {
        logger.warn(
          `중복 토큰 발견 - 디바이스 ${device.id}, ` +
          `토큰: ${token.substring(0, 20)}...`
        );
      }
      continue;
    }

    seenTokens.add(token);
    uniqueDevices.push(device);
  }

  logger.info(
    `토큰 중복 제거 완료: ${devices.length}개 → ` +
    `${uniqueDevices.length}개 ` +
    `(${devices.length - uniqueDevices.length}개 중복 제거)`
  );
  return uniqueDevices;
}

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
    groupName?: string;
    inviterName?: string;
    inviteId?: string;
    scheduleId?: string;
    schedulerName?: string;
    confirmerName?: string;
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
 * 댓글 알림 전송 (특정 사용자의 모든 기기에게)
 * @param {NotificationData} data 알림 데이터
 * @return {Promise<object>} 전송 결과
 */
async function sendCommentNotification(data: NotificationData) {
  const {targetUserId} = data;

  if (!targetUserId) {
    throw new HttpsError("invalid-argument",
      "targetUserId가 필요합니다.");
  }

  // 사용자의 모든 활성화된 기기 토큰 가져오기
  const devicesSnapshot = await admin.firestore()
    .collection("deviceTokens")
    .doc(targetUserId)
    .collection("devices")
    .where("isActive", "==", true)
    .get();

  if (devicesSnapshot.empty) {
    logger.warn(`사용자 ${targetUserId}의 활성화된 기기가 없습니다.`);
    return {success: false, message: "활성 기기 없음"};
  }

  // 🔥 중복 토큰 제거
  const uniqueDevices = deduplicateTokens(devicesSnapshot.docs);

  if (uniqueDevices.length === 0) {
    logger.warn(`사용자 ${targetUserId}의 유효한 토큰이 없습니다.`);
    return {success: false, message: "유효한 토큰 없음"};
  }

  // 모든 기기에 알림 전송 (각 기기별 설정 확인)
  const sendPromises = uniqueDevices.map(async (deviceDoc) => {
    try {
      const deviceId = deviceDoc.id;
      const deviceData = deviceDoc.data();
      const fcmToken = deviceData?.fcmToken;

      if (!fcmToken) {
        return {deviceId: deviceId, success: false, reason: "토큰 없음"};
      }

      // 디바이스별 알림 설정 확인
      const settingsDoc = await admin.firestore()
        .collection("userNotificationSettings")
        .doc(targetUserId)
        .collection("devices")
        .doc(deviceId)
        .get();

      const settings = settingsDoc.data();
      if (!settings?.isAllEnabled || !settings?.comments) {
        logger.info(`기기 ${deviceId}의 댓글 알림이 비활성화됨`);
        return {deviceId: deviceId, success: false, reason: "알림 설정 비활성화"};
      }

      const message = {
        token: fcmToken,
        notification: {
          title: "새 댓글",
          body: "[" + data.data.groupName + "] " +
            data.data.commenterName + "님이 댓글을 남겼습니다.",
        },
        data: {
          type: "comments",
          postId: data.data.postId || "",
          commentId: data.data.commentId || "",
          groupId: data.data.groupId || "",
        },
      };

      await admin.messaging().send(message);
      return {deviceId: deviceId, success: true};
    } catch (error) {
      logger.error(`기기 ${deviceDoc.id} 알림 전송 실패:`, error);
      return {deviceId: deviceDoc.id, success: false, reason: String(error)};
    }
  });

  const results = await Promise.all(sendPromises);
  const successCount = results.filter((r) => r.success).length;

  logger.info(`댓글 알림 전송 완료: ${successCount}/${results.length}개 기기`);

  return {
    success: true,
    message: `댓글 알림 전송 완료: ${successCount}/${results.length}개 기기`,
    results,
  };
}

/**
 * 새글 알림 전송 (그룹 전체 기기에게, 작성자 제외)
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

  // 각 멤버의 모든 기기에 알림 전송 (작성자 제외)
  const sendPromises = memberIds
    .filter((memberId) => memberId !== authorUserId) // 작성자 제외
    .map(async (memberId) => {
      try {
        // 멤버의 모든 활성화된 기기 토큰 가져오기
        const devicesSnapshot = await admin.firestore()
          .collection("deviceTokens")
          .doc(memberId)
          .collection("devices")
          .where("isActive", "==", true)
          .get();

        if (devicesSnapshot.empty) {
          return {memberId, success: false, reason: "활성 기기 없음", devices: []};
        }

        // 🔥 중복 토큰 제거
        const uniqueDevices = deduplicateTokens(devicesSnapshot.docs);

        if (uniqueDevices.length === 0) {
          return {memberId, success: false, reason: "유효한 토큰 없음", devices: []};
        }

        // 모든 기기에 알림 전송 (각 기기별 설정 확인)
        const devicePromises = uniqueDevices.map(async (deviceDoc) => {
          try {
            const deviceId = deviceDoc.id;
            const deviceData = deviceDoc.data();
            const fcmToken = deviceData?.fcmToken;

            if (!fcmToken) {
              return {deviceId: deviceId, success: false};
            }

            // 디바이스별 알림 설정 확인
            const settingsDoc = await admin.firestore()
              .collection("userNotificationSettings")
              .doc(memberId)
              .collection("devices")
              .doc(deviceId)
              .get();

            const settings = settingsDoc.data();
            if (!settings?.isAllEnabled || !settings?.newPosts) {
              return {deviceId: deviceId, success: false, reason: "알림 설정 비활성화"};
            }

            const message = {
              token: fcmToken,
              notification: {
                title: "새 게시글",
                body: "[" + data.data.groupName + "] " +
                  data.data.authorName + "님이 새 게시글을 작성했습니다.",
              },
              data: {
                type: "new_posts",
                postId: data.data.postId || "",
                groupId: targetGroupId,
              },
            };

            await admin.messaging().send(message);
            return {deviceId: deviceId, success: true};
          } catch (error) {
            return {deviceId: deviceDoc.id, success: false};
          }
        });

        const deviceResults = await Promise.all(devicePromises);
        const deviceSuccessCount =
          deviceResults.filter((r) => r.success).length;

        return {
          memberId,
          success: deviceSuccessCount > 0,
          devices: deviceResults,
          deviceCount: `${deviceSuccessCount}/${deviceResults.length}`,
        };
      } catch (error) {
        logger.error(`멤버 ${memberId}에게 알림 전송 실패:`, error);
        return {memberId, success: false, reason: String(error), devices: []};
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
 * 그룹 초대 알림 전송 (특정 사용자의 모든 기기에게)
 * @param {NotificationData} data 알림 데이터
 * @return {Promise<object>} 전송 결과
 */
async function sendGroupInviteNotification(data: NotificationData) {
  const {targetUserId} = data;

  if (!targetUserId) {
    throw new HttpsError("invalid-argument",
      "targetUserId가 필요합니다.");
  }

  // 사용자의 모든 활성화된 기기 토큰 가져오기
  const devicesSnapshot = await admin.firestore()
    .collection("deviceTokens")
    .doc(targetUserId)
    .collection("devices")
    .where("isActive", "==", true)
    .get();

  if (devicesSnapshot.empty) {
    logger.warn(`사용자 ${targetUserId}의 활성화된 기기가 없습니다.`);
    return {success: false, message: "활성 기기 없음"};
  }

  // 🔥 중복 토큰 제거
  const uniqueDevices = deduplicateTokens(devicesSnapshot.docs);

  if (uniqueDevices.length === 0) {
    logger.warn(`사용자 ${targetUserId}의 유효한 토큰이 없습니다.`);
    return {success: false, message: "유효한 토큰 없음"};
  }

  // 모든 기기에 알림 전송 (각 기기별 설정 확인)
  const sendPromises = uniqueDevices.map(async (deviceDoc) => {
    try {
      const deviceId = deviceDoc.id;
      const deviceData = deviceDoc.data();
      const fcmToken = deviceData?.fcmToken;

      if (!fcmToken) {
        return {deviceId: deviceId, success: false, reason: "토큰 없음"};
      }

      // 디바이스별 알림 설정 확인
      const settingsDoc = await admin.firestore()
        .collection("userNotificationSettings")
        .doc(targetUserId)
        .collection("devices")
        .doc(deviceId)
        .get();

      const settings = settingsDoc.data();
      if (!settings?.isAllEnabled || !settings?.groupInvite) {
        logger.info(`기기 ${deviceId}의 그룹 초대 알림이 비활성화됨`);
        return {deviceId: deviceId, success: false, reason: "알림 설정 비활성화"};
      }

      const message = {
        token: fcmToken,
        notification: {
          title: "그룹 초대",
          body: `${data.data.inviterName}님이 ${data.data.groupName} 그룹에 초대했습니다.`,
        },
        data: {
          type: "group_invite",
          inviteId: data.data.inviteId || "",
          groupId: data.data.groupId || "",
        },
      };

      await admin.messaging().send(message);
      return {deviceId: deviceId, success: true};
    } catch (error) {
      logger.error(`기기 ${deviceDoc.id} 알림 전송 실패:`, error);
      return {deviceId: deviceDoc.id, success: false, reason: String(error)};
    }
  });

  const results = await Promise.all(sendPromises);
  const successCount = results.filter((r) => r.success).length;

  logger.info(`그룹 초대 알림 전송 완료: ${successCount}/${results.length}개 기기`);

  return {
    success: true,
    message: `그룹 초대 알림 전송 완료: ${successCount}/${results.length}개 기기`,
    results,
  };
}

/**
 * 조율일정 생성 알림 전송 (그룹 전체 기기에게)
 * @param {NotificationData} data 알림 데이터
 * @return {Promise<object>} 전송 결과
 */
async function sendScheduleCreationNotification(data: NotificationData) {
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

  // 각 멤버의 모든 기기에 알림 전송 (작성자 제외)
  const sendPromises = memberIds
    .filter((memberId) => memberId !== authorUserId) // 작성자 제외
    .map(async (memberId) => {
      try {
        // 멤버의 모든 활성화된 기기 토큰 가져오기
        const devicesSnapshot = await admin.firestore()
          .collection("deviceTokens")
          .doc(memberId)
          .collection("devices")
          .where("isActive", "==", true)
          .get();

        if (devicesSnapshot.empty) {
          return {memberId, success: false, reason: "활성 기기 없음", devices: []};
        }

        // 🔥 중복 토큰 제거
        const uniqueDevices = deduplicateTokens(devicesSnapshot.docs);

        if (uniqueDevices.length === 0) {
          return {memberId, success: false, reason: "유효한 토큰 없음", devices: []};
        }

        // 모든 기기에 알림 전송 (각 기기별 설정 확인)
        const devicePromises = uniqueDevices.map(async (deviceDoc) => {
          try {
            const deviceId = deviceDoc.id;
            const deviceData = deviceDoc.data();
            const fcmToken = deviceData?.fcmToken;

            if (!fcmToken) {
              return {deviceId: deviceId, success: false};
            }

            // 디바이스별 알림 설정 확인
            const settingsDoc = await admin.firestore()
              .collection("userNotificationSettings")
              .doc(memberId)
              .collection("devices")
              .doc(deviceId)
              .get();

            const settings = settingsDoc.data();
            if (!settings?.isAllEnabled || !settings?.scheduleCreation) {
              return {deviceId: deviceId, success: false, reason: "알림 설정 비활성화"};
            }

            const message = {
              token: fcmToken,
              notification: {
                title: "새 조율일정",
                body: "[" + data.data.groupName + "] " +
                  data.data.schedulerName + "님이 일정을 생성했습니다.",
              },
              data: {
                type: "schedule_creation",
                scheduleId: data.data.scheduleId || "",
                groupId: targetGroupId,
              },
            };

            await admin.messaging().send(message);
            return {deviceId: deviceId, success: true};
          } catch (error) {
            return {deviceId: deviceDoc.id, success: false};
          }
        });

        const deviceResults = await Promise.all(devicePromises);
        const deviceSuccessCount =
          deviceResults.filter((r) => r.success).length;

        return {
          memberId,
          success: deviceSuccessCount > 0,
          devices: deviceResults,
          deviceCount: `${deviceSuccessCount}/${deviceResults.length}`,
        };
      } catch (error) {
        logger.error(`멤버 ${memberId}에게 알림 전송 실패:`, error);
        return {memberId, success: false, reason: String(error), devices: []};
      }
    });

  const results = await Promise.all(sendPromises);
  const successCount = results.filter((r) => r.success).length;

  logger.info(`조율일정 생성 알림 전송 완료: ${successCount}/${results.length}명`);

  return {
    success: true,
    message: `조율일정 생성 알림 전송 완료: ${successCount}/${results.length}명`,
    results,
  };
}

/**
 * 일정 확정 알림 전송 (그룹 전체 기기에게)
 * @param {NotificationData} data 알림 데이터
 * @return {Promise<object>} 전송 결과
 */
async function sendScheduleConfirmationNotification(data: NotificationData) {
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

  // 각 멤버의 모든 기기에 알림 전송 (작성자 제외)
  const sendPromises = memberIds
    .filter((memberId) => memberId !== authorUserId) // 작성자 제외
    .map(async (memberId) => {
      try {
        // 멤버의 모든 활성화된 기기 토큰 가져오기
        const devicesSnapshot = await admin.firestore()
          .collection("deviceTokens")
          .doc(memberId)
          .collection("devices")
          .where("isActive", "==", true)
          .get();

        if (devicesSnapshot.empty) {
          return {memberId, success: false, reason: "활성 기기 없음", devices: []};
        }

        // 🔥 중복 토큰 제거
        const uniqueDevices = deduplicateTokens(devicesSnapshot.docs);

        if (uniqueDevices.length === 0) {
          return {memberId, success: false, reason: "유효한 토큰 없음", devices: []};
        }

        // 모든 기기에 알림 전송 (각 기기별 설정 확인)
        const devicePromises = uniqueDevices.map(async (deviceDoc) => {
          try {
            const deviceId = deviceDoc.id;
            const deviceData = deviceDoc.data();
            const fcmToken = deviceData?.fcmToken;

            if (!fcmToken) {
              return {deviceId: deviceId, success: false};
            }

            // 디바이스별 알림 설정 확인
            const settingsDoc = await admin.firestore()
              .collection("userNotificationSettings")
              .doc(memberId)
              .collection("devices")
              .doc(deviceId)
              .get();

            const settings = settingsDoc.data();
            if (!settings?.isAllEnabled || !settings?.scheduleConfirmation) {
              return {deviceId: deviceId, success: false, reason: "알림 설정 비활성화"};
            }

            const message = {
              token: fcmToken,
              notification: {
                title: "일정 확정",
                body: `[${data.data.groupName}] 일정이 확정되었습니다.`,
              },
              data: {
                type: "schedule_confirmation",
                scheduleId: data.data.scheduleId || "",
                groupId: targetGroupId,
              },
            };

            await admin.messaging().send(message);
            return {deviceId: deviceId, success: true};
          } catch (error) {
            return {deviceId: deviceDoc.id, success: false};
          }
        });

        const deviceResults = await Promise.all(devicePromises);
        const deviceSuccessCount =
          deviceResults.filter((r) => r.success).length;

        return {
          memberId,
          success: deviceSuccessCount > 0,
          devices: deviceResults,
          deviceCount: `${deviceSuccessCount}/${deviceResults.length}`,
        };
      } catch (error) {
        logger.error(`멤버 ${memberId}에게 알림 전송 실패:`, error);
        return {memberId, success: false, reason: String(error), devices: []};
      }
    });

  const results = await Promise.all(sendPromises);
  const successCount = results.filter((r) => r.success).length;

  logger.info(`일정 확정 알림 전송 완료: ${successCount}/${results.length}명`);

  return {
    success: true,
    message: `일정 확정 알림 전송 완료: ${successCount}/${results.length}명`,
    results,
  };
}
