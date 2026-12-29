import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:material_ui/material_ui.dart';

import 'firebase_options.dart';
import 'screens/categories_screen.dart';
import 'screens/meal_detail_screen.dart';
import 'services/favorites_service.dart';
import 'services/meal_api_service.dart';
import 'services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  final api = MealApiService();
  final favorites = await FavoritesService.open();
  final navigatorKey = GlobalKey<NavigatorState>();
  final messengerKey = GlobalKey<ScaffoldMessengerState>();

  void openRandomRecipe() {
    navigatorKey.currentState?.push(
      MaterialPageRoute(
        builder: (_) => MealDetailScreen(
          api: api,
          favorites: favorites,
          isRandom: true,
        ),
      ),
    );
  }

  void showForegroundMessage(String title, String body) {
    messengerKey.currentState?.showSnackBar(
      SnackBar(
        content: Text('$title — $body'),
        action: SnackBarAction(
          label: 'Open',
          onPressed: openRandomRecipe,
        ),
      ),
    );
  }

  final notificationService = NotificationService(
    onOpenRandomRecipe: openRandomRecipe,
    onForegroundMessage: showForegroundMessage,
  );
  try {
    await notificationService.init();
  } catch (error) {
    debugPrint('Notification initialization failed: $error');
  }

  runApp(
    RecipeApp(
      api: api,
      favorites: favorites,
      navigatorKey: navigatorKey,
      messengerKey: messengerKey,
    ),
  );

  WidgetsBinding.instance.addPostFrameCallback((_) {
    notificationService.handleInitialMessage();
  });
}

class RecipeApp extends StatelessWidget {
  const RecipeApp({
    super.key,
    required this.api,
    required this.favorites,
    this.navigatorKey,
    this.messengerKey,
  });

  final MealApiService api;
  final FavoritesService favorites;
  final GlobalKey<NavigatorState>? navigatorKey;
  final GlobalKey<ScaffoldMessengerState>? messengerKey;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Recipe App',
      navigatorKey: navigatorKey,
      scaffoldMessengerKey: messengerKey,
      theme: ThemeData(colorSchemeSeed: Colors.deepOrange, useMaterial3: true),
      home: CategoriesScreen(api: api, favorites: favorites),
    );
  }
}
