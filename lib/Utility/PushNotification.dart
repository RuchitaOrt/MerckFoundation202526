import 'dart:convert';
import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:merckfoundation_252026/Utility/showdailog.dart';
import 'package:merckfoundation_252026/const/GlobalLists.dart';
import 'package:merckfoundation_252026/main.dart';
import 'package:merckfoundation_252026/screens/DetailsScreen/DetailScreen.dart';
import 'package:merckfoundation_252026/service/SpashService.dart';

class PushNotifications {
  static final FirebaseMessaging _messaging =
      FirebaseMessaging.instance;
       String? deviceId;

  static final FlutterLocalNotificationsPlugin _fln =
      FlutterLocalNotificationsPlugin();
      static void _saveNotificationData(Map<String, dynamic> data) {
  GlobalLists.launchedFromNotification = true;
  GlobalLists.notificationData = data;
}
static void _handleNavigation(Map<String, dynamic> data) {
  debugPrint("========== HANDLE NOTIFICATION ==========");
  debugPrint("DATA: $data");

  final articleId = data['article_id']?.toString() ?? '';
  final languageId = data['language_id']?.toString() ?? '';

  if (articleId.isEmpty || languageId.isEmpty) {
    debugPrint("Missing article_id or language_id");
    return;
  }

  WidgetsBinding.instance.addPostFrameCallback((_) {
    final navigator = routeGlobalKey.currentState;

    if (navigator == null) {
      debugPrint("Navigator is null");
      return;
    }

    debugPrint("Navigating to DetailScreen");

    navigator.push(
      MaterialPageRoute(
        builder: (_) => DetailScreen(
          "",
          "",
          title: data['title']?.toString() ?? '',
          articleId: articleId,
          languageId: languageId,
          isDetailApiCalled: true,
          shareLink: data['shareLink']?.toString() ?? '',
          menuID: data['menuID']?.toString() ?? '',
          isComingFromNotication: true,
        ),
      ),
    );
  });
}
// static void _handleNavigation(Map<String, dynamic> data) {
//   debugPrint("========== NOTIFICATION NAVIGATION ==========");
//   debugPrint("Notification Data: $data");

//   final articleId = data['article_id']?.toString() ?? '';
//   final languageId = data['language_id']?.toString() ?? '';

//   if (articleId.isEmpty || languageId.isEmpty) {
//     debugPrint("ERROR: article_id or language_id is missing");
//     return;
//   }

//   final navigator = routeGlobalKey.currentState;

//   if (navigator == null) {
//     debugPrint("ERROR: Navigator is not ready");
//     return;
//   }

//   navigator.push(
//     MaterialPageRoute(
//       builder: (_) => DetailScreen(
//         "",
//         "",
//         title: data['title']?.toString() ?? '',
//         articleId: articleId,
//         languageId: languageId,
//         isDetailApiCalled: true,
//         shareLink: data['shareLink']?.toString() ?? '',
//         menuID: data['menuID']?.toString() ?? '',
//         isComingFromNotication: true,
//       ),
//     ),
//   );
// }
// static void _handleNavigation(Map<String, dynamic> data) {
//   print("Notification Data: $data");
   
//   // GlobalLists.notificationData = data;
//   // GlobalLists.launchedFromNotification = true;
//   routeGlobalKey.currentState?.push(
//     MaterialPageRoute(
//       builder: (_) => DetailScreen(
//         "",
//         "",
//         title: data["title"] ?? "",
//         articleId: data["article_id"] ?? "",
//         languageId: data["language_id"] ?? "",
//         isDetailApiCalled: true,
//         shareLink: data["shareLink"] ?? "",
//         menuID: data["menuID"] ?? "",
//         isComingFromNotication:true
//       ),
//     ),
//   );
// }
  static Future<void> init() async {

    await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    ); 
    if (Platform.isIOS) {
  await _messaging.setForegroundNotificationPresentationOptions(
    alert: true,
    badge: true,
    sound: true,
  );
}
FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
   print("========== BACKGROUND TAP ==========");
  print("Data : ${message.data}");
  print("Data JSON : ${jsonEncode(message.data)}");
  print("===================================");
debugPrint("BACKGROUND NOTIFICATION CLICKED");
  debugPrint("DATA: ${message.data}");

