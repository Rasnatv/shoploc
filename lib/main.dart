//
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:shoploc/app/bloc/authbloc/auth_bloc.dart';
// import 'package:shoploc/app/core/device_helper.dart';
// import 'package:shoploc/app/core/utils/object_factory.dart';
// import 'package:shoploc/app/notification_services.dart';
// import 'package:shoploc/app/router/app_router.dart';
// import 'app/bloc/addressbloc/address_bloc.dart';
// import 'app/bloc/checkout/checkout_bloc.dart';
// import 'app/bloc/counter/counter_bloc.dart';
// import 'app/bloc/counter/counter_event.dart';
// import 'app/bloc/homebloc/home_bloc.dart';
// import 'app/bloc/myorders/myorders_bloc.dart';
// import 'app/bloc/notification/notification_bloc.dart';
// import 'app/bloc/notification/notification_event.dart';
// import 'app/core/services/connectivityservice.dart';
// import 'app/core/services/pushnotificationservice.dart';
// import 'app/no_internetconnection/connectivity_wrapper.dart';
// import 'app/widgets/appsnackbar.dart';
// import 'app/widgets/responsive.dart';
// import 'app/bloc/cartbloc/cart_bloc.dart';
// import 'app/bloc/cartbloc/cart_event.dart';
// import 'app/bloc/whishlistbloc/wishlist_bloc.dart';
// import 'app/bloc/whishlistbloc/wishlist_event.dart';
// import 'package:firebase_core/firebase_core.dart';
// import 'package:firebase_messaging/firebase_messaging.dart';
//
//
// Future<void> main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//   await Firebase.initializeApp();
//   // Portrait off: allow landscape only
//   await SystemChrome.setPreferredOrientations([
//     DeviceOrientation.portraitUp,
//   ]);
//
//   // Initialize SharedPreferences
//   await ObjectFactory().initPrefs();
//
//   // Init Notifications
//   await NotificationService.instance.init();
//   await DeviceHelper.init();
//
//   // Start watching the internet connection
//   await ConnectivityService.instance.init();            // NEW (3)
//
//   // ---------------- push notifications ----------------
//   try {
//     await Firebase.initializeApp();
//     FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
//     await PushNotificationService.instance.init();
//   } catch (e) {
//     debugPrint('Push setup failed: $e');
//   }
//   // ---------------------------------------------------------
//
//   SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
//     statusBarColor: Colors.transparent,
//     statusBarIconBrightness: Brightness.dark,
//     statusBarBrightness: Brightness.light,
//   ));
//
//   await SystemChrome.setPreferredOrientations([
//     DeviceOrientation.portraitUp,
//     DeviceOrientation.portraitDown,
//   ]);
//
//   runApp(const MyApp());
// }
//
// class MyApp extends StatelessWidget {
//   const MyApp({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return MultiBlocProvider(
//       providers: [
//         BlocProvider<AuthBloc>(create: (_) => AuthBloc()),
//         BlocProvider<HomeBloc>(create: (_) => HomeBloc()),
//         BlocProvider<WishlistBloc>(
//           create: (_) => WishlistBloc()..add(const LoadWishlistEvent()),
//         ),
//         BlocProvider<CartBloc>(
//           create: (_) => CartBloc()..add(const LoadCartEvent()),
//         ),
//         BlocProvider<AddressBloc>(create: (_) => AddressBloc()),
//         BlocProvider<CheckoutBloc>(create: (_) => CheckoutBloc()),
//         BlocProvider<OrderBloc>(create: (_) => OrderBloc()),
//         BlocProvider<NotificationBloc>(
//           create: (_) => NotificationBloc()..add(const LoadNotificationsEvent()),
//         ),
//         BlocProvider<CountBloc>(
//           create: (_) => CountBloc()..add(const LoadCartCountEvent()),
//         ),
//       ],
//       child: MaterialApp.router(
//         title: 'Shoploc',
//         debugShowCheckedModeBanner: false,
//         routerConfig: AppRouter.router,
//         scaffoldMessengerKey: AppSnackbar.messengerKey,
//         builder: (context, child) {
//           Responsive.init(context);
//           // NEW (4): shows the No Internet page on top when offline
//           return ConnectivityWrapper(child: child ?? const SizedBox.shrink());
//         },
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shoploc/app/bloc/authbloc/auth_bloc.dart';
import 'package:shoploc/app/core/device_helper.dart';
import 'package:shoploc/app/core/utils/object_factory.dart';
import 'package:shoploc/app/notification_services.dart';
import 'package:shoploc/app/router/app_router.dart';
import 'app/bloc/addressbloc/address_bloc.dart';
import 'app/bloc/checkout/checkout_bloc.dart';
import 'app/bloc/counter/counter_bloc.dart';
import 'app/bloc/counter/counter_event.dart';
import 'app/bloc/homebloc/home_bloc.dart';
import 'app/bloc/myorders/myorders_bloc.dart';
import 'app/bloc/notification/notification_bloc.dart';
import 'app/bloc/notification/notification_event.dart';
import 'app/bloc/recentview/recentview_bloc.dart';
import 'app/core/services/connectivityservice.dart';
import 'app/core/services/pushnotificationservice.dart';
import 'app/no_internetconnection/connectivity_wrapper.dart';
import 'app/widgets/appsnackbar.dart';
import 'app/widgets/responsive.dart';
import 'app/bloc/cartbloc/cart_bloc.dart';
import 'app/bloc/cartbloc/cart_event.dart';
import 'app/bloc/whishlistbloc/wishlist_bloc.dart';
import 'app/bloc/whishlistbloc/wishlist_event.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  // Portrait off: allow landscape only
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  // Initialize SharedPreferences
  await ObjectFactory().initPrefs();

  // Init Notifications
  await NotificationService.instance.init();
  await DeviceHelper.init();

  // Start watching the internet connection
  await ConnectivityService.instance.init();            // NEW (3)

  // ---------------- push notifications ----------------
  try {
    await Firebase.initializeApp();
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    await PushNotificationService.instance.init();
  } catch (e) {
    debugPrint('Push setup failed: $e');
  }
  // ---------------------------------------------------------

  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
  ));

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(create: (_) => AuthBloc()),
        BlocProvider<HomeBloc>(create: (_) => HomeBloc()),
        BlocProvider<RecentViewBloc>(create: (_) => RecentViewBloc()),
        BlocProvider<WishlistBloc>(
          create: (_) => WishlistBloc()..add(const LoadWishlistEvent()),
        ),
        BlocProvider<CartBloc>(
          create: (_) => CartBloc()..add(const LoadCartEvent()),
        ),
        BlocProvider<AddressBloc>(create: (_) => AddressBloc()),
        BlocProvider<CheckoutBloc>(create: (_) => CheckoutBloc()),
        BlocProvider<OrderBloc>(create: (_) => OrderBloc()),
        BlocProvider<NotificationBloc>(
          create: (_) => NotificationBloc()..add(const LoadNotificationsEvent()),
        ),
        BlocProvider<CountBloc>(
          create: (_) => CountBloc()..add(const LoadCartCountEvent()),
        ),
      ],
      child: MaterialApp.router(
        title: 'Shoploc',
        debugShowCheckedModeBanner: false,
        routerConfig: AppRouter.router,
        scaffoldMessengerKey: AppSnackbar.messengerKey,
        builder: (context, child) {
          Responsive.init(context);
          // NEW (4): shows the No Internet page on top when offline
          return ConnectivityWrapper(child: child ?? const SizedBox.shrink());
        },
      ),
    );
  }
}