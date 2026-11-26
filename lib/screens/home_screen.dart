import 'package:flutter/material.dart';
import 'package:flutter_svg_provider/flutter_svg_provider.dart' as svg_provider;
import 'package:pos_mobile/models/menu_item.dart';
import 'package:pos_mobile/provider/home_provider.dart';
import 'package:pos_mobile/routes/app_route.dart';
import 'package:pos_mobile/screens/account_screen.dart';
import 'package:pos_mobile/screens/cart_screen.dart';
import 'package:pos_mobile/screens/explore_screen.dart';
import 'package:pos_mobile/screens/favorite_screen.dart';
import 'package:pos_mobile/screens/shop_screen.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatefulWidget {
  final int initialIndex;

  const HomeScreen({super.key, this.initialIndex = 0});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<MenuItem> _menus = [
    MenuItem(label: 'Shop', icon: 'assets/svg/shop.svg'),
    MenuItem(label: 'Explore', icon: 'assets/svg/Search.svg'),
    MenuItem(label: 'Cart', icon: 'assets/svg/Cart.svg'),
    MenuItem(label: 'Favourite', icon: 'assets/svg/Favorite.svg'),
    MenuItem(label: 'Account', icon: 'assets/svg/Account.svg'),
  ];

  late final List<Widget> _pages = [
    for (final route in AppRoute.homeTabs) _pageForRoute(route),
  ];

  Widget _pageForRoute(String route) {
    switch (route) {
      case AppRoute.shop:
        return const ShopScreen();
      case AppRoute.explore:
        return const ExploreScreen();
      case AppRoute.cart:
        return const CartScreen();
      case AppRoute.favorite:
        return const FavoriteScreen();
      case AppRoute.account:
        return const AccountScreen();
      default:
        throw ArgumentError('Unsupported home tab route: $route');
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final provider = context.read<HomeProvider>();
      if (provider.currentIndex != widget.initialIndex) {
        provider.onTap(widget.initialIndex);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<HomeProvider>(
        builder: (_, value, _) =>
            IndexedStack(index: value.currentIndex, children: [..._pages]),
      ),
      backgroundColor: Colors.white,
      bottomNavigationBar: Consumer<HomeProvider>(
        builder: (_, provider, _) => Theme(
          data: Theme.of(context).copyWith(
            splashColor: Colors.transparent,
            highlightColor: Colors.transparent,
            hoverColor: Colors.transparent,
          ),
          child: BottomNavigationBar(
            currentIndex: provider.currentIndex,
            onTap: (index) {
              provider.onTap(index);
            },

            backgroundColor: Colors.white,
            type: BottomNavigationBarType.fixed,
            selectedItemColor: Colors.green,
            unselectedItemColor: Colors.black87,
            showSelectedLabels: true,
            showUnselectedLabels: true,
            items: [
              for (int index = 0; index < _menus.length; index++)
                BottomNavigationBarItem(
                  icon: ImageIcon(svg_provider.Svg(_menus[index].icon)),
                  label: _menus[index].label,
                ),
            ],
          ),
        ),
      ),
    );
  }

  // Widget _buildIcon(int index, int currentIndex) {
  //   final bool isSelected = index == currentIndex;
  //   return Container(
  //     padding: const EdgeInsets.all(6),
  //     decoration: isSelected
  //         ? BoxDecoration(
  //             color: Colors.green.withOpacity(0.15),
  //             shape: BoxShape.circle,
  //           )
  //         : null,
  //     child: SizedBox(
  //       width: 22,
  //       height: 22,
  //       child: SvgPicture.asset(
  //         _menus[index].icon,
  //         colorFilter: ColorFilter.mode(
  //           isSelected ? Colors.green : Colors.black87,
  //           BlendMode.srcIn,
  //         ),
  //         fit: BoxFit.contain,
  //       ),
  //     ),
  //   );
  // }
}
