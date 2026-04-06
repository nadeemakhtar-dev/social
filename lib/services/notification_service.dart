import 'dart:convert';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:social/services/navigator_service.dart';
import 'package:social/utlities/Constants.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  // 🔥 INIT
  Future<void> init() async {
    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const settings = InitializationSettings(android: androidSettings);

    await _localNotifications.initialize(
      settings: settings,
      onDidReceiveNotificationResponse: (response) {
        _handleNotificationClick(response.payload);
      },
    );

    // 🔥 Request permission
   final settingsPermission =  await FirebaseMessaging.instance.requestPermission();

if (settingsPermission.authorizationStatus ==
      AuthorizationStatus.denied) {
    print("❌ User denied notifications");
  } else {
    print("✅ Notification permission granted");
  }
    
  // 🔥 GET TOKEN (ON APP START)
  final token = await FirebaseMessaging.instance.getToken();
  print("🔥 FCM TOKEN: $token");

  // 👉 TODO: send this token to Firestore (you already do this in AuthProvider)

  // 🔥 TOKEN REFRESH LISTENER
  FirebaseMessaging.instance.onTokenRefresh.listen((newToken) {
    print("🔄 TOKEN REFRESH: $newToken");

    // 👉 TODO: update Firestore
  });
    // 🔥 Foreground listener
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

    // 🔥 When app opened from background
    FirebaseMessaging.onMessageOpenedApp.listen(_handleMessageClick);

    // 🔥 When app opened from terminated
    final initialMessage =
        await FirebaseMessaging.instance.getInitialMessage();

    if (initialMessage != null) {
      _handleMessageClick(initialMessage);
    }
  }

  // 🔥 FOREGROUND MESSAGE
  void _handleForegroundMessage(RemoteMessage message) {
    showNotification(message);
  }

  // 🔥 SHOW LOCAL NOTIFICATION
  Future<void> showNotification(RemoteMessage message) async {
  print("🔔 LOCAL NOTIFICATION TRIGGERED");

  const androidDetails = AndroidNotificationDetails(
    'chat_channel',
    'Chat Notifications',
    importance: Importance.max,
    priority: Priority.high,
  );

  const details = NotificationDetails(android: androidDetails);

  await _localNotifications.show(
    id: DateTime.now().millisecondsSinceEpoch ~/ 1000,

    // ✅ IMPORTANT: use data, not notification
    title: message.data['title'] ?? "New Message",
    body: message.data['body'] ?? "",

    notificationDetails: details,

    payload: jsonEncode({
      Constants.contactUID: message.data['contactUID'],
      Constants.contactName: message.data['contactName'],
      Constants.contactImage: message.data['contactImage'],
      Constants.groupID: message.data['groupID'] ?? "",
    }),
  );
}

  // 🔥 HANDLE CLICK (LOCAL)
  // void _handleNotificationClick(String? payload) {
  //   if (payload != null) {
  //     // print("Navigate to chat: $payload");

  //     // 👉 TODO: Navigator push to chat screen
  //   }
  // }

//   void _handleNotificationClick(String? payload) {
//   if (payload != null) {
//     navigatorKey.currentState?.pushNamed(
//       Constants.chatScreen,
//       arguments: payload,
//     );
//   }
// }

void _handleNotificationClick(String? payload) {
  if (payload == null) return;

  try {
    final data = jsonDecode(payload);

    navigatorKey.currentState?.pushNamed(
      Constants.chatScreen,
      arguments: data,
    );
  } catch (e) {
    print("❌ Payload decode error: $e");
  }
}

  // 🔥 HANDLE CLICK (FCM)
  // void _handleMessageClick(RemoteMessage message) {
  //   final chatId = message.data['chatId'];

  //   if (chatId != null) {
  //     print("Open chat from FCM: $chatId");
  //     // 👉 TODO: Navigator push to chat screen
  //   }
  // }
void _handleMessageClick(RemoteMessage message) {
  final data = message.data;

  if (data['contactUID'] == null) return;

  navigatorKey.currentState?.pushNamed(
    Constants.chatScreen,
    arguments: {
      Constants.contactUID: data['contactUID'],
      Constants.contactName: data['contactName'] ?? "User",
      Constants.contactImage: data['contactImage'] ?? "",
      Constants.groupID: data['groupID'] ?? "",
    },
  );
}


}