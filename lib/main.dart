import 'package:budget/models/budget_hive_model.dart';
import 'package:budget/pages/addpage.dart';
import 'package:budget/pages/times_tabcontent.dart';
import 'package:budget/services/hive_services.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

// Initialize and set the timezone to Istanbul
void setupTimezone() {
  tz.initializeTimeZones();
  tz.setLocalLocation(tz.getLocation('Europe/Istanbul'));
}

// Create a notification channel for Android
Future<void> createNotificationChannel() async {
  const AndroidNotificationChannel channel = AndroidNotificationChannel(
    'schedule_channel', // Channel ID
    'Zamanlı Bildirimler', // Channel name
    description: 'Zaman hakkında örnek bir bildirim.', // Description
    importance: Importance.high,
  );

  await flutterLocalNotificationsPlugin
      .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>()
      ?.createNotificationChannel(channel);
}

// Global instance of FlutterLocalNotificationsPlugin
final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized(); // Ensure Flutter binding
  setupTimezone(); // Setup timezone

  await createNotificationChannel(); // Create Android notification channel

  // Initialization settings for Android
  const AndroidInitializationSettings androidSettings =
      AndroidInitializationSettings('@mipmap/ic_launcher');

  // Initialization settings for iOS
  const DarwinInitializationSettings iosSettings =
      DarwinInitializationSettings();

  const InitializationSettings initSettings = InitializationSettings(
    android: androidSettings,
    iOS: iosSettings,
  );

  // Initialize the notification plugin
  await flutterLocalNotificationsPlugin.initialize(
    initSettings,
    onDidReceiveNotificationResponse: (NotificationResponse response) {
      print('Notification clicked: ${response.payload}');
    },
  );

  // Initialize Hive local database
  await Hive.initFlutter();
  Hive.registerAdapter(BudgetHiveModelAdapter());
  await Hive.openBox<BudgetHiveModel>('hive_budgets');

  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final _date = DateTime.now();

  // Ask for notification permission (Android + iOS)
  Future<void> requestNotificationPermission() async {
    if (defaultTargetPlatform == TargetPlatform.android) {
      final androidImplementation =
          flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();

      final grantedAndroid =
          await androidImplementation?.requestNotificationsPermission();

      final iosImplementation =
          flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>();

      final grantedIOS = await iosImplementation?.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );

      if (grantedAndroid == true || grantedIOS == true) {
        debugPrint('✅ Notification permission granted.');
      } else {
        debugPrint('❌ Notification permission denied.');
      }
    }

    // Handle iOS separately
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      final iosImplementation =
          flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>();

      final granted = await iosImplementation?.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );

      if (granted == true) {
        debugPrint('✅ iOS permission granted.');
      } else {
        debugPrint('❌ iOS permission denied.');
      }
    }
  }

  // Request exact alarm permission for Android 12+
  Future<void> _requestAlarmPermission() async {
    try {
      if (defaultTargetPlatform == TargetPlatform.android) {
        final androidImpl = flutterLocalNotificationsPlugin
            .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin>();

        await androidImpl?.requestExactAlarmsPermission();

        final granted = await androidImpl?.requestNotificationsPermission();
        debugPrint('Alarm permission status: $granted');
      }
    } catch (e) {
      debugPrint('Alarm permission error: $e');
    }
  }

  // Schedule a daily notification if no expenses exist today
  Future<void> scheduleNotification() async {
    try {
      final scheduledTime =
          tz.TZDateTime.now(tz.local).add(const Duration(seconds: 15));

      debugPrint('⏰ Notification scheduled at: $scheduledTime');

      const androidNotification = AndroidNotificationDetails(
        "schedule_channel",
        "Zamanlı Bildirimler",
        channelDescription: "Zaman hakkında örnek bir bildirim.",
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
        enableVibration: true,
        timeoutAfter: 30000,
      );

      final budgets = HiveServices.getAll();

      // Filter today’s expenses
      final expenses = budgets
          .where((element) =>
              element.isIncome == false &&
              _date.year == element.date.year &&
              _date.month == element.date.month &&
              _date.day == element.date.day)
          .toList();

      // Only show notification if no expenses are recorded today
      if (expenses.isEmpty) {
        await flutterLocalNotificationsPlugin.zonedSchedule(
          1008,
          'Create your budget',
          'Add your first expense of the day...',
          _nextInstanceOfTwelve(), // Schedule at 12:00
          const NotificationDetails(android: androidNotification),
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        );
      }

      debugPrint('✅ Scheduled notification successfully.');
      await _checkPendingNotifications();
    } catch (e) {
      debugPrint('❌ Schedule error: $e');
    }
  }

  // Calculate the next 12:00 noon time
  tz.TZDateTime _nextInstanceOfTwelve() {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled =
        tz.TZDateTime(tz.local, now.year, now.month, now.day, 12, 0);
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }

  // Log pending notifications (debug purpose)
  Future<void> _checkPendingNotifications() async {
    try {
      final pendingNotifications =
          await flutterLocalNotificationsPlugin.pendingNotificationRequests();
      debugPrint('📋 Pending notifications: ${pendingNotifications.length}');

      for (final notification in pendingNotifications) {
        debugPrint('   - ID: ${notification.id}');
        debugPrint('   - Title: ${notification.title}');
        debugPrint('   - Body: ${notification.body}');
      }
    } catch (e) {
      debugPrint('Error checking pending notifications: $e');
    }
  }

  @override
  void initState() {
    super.initState();
    _initializeNotifications(); // Initialize all notification setup
  }

  // Send an immediate test notification
  Future<void> testImmediateNotification() async {
    try {
      const androidNotification = AndroidNotificationDetails(
        "schedule_channel",
        "Zamanlı Bildirimler",
        channelDescription: "Zaman hakkında örnek bir bildirim.",
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
      );

      await flutterLocalNotificationsPlugin.show(
        999,
        'Test Notification',
        'This is an instant test notification ✅',
        const NotificationDetails(android: androidNotification),
      );

      debugPrint('✅ Test notification sent.');
    } catch (e) {
      debugPrint('❌ Test notification error: $e');
    }
  }

  // Main function to initialize and schedule notifications
  Future<void> _initializeNotifications() async {
    await requestNotificationPermission();
    await _requestAlarmPermission();
    await testImmediateNotification();
    await scheduleNotification();
    print("✅ Notifications initialized and scheduled");
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Budget App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF7F8FA),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 8),
          labelStyle: const TextStyle(fontSize: 14),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue,
            foregroundColor: Colors.white,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            textStyle: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
          centerTitle: true,
          elevation: 0,
        ),
      ),
      home: const MyHomePage(),
    );
  }
}