  _handleNavigation(message.data);
});
   // final token = await _messaging.getToken();
    try {
      if (Platform.isIOS) {
  String? apnsToken;

  while (apnsToken == null) {
    await Future.delayed(
      const Duration(seconds: 1),
    );

    apnsToken =
        await _messaging.getAPNSToken();

    print("APNS = $apnsToken");
  }
}

    final token = await _messaging.getToken();
    
    GlobalLists.fcmtokenvalue=token!;
    print("FCM TOKEN: $token");
    // showToast("FCM: $token");
    if (token != null && token.isNotEmpty) {

        GlobalLists.fcmtokenvalue = token;

        print("FCM TOKEN : $token");
 print("deviceid : ${GlobalLists.deviceid},");

   print("_getFCMTOKEN  ${GlobalLists.fcmtokenvalue }");
       await SplashService().saveDeviceToken(
          routeGlobalKey.currentContext!,
          deviceId: GlobalLists.deviceid,
          fcmToken: GlobalLists.fcmtokenvalue,
        );
        // await SplashService().saveDeviceToken(
        //   routeGlobalKey.currentContext!,
        //   deviceId: GlobalLists.deviceid,
        //   fcmToken: token,
        // );
      }
  } catch (e) {
    print("TOKEN ERROR: ${e.toString()}");
    // showToast("ERROR: $e");
  }
    // print("🔥 FCM TOKEN: $token");

  //   FirebaseMessaging.onMessage.listen((message) {
  //     if (message.notification != null) {
  //        print("========== FOREGROUND ==========");
  // print("Title: ${message.notification?.title}");
  // print("Body : ${message.notification?.body}");
  // print("Data : ${message.data}");
  // print("Data JSON : ${jsonEncode(message.data)}");
  // print("===============================");

  //       showNotification(
  //         title: message.notification!.title,
  //         body: message.notification!.body,
  //           payload: jsonEncode(message.data),
  //       );
  //     }
  //   });
FirebaseMessaging.onMessage.listen((RemoteMessage message) {
  debugPrint("========== FOREGROUND NOTIFICATION ==========");
  debugPrint("Title: ${message.notification?.title}");
  debugPrint("Body: ${message.notification?.body}");
  debugPrint("Data: ${message.data}");
  debugPrint("==============================================");

  final title = message.notification?.title ?? message.data['title'] ?? '';
  final body = message.notification?.body ?? message.data['body'] ?? '';

  showNotification(
    title: title,
    body: body,
    payload: jsonEncode(message.data),
  );
});
    RemoteMessage? initialMessage =
    await FirebaseMessaging.instance.getInitialMessage();

if (initialMessage != null) {
 
    print("========== TERMINATED ==========");
  print("Data : ${initialMessage.data}");
  print("Data JSON : ${jsonEncode(initialMessage.data)}");
  print("===============================");

  _saveNotificationData(initialMessage.data);

}
  }
static Future<void> localNotiInit() async {
  const AndroidInitializationSettings androidSettings =
      AndroidInitializationSettings('@mipmap/ic_launcher');

  const DarwinInitializationSettings iosSettings =
      DarwinInitializationSettings(
    requestAlertPermission: true,
    requestBadgePermission: true,
    requestSoundPermission: true,
  );

  const InitializationSettings settings = InitializationSettings(
    android: androidSettings,
    iOS: iosSettings,
  );

  await _fln.initialize(
    settings,
    onDidReceiveNotificationResponse: (details) {
  debugPrint("========== LOCAL NOTIFICATION CLICKED ==========");
  debugPrint("Payload: ${details.payload}");

  if (details.payload == null || details.payload!.isEmpty) {
    debugPrint("Notification payload is empty");
    return;
  }

  try {
    final Map<String, dynamic> data =
        jsonDecode(details.payload!);

    debugPrint("Decoded notification data: $data");

    _handleNavigation(data);
  } catch (e) {
    debugPrint("Notification navigation error: $e");
  }

  //   onDidReceiveNotificationResponse: (details) {
  //     print("Notification tapped: ${details.payload}");
  //     if (details.payload != null) {
  //   final data = jsonDecode(details.payload!);

  //   _handleNavigation(data);
  // }
    },
  );
}
  static Future<void> showNotification({String? title, String? body,  String? payload,}) async {
    const androidDetails = AndroidNotificationDetails(
      'channel_id',
      'channel_name',
      importance: Importance.max,
      priority: Priority.high,
    );

   const details = NotificationDetails(
  android: androidDetails,
  // iOS: DarwinNotificationDetails(),
  iOS: const DarwinNotificationDetails(
  presentAlert: true,
  presentBadge: true,
  presentSound: true,
),
);

    await _fln.show(0, title, body, details, payload: payload,);
  }
}
