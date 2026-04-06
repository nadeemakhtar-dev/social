import 'package:adaptive_theme/adaptive_theme.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:provider/provider.dart';
import 'package:social/firebase_options.dart';
import 'package:social/providers/audioController.dart';
import 'package:social/providers/authentication_provider.dart';
import 'package:social/providers/call_provider.dart';
import 'package:social/providers/chat_provider.dart';
import 'package:social/providers/group_provider.dart';
import 'package:social/routes/app_routes.dart';
import 'package:social/services/hive_service.dart';
import 'package:social/services/navigator_service.dart';
import 'package:social/services/notification_service.dart';
import 'package:social/utlities/Constants.dart';


  // isMe
  //   ? MyMessageWidget(
  //       message: msg,
  //       isGroupChat: false,
  //     )
  //   : ContactMessageWidget(
  //       message: msg,
  //       isGroupChat: false,
  //     ),

//   @pragma('vm:entry-point')
// Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
//   await Firebase.initializeApp();
//   print("📩 BACKGROUND MESSAGE");
//   print("DATA: ${message.data}");
//   print("NOTIFICATION: ${message.notification}");
// }

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();

  print("📩 BACKGROUND MESSAGE");

  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  const androidDetails = AndroidNotificationDetails(
    'chat_channel',
    'Chat Notifications',
    importance: Importance.max,
    priority: Priority.high,
  );

  const details = NotificationDetails(android: androidDetails);

  await flutterLocalNotificationsPlugin.show(
    id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
    title:  message.data['title'],
   notificationDetails: details,
  payload :  message.data['body'],
    
  );
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
);
//  await DB.init();
 FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: true,
  );
  final savedThemeMode = await AdaptiveTheme.getThemeMode();

  await HiveService().init(); // 🔥 only once


  // FirebaseMessaging.onBackgroundMessage(_firebaseBackgroundHandler);
  //  final localDS = ChatLocalDS();
  // final repo = ChatRepository(localDS);

  // Background handler
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  // Init local notifications
  await NotificationService().init();
  runApp(
    MultiProvider(providers: [
      ChangeNotifierProvider(create: (_) => AuthenticationProvider()),
      ChangeNotifierProvider(create: (_) => ChatProvider()),
      ChangeNotifierProvider(create: (_) => GroupProvider()),
      ChangeNotifierProvider(create: (_) => CallProvider()),
      ChangeNotifierProvider(create: (_) => AudioController()),
      // ChangeNotifierProvider(create: (_) => ChatProviderLocal(repo)),
  

    ]
    // , child: MyApp(savedThemeMode: savedThemeMode, repo: repo)
      , child: MyApp(savedThemeMode: savedThemeMode)
    ),
  );
    
}

class MyApp extends StatelessWidget {
  //  final ChatRepository repo;
  // const MyApp({super.key, required this.savedThemeMode, required this.repo});
  const MyApp({super.key, required this.savedThemeMode});

  final AdaptiveThemeMode? savedThemeMode;

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return AdaptiveTheme(
      light: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        brightness: Brightness.light,
      ),
      dark: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
         brightness: Brightness.dark
         
         ),
      ),
      initial: savedThemeMode ?? AdaptiveThemeMode.dark,
      builder: (theme, darkTheme) {
        return MaterialApp(
          navigatorKey: navigatorKey,
          title: Constants.appName,
          debugShowCheckedModeBanner: false,
          theme: theme,
          darkTheme: darkTheme,
         initialRoute: Constants.landingScreen,
        routes: AppRoutes.routes,

         
        );
      },
    );
  }
}


// import 'package:adaptive_theme/adaptive_theme.dart';
// import 'package:firebase_core/firebase_core.dart';
// import 'package:firebase_messaging/firebase_messaging.dart';
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';

// import 'package:social/firebase_options.dart';
// import 'package:social/providers/audioController.dart';
// import 'package:social/providers/authentication_provider.dart';
// import 'package:social/providers/call_provider.dart';
// import 'package:social/providers/chat_provider.dart';
// import 'package:social/providers/group_provider.dart';
// import 'package:social/routes/app_routes.dart';
// import 'package:social/utlities/Constants.dart';