// Home page with tabs for "Home" and "Add" pages
class MyHomePage extends ConsumerWidget {
  const MyHomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isWide = MediaQuery.of(context).size.width > 800;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(100),
          child: AppBar(
            automaticallyImplyLeading: false,
            titleSpacing: 0,
            title: kIsWeb
                ? Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "💰 Budget App",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 22,
                            color: Colors.white,
                          ),
                        ),
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(
                              vertical: 4, horizontal: 12),
                          child: const Text(
                            "Web Version",
                            style: TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                                fontWeight: FontWeight.w500),
                          ),
                        ),
                      ],
                    ),
                  )
                : const Text("Budget App"),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(40),
              child: Container(
                color: Colors.blue.shade700,
                padding: EdgeInsets.symmetric(
                    horizontal: isWide ? 150 : 16, vertical: 4),
                child: const TabBar(
                  labelColor: Colors.white,
                  unselectedLabelColor: Colors.white70,
                  indicatorColor: Colors.white,
                  tabs: [
                    Tab(text: "Home"),
                    Tab(text: "Add"),
                  ],
                ),
              ),
            ),
          ),
        ),
        body: const TabBarView(
          children: [
            TimesTabContent(), // Main tab content (expenses list)
            AddPage(), // Add new budget entry
          ],
        ),
      ),
    );
  }
}
