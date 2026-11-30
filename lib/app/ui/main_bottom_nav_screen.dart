// //
// // import 'package:flutter/material.dart';
// // import 'package:flutter_bloc/flutter_bloc.dart';
// // import '../bloc/authbloc/auth_bloc.dart';
// // import '../bloc/cartbloc/cart_bloc.dart';
// // import '../bloc/cartbloc/cart_event.dart';
// // import '../bloc/cartbloc/cart_state.dart';
// // import '../bloc/whishlistbloc/wishlist_state.dart';
// // import '../core/utils/object_factory.dart';
// // import '../bloc/whishlistbloc/wishlist_bloc.dart';
// // import '../bloc/whishlistbloc/wishlist_event.dart';
// // import '../core/theme/app_colors.dart';
// // import 'cart_screen.dart';
// // import 'categories_screen.dart';
// // import 'home_screen.dart';
// // import 'profile_screen.dart';
// // import 'wishlist_screen.dart';
// //
// // class MainBottomNavScreen extends StatefulWidget {
// //   final int initialIndex;
// //
// //   /// Changes on every `/home?tab=0&t=...` jump so the shell switches tab
// //   /// even when the tab number itself did not change.
// //   final String? switchKey;
// //
// //   const MainBottomNavScreen({
// //     super.key,
// //     this.initialIndex = 0,
// //     this.switchKey,
// //   });
// //
// //   @override
// //   State<MainBottomNavScreen> createState() => _MainBottomNavScreenState();
// // }
// //
// // class _MainBottomNavScreenState extends State<MainBottomNavScreen> {
// //   late int _currentIndex;
// //
// //   @override
// //   void initState() {
// //     super.initState();
// //     _currentIndex = widget.initialIndex;
// //   }
// //
// //   /// `context.go('/home?tab=3')` while Home is already open changes the tab.
// //   @override
// //   void didUpdateWidget(covariant MainBottomNavScreen oldWidget) {
// //     super.didUpdateWidget(oldWidget);
// //     if (oldWidget.initialIndex != widget.initialIndex ||
// //         oldWidget.switchKey != widget.switchKey) {
// //       setState(() => _currentIndex = widget.initialIndex);
// //     }
// //   }
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     final screens = <Widget>[
// //       HomeScreen(
// //         onNavigateToCategory: () => setState(() => _currentIndex = 1),
// //       ),
// //       const CategoriesScreen(),
// //       WishlistScreen(onGoShopping: () => setState(() => _currentIndex = 0)),
// //       CartScreen(onGoShopping: () => setState(() => _currentIndex = 0)),
// //       const ProfileScreen(),
// //     ];
// //
// //     return BlocListener<AuthBloc, AuthState>(
// //       // login from ANY place (Profile tab, product page, onboarding):
// //       // reload cart + wishlist so no tab keeps the old guest / error view
// //       listenWhen: (prev, cur) => cur is AuthenticatedState,
// //       listener: (context, state) {
// //         context.read<CartBloc>().add(const LoadCartEvent());
// //         context.read<WishlistBloc>().add(const LoadWishlistEvent());
// //       },
// //       child: Scaffold(
// //         body: IndexedStack(index: _currentIndex, children: screens),
// //         bottomNavigationBar: Container(
// //           decoration: const BoxDecoration(
// //             color: AppColors.surface,
// //             border: Border(top: BorderSide(color: AppColors.borderLight)),
// //             boxShadow: [
// //               BoxShadow(
// //                 color: AppColors.shadow,
// //                 blurRadius: 10,
// //                 offset: Offset(0, -2),
// //               ),
// //             ],
// //           ),
// //           child: SafeArea(
// //             child: Padding(
// //               padding: const EdgeInsets.symmetric(vertical: 6),
// //               child: Row(
// //                 mainAxisAlignment: MainAxisAlignment.spaceAround,
// //                 children: [
// //                   _item(0, Icons.home_outlined, Icons.home_rounded, 'Home'),
// //                   _item(1, Icons.dashboard_outlined, Icons.dashboard_rounded,
// //                       'Categories'),
// //                   _item(2, Icons.favorite_border_rounded, Icons.favorite_rounded,
// //                       'Wishlist'),
// //                   _item(3, Icons.shopping_bag_outlined,
// //                       Icons.shopping_bag_rounded, 'Cart'),
// //                   _item(4, Icons.person_outline_rounded, Icons.person_rounded,
// //                       'Profile'),
// //                 ],
// //               ),
// //             ),
// //           ),
// //         ),
// //       ),
// //     );
// //   }
// //
// //   bool get _loggedIn => ObjectFactory().prefs.isLoggedIn() ?? false;
// //
// //   /// Tab switch: always show the right thing for the current session.
// //   /// logged out -> clear old data (guest view); logged in + list on screen ->
// //   /// silent refresh; logged in + nothing loaded yet -> full load with loader.
// //   void _syncCart() {
// //     final bloc = context.read<CartBloc>();
// //     if (!_loggedIn) {
// //       bloc.add(const ResetCartEvent());
// //     } else if (bloc.state is CartLoadedState) {
// //       bloc.add(const RefreshCartEvent());
// //     } else {
// //       bloc.add(const LoadCartEvent());
// //     }
// //   }
// //
// //   void _syncWishlist() {
// //     final bloc = context.read<WishlistBloc>();
// //     if (!_loggedIn) {
// //       bloc.add(const ResetWishlistEvent());
// //     } else if (bloc.state is WishlistLoadedState) {
// //       bloc.add(const RefreshWishlistEvent());
// //     } else {
// //       bloc.add(const LoadWishlistEvent());
// //     }
// //   }
// //
// //   Widget _item(int index, IconData icon, IconData activeIcon, String label) {
// //     final selected = _currentIndex == index;
// //     final color = selected ? AppColors.primary : AppColors.textTertiary;
// //     return GestureDetector(
// //       onTap: () {
// //         setState(() => _currentIndex = index);
// //         if (index == 2) _syncWishlist();
// //         if (index == 3) _syncCart();
// //       },
// //       behavior: HitTestBehavior.opaque,
// //       child: Padding(
// //         padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
// //         child: Column(
// //           mainAxisSize: MainAxisSize.min,
// //           children: [
// //             Icon(selected ? activeIcon : icon, size: 24, color: color),
// //             const SizedBox(height: 3),
// //             Text(
// //               label,
// //               style: TextStyle(
// //                 fontSize: 11,
// //                 fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
// //                 color: color,
// //               ),
// //             ),
// //           ],
// //         ),
// //       ),
// //     );
// //   }
// // }
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import '../bloc/authbloc/auth_bloc.dart';
// import '../bloc/cartbloc/cart_bloc.dart';
// import '../bloc/cartbloc/cart_event.dart';
// import '../bloc/cartbloc/cart_state.dart';
// import '../bloc/homebloc/home_bloc.dart';
// import '../bloc/homebloc/home_event.dart';
// import '../bloc/homebloc/home_state.dart';
// import '../bloc/whishlistbloc/wishlist_state.dart';
// import '../core/services/connectivityservice.dart';
// import '../core/utils/object_factory.dart';
// import '../bloc/whishlistbloc/wishlist_bloc.dart';
// import '../bloc/whishlistbloc/wishlist_event.dart';
// import '../core/theme/app_colors.dart';
// import 'cart_screen.dart';
// import 'categories_screen.dart';
// import 'home_screen.dart';
// import 'profile_screen.dart';
// import 'wishlist_screen.dart';
//
// class MainBottomNavScreen extends StatefulWidget {
//   final int initialIndex;
//
//   /// Changes on every `/home?tab=0&t=...` jump so the shell switches tab
//   /// even when the tab number itself did not change.
//   final String? switchKey;
//
//   const MainBottomNavScreen({
//     super.key,
//     this.initialIndex = 0,
//     this.switchKey,
//   });
//
//   @override
//   State<MainBottomNavScreen> createState() => _MainBottomNavScreenState();
// }
//
// class _MainBottomNavScreenState extends State<MainBottomNavScreen> {
//   /// Home data is only re-fetched on a tab switch when it is older than this
//   /// (cart / wishlist are always re-fetched, they are cheap and change often).
//   static const Duration _homeStale = Duration(minutes: 2);
//
//   late int _currentIndex;
//   DateTime? _lastHomeSync;
//
//   @override
//   void initState() {
//     super.initState();
//     _currentIndex = widget.initialIndex;
//     _lastHomeSync = DateTime.now(); // HomeScreen loads itself on first build
//
//     // 401 cleared the session somewhere -> rebuild every tab as guest
//     ObjectFactory().apiClient.sessionExpired.addListener(_onSessionExpired);
//     // internet came back -> reload whatever the current tab needs
//     ConnectivityService.instance.isOnline.addListener(_onConnectivityChanged);
//
//     // Opened straight on Cart / Wishlist (e.g. `/home?tab=3`): load it now.
//     // Home (0) and Categories (1) load themselves on first build.
//     if (_currentIndex >= 2) _syncTabAfterFrame(_currentIndex);
//   }
//
//   @override
//   void dispose() {
//     ObjectFactory().apiClient.sessionExpired.removeListener(_onSessionExpired);
//     ConnectivityService.instance.isOnline
//         .removeListener(_onConnectivityChanged);
//     super.dispose();
//   }
//
//   /// `context.go('/home?tab=3')` while Home is already open changes the tab.
//   /// Before, the tab changed but NO api call was made - now it syncs too.
//   @override
//   void didUpdateWidget(covariant MainBottomNavScreen oldWidget) {
//     super.didUpdateWidget(oldWidget);
//     if (oldWidget.initialIndex != widget.initialIndex ||
//         oldWidget.switchKey != widget.switchKey) {
//       setState(() => _currentIndex = widget.initialIndex);
//       _syncTabAfterFrame(widget.initialIndex);
//     }
//   }
//
//   bool get _loggedIn => ObjectFactory().prefs.isLoggedIn() ?? false;
//
//   // ------------------------------------------------------------------
//   // listeners
//   // ------------------------------------------------------------------
//
//   void _onSessionExpired() {
//     if (!mounted) return;
//     context.read<CartBloc>().add(const ResetCartEvent());
//     context.read<WishlistBloc>().add(const ResetWishlistEvent());
//     setState(() {}); // Profile / Cart / Wishlist re-read the login flag
//   }
//
//   void _onConnectivityChanged() {
//     if (!mounted) return;
//     if (ConnectivityService.instance.isOnline.value) {
//       _syncTab(_currentIndex);
//     }
//   }
//
//   // ------------------------------------------------------------------
//   // tab switching + api sync
//   // ------------------------------------------------------------------
//
//   /// One place for every tab change (tap, callbacks, router jump).
//   void _selectTab(int index) {
//     setState(() => _currentIndex = index);
//     _syncTab(index);
//   }
//
//   void _syncTabAfterFrame(int index) {
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       if (mounted && _currentIndex == index) _syncTab(index);
//     });
//   }
//
//   void _syncTab(int index) {
//     switch (index) {
//       case 0:
//         _syncHome();
//         break;
//       case 2:
//         _syncWishlist();
//         break;
//       case 3:
//         _syncCart();
//         break;
//       default:
//         break; // Categories has its own bloc; Profile only reads prefs
//     }
//   }
//
//   void _syncHome() {
//     final bloc = context.read<HomeBloc>();
//     final s = bloc.state;
//     if (s is HomeLoadingState) return;
//
//     if (s is HomeLoadedState) {
//       // keep the content on screen; only refresh when it is getting old
//       final last = _lastHomeSync;
//       if (last != null && DateTime.now().difference(last) < _homeStale) return;
//       _lastHomeSync = DateTime.now();
//       bloc.add(const RefreshHomeDataEvent());
//     } else {
//       // never loaded / failed earlier (e.g. app opened offline) -> load again
//       _lastHomeSync = DateTime.now();
//       bloc.add(const LoadHomeDataEvent());
//     }
//   }
//
//   /// logged out -> clear old data (guest view); logged in + list on screen ->
//   /// silent refresh; logged in + nothing loaded yet -> full load with loader.
//   void _syncCart() {
//     final bloc = context.read<CartBloc>();
//     if (!_loggedIn) {
//       bloc.add(const ResetCartEvent());
//     } else if (bloc.state is CartLoadingState) {
//       return; // a load is already running
//     } else if (bloc.state is CartLoadedState) {
//       bloc.add(const RefreshCartEvent());
//     } else {
//       bloc.add(const LoadCartEvent());
//     }
//   }
//
//   void _syncWishlist() {
//     final bloc = context.read<WishlistBloc>();
//     if (!_loggedIn) {
//       bloc.add(const ResetWishlistEvent());
//     } else if (bloc.state is WishlistLoadingState) {
//       return; // a load is already running
//     } else if (bloc.state is WishlistLoadedState) {
//       bloc.add(const RefreshWishlistEvent());
//     } else {
//       bloc.add(const LoadWishlistEvent());
//     }
//   }
//
//   // ------------------------------------------------------------------
//   // build
//   // ------------------------------------------------------------------
//
//   @override
//   Widget build(BuildContext context) {
//     final screens = <Widget>[
//       HomeScreen(
//         onNavigateToCategory: () => _selectTab(1),
//       ),
//       const CategoriesScreen(),
//       WishlistScreen(onGoShopping: () => _selectTab(0)),
//       CartScreen(onGoShopping: () => _selectTab(0)),
//       // NOT const: a const widget is never rebuilt by the parent, so Profile
//       // kept showing the "Sign in" card after a login done on Cart / Wishlist.
//       // The key also forces a clean rebuild whenever the login state flips.
//       ProfileScreen(key: ValueKey<bool>(_loggedIn)),
//     ];
//
//     return BlocListener<AuthBloc, AuthState>(
//       // login from ANY place (Profile tab, cart / wishlist guest view,
//       // product page, onboarding): reload cart + wishlist and rebuild all
//       // tabs so none of them keeps the old guest view
//       listenWhen: (prev, cur) => cur is AuthenticatedState,
//       listener: (context, state) {
//         context.read<CartBloc>().add(const LoadCartEvent());
//         context.read<WishlistBloc>().add(const LoadWishlistEvent());
//         setState(() {});
//       },
//       child: Scaffold(
//         body: IndexedStack(index: _currentIndex, children: screens),
//         bottomNavigationBar: Container(
//           decoration: const BoxDecoration(
//             color: AppColors.surface,
//             border: Border(top: BorderSide(color: AppColors.borderLight)),
//             boxShadow: [
//               BoxShadow(
//                 color: AppColors.shadow,
//                 blurRadius: 10,
//                 offset: Offset(0, -2),
//               ),
//             ],
//           ),
//           child: SafeArea(
//             child: Padding(
//               padding: const EdgeInsets.symmetric(vertical: 6),
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceAround,
//                 children: [
//                   _item(0, Icons.home_outlined, Icons.home_rounded, 'Home'),
//                   _item(1, Icons.dashboard_outlined, Icons.dashboard_rounded,
//                       'Categories'),
//                   _item(2, Icons.favorite_border_rounded, Icons.favorite_rounded,
//                       'Wishlist'),
//                   _item(3, Icons.shopping_bag_outlined,
//                       Icons.shopping_bag_rounded, 'Cart'),
//                   _item(4, Icons.person_outline_rounded, Icons.person_rounded,
//                       'Profile'),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _item(int index, IconData icon, IconData activeIcon, String label) {
//     final selected = _currentIndex == index;
//     final color = selected ? AppColors.primary : AppColors.textTertiary;
//     return GestureDetector(
//       onTap: () => _selectTab(index),
//       behavior: HitTestBehavior.opaque,
//       child: Padding(
//         padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Icon(selected ? activeIcon : icon, size: 24, color: color),
//             const SizedBox(height: 3),
//             Text(
//               label,
//               style: TextStyle(
//                 fontSize: 11,
//                 fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
//                 color: color,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/authbloc/auth_bloc.dart';
import '../bloc/cartbloc/cart_bloc.dart';
import '../bloc/cartbloc/cart_event.dart';
import '../bloc/cartbloc/cart_state.dart';
import '../bloc/homebloc/home_bloc.dart';
import '../bloc/homebloc/home_event.dart';
import '../bloc/homebloc/home_state.dart';
import '../bloc/whishlistbloc/wishlist_state.dart';
import '../core/services/connectivityservice.dart';
import '../core/utils/object_factory.dart';
import '../bloc/whishlistbloc/wishlist_bloc.dart';
import '../bloc/whishlistbloc/wishlist_event.dart';
import '../core/theme/app_colors.dart';
import 'cart_screen.dart';
import 'categories_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'wishlist_screen.dart';

class MainBottomNavScreen extends StatefulWidget {
  final int initialIndex;

  /// Changes on every `/home?tab=0&t=...` jump so the shell switches tab
  /// even when the tab number itself did not change.
  final String? switchKey;

  const MainBottomNavScreen({
    super.key,
    this.initialIndex = 0,
    this.switchKey,
  });

  @override
  State<MainBottomNavScreen> createState() => _MainBottomNavScreenState();
}

class _MainBottomNavScreenState extends State<MainBottomNavScreen> {
  late int _currentIndex;

  /// Changing it rebuilds the Categories tab -> its bloc calls the api again.
  int _catVersion = 0;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;

    // 401 cleared the session somewhere -> rebuild every tab as guest
    ObjectFactory().apiClient.sessionExpired.addListener(_onSessionExpired);
    // internet came back -> reload whatever the current tab needs
    ConnectivityService.instance.isOnline.addListener(_onConnectivityChanged);

    // Opened straight on Cart / Wishlist (e.g. `/home?tab=3`): load it now.
    // Home (0) and Categories (1) load themselves on first build.
    if (_currentIndex >= 2) _syncTabAfterFrame(_currentIndex);
  }

  @override
  void dispose() {
    ObjectFactory().apiClient.sessionExpired.removeListener(_onSessionExpired);
    ConnectivityService.instance.isOnline
        .removeListener(_onConnectivityChanged);
    super.dispose();
  }

  /// `context.go('/home?tab=3')` while Home is already open changes the tab.
  /// Before, the tab changed but NO api call was made - now it syncs too.
  @override
  void didUpdateWidget(covariant MainBottomNavScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialIndex != widget.initialIndex ||
        oldWidget.switchKey != widget.switchKey) {
      setState(() => _currentIndex = widget.initialIndex);
      _syncTabAfterFrame(widget.initialIndex);
    }
  }

  bool get _loggedIn => ObjectFactory().prefs.isLoggedIn() ?? false;

  // ------------------------------------------------------------------
  // listeners
  // ------------------------------------------------------------------

  void _onSessionExpired() {
    if (!mounted) return;
    context.read<CartBloc>().add(const ResetCartEvent());
    context.read<WishlistBloc>().add(const ResetWishlistEvent());
    setState(() {}); // Profile / Cart / Wishlist re-read the login flag
  }

  void _onConnectivityChanged() {
    if (!mounted) return;
    if (ConnectivityService.instance.isOnline.value) {
      _syncTab(_currentIndex);
    }
  }

  // ------------------------------------------------------------------
  // tab switching + api sync
  // ------------------------------------------------------------------

  /// One place for every tab change (tap, callbacks, router jump).
  void _selectTab(int index) {
    setState(() => _currentIndex = index);
    _syncTab(index);
  }

  void _syncTabAfterFrame(int index) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _currentIndex == index) _syncTab(index);
    });
  }

  void _syncTab(int index) {
    switch (index) {
      case 0:
        _syncHome();
        break;
      case 1:
        setState(() => _catVersion++);
        break;
      case 2:
        _syncWishlist();
        break;
      case 3:
        _syncCart();
        break;
      default:
        break; // Profile has no api: it only reads prefs (rebuilt on switch)
    }
  }

  void _syncHome() {
    final bloc = context.read<HomeBloc>();
    final s = bloc.state;
    if (s is HomeLoadingState) return;
    bloc.add(s is HomeLoadedState
        ? const RefreshHomeDataEvent()
        : const LoadHomeDataEvent());
  }

  /// logged out -> clear old data (guest view); logged in + list on screen ->
  /// silent refresh; logged in + nothing loaded yet -> full load with loader.
  void _syncCart() {
    final bloc = context.read<CartBloc>();
    if (!_loggedIn) {
      bloc.add(const ResetCartEvent());
    } else if (bloc.state is CartLoadingState) {
      return; // a load is already running
    } else if (bloc.state is CartLoadedState) {
      bloc.add(const RefreshCartEvent());
    } else {
      bloc.add(const LoadCartEvent());
    }
  }

  void _syncWishlist() {
    final bloc = context.read<WishlistBloc>();
    if (!_loggedIn) {
      bloc.add(const ResetWishlistEvent());
    } else if (bloc.state is WishlistLoadingState) {
      return; // a load is already running
    } else if (bloc.state is WishlistLoadedState) {
      bloc.add(const RefreshWishlistEvent());
    } else {
      bloc.add(const LoadWishlistEvent());
    }
  }

  // ------------------------------------------------------------------
  // build
  // ------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final screens = <Widget>[
      HomeScreen(
        onNavigateToCategory: () => _selectTab(1),
      ),
      CategoriesScreen(key: ValueKey<int>(_catVersion)),
      WishlistScreen(onGoShopping: () => _selectTab(0)),
      CartScreen(onGoShopping: () => _selectTab(0)),
      // NOT const: a const widget is never rebuilt by the parent, so Profile
      // kept showing the "Sign in" card after a login done on Cart / Wishlist.
      // The key also forces a clean rebuild whenever the login state flips.
      ProfileScreen(key: ValueKey<bool>(_loggedIn)),
    ];

    return BlocListener<AuthBloc, AuthState>(
      // login from ANY place (Profile tab, cart / wishlist guest view,
      // product page, onboarding): reload cart + wishlist and rebuild all
      // tabs so none of them keeps the old guest view
      listenWhen: (prev, cur) => cur is AuthenticatedState,
      listener: (context, state) {
        context.read<CartBloc>().add(const LoadCartEvent());
        context.read<WishlistBloc>().add(const LoadWishlistEvent());
        setState(() {});
      },
      child: Scaffold(
        body: IndexedStack(index: _currentIndex, children: screens),
        bottomNavigationBar: Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(top: BorderSide(color: AppColors.borderLight)),
            boxShadow: [
              BoxShadow(
                color: AppColors.shadow,
                blurRadius: 10,
                offset: Offset(0, -2),
              ),
            ],
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _item(0, Icons.home_outlined, Icons.home_rounded, 'Home'),
                  _item(1, Icons.dashboard_outlined, Icons.dashboard_rounded,
                      'Categories'),
                  _item(2, Icons.favorite_border_rounded, Icons.favorite_rounded,
                      'Wishlist'),
                  _item(3, Icons.shopping_bag_outlined,
                      Icons.shopping_bag_rounded, 'Cart'),
                  _item(4, Icons.person_outline_rounded, Icons.person_rounded,
                      'Profile'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _item(int index, IconData icon, IconData activeIcon, String label) {
    final selected = _currentIndex == index;
    final color = selected ? AppColors.primary : AppColors.textTertiary;
    return GestureDetector(
      onTap: () => _selectTab(index),
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(selected ? activeIcon : icon, size: 24, color: color),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}