// /// ✅ REQUIRED for background notifications (tree shaking safe)
// @pragma('vm:entry-point')
// Future<void> _firebaseBackgroundHandler(RemoteMessage message) async {
//   await Firebase.initializeApp(
//     options: DefaultFirebaseOptions.currentPlatform,
//   );
// }

// Future<void> main() async {
//   WidgetsFlutterBinding.ensureInitialized();

//   /// ✅ Firebase Init
//   await Firebase.initializeApp(
//     options: DefaultFirebaseOptions.currentPlatform,
//   );

//   /// ✅ Register background handler BEFORE runApp
//   FirebaseMessaging.onBackgroundMessage(_firebaseBackgroundHandler);

//   /// ✅ Request notification permission (Android 13 + iOS)
//   await FirebaseMessaging.instance.requestPermission();

//   /// ✅ Get FCM Token (important for chat apps)
//   final fcmToken = await FirebaseMessaging.instance.getToken();
//   debugPrint("🔥 FCM TOKEN: $fcmToken");

//   /// ✅ Handle token refresh
//   FirebaseMessaging.instance.onTokenRefresh.listen((newToken) {
//     debugPrint("🔥 FCM TOKEN REFRESH: $newToken");
//   });

//   /// ✅ Safe theme loading
//   AdaptiveThemeMode? savedThemeMode;
//   try {
//     savedThemeMode = await AdaptiveTheme.getThemeMode();
//   } catch (_) {}

//   runApp(
//     MultiProvider(
//       providers: [
//         ChangeNotifierProvider(create: (_) => AuthenticationProvider()),
//         ChangeNotifierProvider(create: (_) => AudioController()),
//         ChangeNotifierProvider(create: (_) => ChatProvider()),
//         ChangeNotifierProvider(create: (_) => GroupProvider()),
//         ChangeNotifierProvider(create: (_) => CallProvider()),
//       ],
//       child: MyApp(savedThemeMode: savedThemeMode),
//     ),
//   );
// }

// class MyApp extends StatefulWidget {
//   final AdaptiveThemeMode? savedThemeMode;

//   const MyApp({super.key, required this.savedThemeMode});

//   @override
//   State<MyApp> createState() => _MyAppState();
// }

// class _MyAppState extends State<MyApp> {

//   @override
//   void initState() {
//     super.initState();

//     /// ✅ Foreground notification listener
//     FirebaseMessaging.onMessage.listen((RemoteMessage message) {
//       debugPrint("📩 Foreground notification: ${message.notification?.title}");

//       /// TODO: trigger local notification / sound / provider
//     });

//     /// ✅ When user taps notification (background → open app)
//     FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
//       debugPrint("📲 Notification clicked");

//       /// TODO: navigation logic
//       /// example:
//       /// Navigator.pushNamed(context, "/chat", arguments: ...)
//     });

//     /// ✅ When app opened from terminated state via notification
//     _checkInitialMessage();
//   }

//   Future<void> _checkInitialMessage() async {
//     RemoteMessage? initialMessage =
//         await FirebaseMessaging.instance.getInitialMessage();

//     if (initialMessage != null) {
//       debugPrint("🚀 App opened from terminated via notification");

//       /// TODO: navigation logic
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return AdaptiveTheme(
//       light: ThemeData(
//         useMaterial3: true,
//         colorScheme: ColorScheme.fromSeed(
//           seedColor: Colors.blue,
//           brightness: Brightness.light,
//         ),
//       ),
//       dark: ThemeData(
//         useMaterial3: true,
//         colorScheme: ColorScheme.fromSeed(
//           seedColor: Colors.blue,
//           brightness: Brightness.dark,
//         ),
//       ),
//       initial: widget.savedThemeMode ?? AdaptiveThemeMode.dark,
//       builder: (theme, darkTheme) {
//         return MaterialApp(
//           title: Constants.appName,
//           debugShowCheckedModeBanner: false,
//           theme: theme,
//           darkTheme: darkTheme,
//           initialRoute: Constants.landingScreen,
//           routes: AppRoutes.routes,
//         );
//       },
//     );
//   }
// }