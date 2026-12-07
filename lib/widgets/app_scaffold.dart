import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/theme/app_colors.dart';
import '../services/auth_service.dart';
import '../services/notification_service.dart';
import 'logo_widget.dart';

class _NavItem {
  final String label;
  final String route;
  final IconData icon;

  const _NavItem(this.label, this.route, this.icon);
}

class _BottomNavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String route;
  final String currentLocation;

  const _BottomNavItem({
    required this.icon,
    required this.label,
    required this.route,
    required this.currentLocation,
  });

  @override
  Widget build(BuildContext context) {
    final selected =
        currentLocation == route ||
        (route == '/dashboard' && currentLocation == '/');
    return InkWell(
      onTap: () => context.go(route),
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: selected ? AppColors.primary : AppColors.greyText,
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: selected ? AppColors.primary : AppColors.greyText,
                fontSize: 12,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AppScaffold extends ConsumerWidget {
  final String bannerText;
  final Widget body;
  final Widget? headerAction;
  final bool showHeader;
  final bool showNavigation;
  final double maxContentWidth;
  final Widget? floatingActionButton;

  const AppScaffold({
    super.key,
    this.bannerText = 'DNM Care • On-Demand Senior Companionship in Mumbai',
    required this.body,
    this.headerAction,
    this.showHeader = true,
    this.showNavigation = true,
    this.maxContentWidth = 1040,
    this.floatingActionButton,
  });

  List<_NavItem> _navItemsForRole(String role) {
    if (role == 'companion') {
      return const [
        _NavItem('Dashboard', '/companion/dashboard', Icons.dashboard_outlined),
        _NavItem('Onboarding', '/companion', Icons.verified_user_outlined),
        _NavItem(
          'Availability',
          '/companion/availability',
          Icons.calendar_month_outlined,
        ),
        _NavItem('Profile', '/profile', Icons.person_outline),
        _NavItem('Settings', '/settings', Icons.settings_outlined),
      ];
    }
    if (role == 'admin') {
      return const [
        _NavItem(
          'Admin Console',
          '/admin/dashboard',
          Icons.admin_panel_settings_outlined,
        ),
        _NavItem('Notifications', '/notifications', Icons.notifications_none),
        _NavItem('Support', '/support', Icons.help_outline),
        _NavItem('Settings', '/settings', Icons.settings_outlined),
      ];
    }
    return const [
      _NavItem('Dashboard', '/dashboard', Icons.home_outlined),
      _NavItem('Services', '/services', Icons.volunteer_activism_outlined),
      _NavItem('Companions', '/companions', Icons.people_outline),
      _NavItem('Bookings', '/bookings', Icons.event_note_outlined),
      _NavItem('Support', '/support', Icons.help_outline),
    ];
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final isLoggedIn = user != null;
    final role = ref.watch(userRoleProvider).asData?.value ?? 'family';
    final unreadCount = isLoggedIn
        ? ref.watch(unreadNotificationsCountProvider)
        : 0;
    String currentLocation = '';
    try {
      currentLocation = GoRouterState.of(context).matchedLocation;
    } catch (_) {
      currentLocation = '';
    }
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth >= 900;
    final navItems = isLoggedIn && showNavigation
        ? _navItemsForRole(role)
        : const <_NavItem>[];

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: isLoggedIn && showNavigation && !isDesktop
          ? Container(
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 12,
                    offset: const Offset(0, -4),
                  ),
                ],
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
              ),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _BottomNavItem(
                        icon: Icons.home_rounded,
                        label: 'Home',
                        route: role == 'admin'
                            ? '/admin/dashboard'
                            : (role == 'companion'
                                ? '/companion/dashboard'
                                : '/dashboard'),
                        currentLocation: currentLocation,
                      ),
                      _BottomNavItem(
                        icon: Icons.calendar_month_rounded,
                        label: 'Bookings',
                        route: '/bookings',
                        currentLocation: currentLocation,
                      ),
                      _BottomNavItem(
                        icon: Icons.people_rounded,
                        label: 'Companions',
                        route: '/companions',
                        currentLocation: currentLocation,
                      ),
                      _BottomNavItem(
                        icon: Icons.person_rounded,
                        label: 'Profile',
                        route: '/profile',
                        currentLocation: currentLocation,
                      ),
                    ],
                  ),
                ),
              ),
            )
          : null,
      endDrawer: isLoggedIn && showNavigation && !isDesktop
          ? Drawer(
              backgroundColor: AppColors.white,
              child: SafeArea(
                child: Column(
                  children: [
                    Container(
                      width: double.infinity,
                      color: AppColors.cream,
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const LogoWidget(iconSize: 28, fontSize: 20),
                          const SizedBox(height: 8),
                          Text(
                            user.email ?? '',
                            style: const TextStyle(
                              color: AppColors.greyText,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        children: [
                          ...navItems.map((item) {
                            final selected =
                                currentLocation == item.route ||
                                (item.route == '/dashboard' &&
                                    currentLocation == '/');
                            return ListTile(
                              leading: Icon(
                                item.icon,
                                color: selected
                                    ? AppColors.primary
                                    : AppColors.darkText,
                              ),
                              title: Text(
                                item.label,
                                style: TextStyle(
                                  color: selected
                                      ? AppColors.primary
                                      : AppColors.darkText,
                                  fontWeight: selected
                                      ? FontWeight.w800
                                      : FontWeight.w600,
                                ),
                              ),
                              selected: selected,
                              onTap: () {
                                Navigator.pop(context);
                                context.go(item.route);
                              },
                            );
                          }),
                          const Divider(),
                          ListTile(
                            leading: const Icon(
                              Icons.notifications_none,
                              color: AppColors.primary,
                            ),
                            title: Text(
                              unreadCount > 0
                                  ? 'Notifications ($unreadCount)'
                                  : 'Notifications',
                              style: const TextStyle(
                                color: AppColors.darkText,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            onTap: () {
                              Navigator.pop(context);
                              context.go('/notifications');
                            },
                          ),
                          ListTile(
                            leading: const Icon(
                              Icons.person_outline,
                              color: AppColors.primary,
                            ),
                            title: const Text(
                              'Profile',
                              style: TextStyle(
                                color: AppColors.darkText,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            onTap: () {
                              Navigator.pop(context);
                              context.go('/profile');
                            },
                          ),
                          ListTile(
                            leading: const Icon(
                              Icons.settings_outlined,
                              color: AppColors.primary,
                            ),
                            title: const Text(
                              'Settings',
                              style: TextStyle(
                                color: AppColors.darkText,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            onTap: () {
                              Navigator.pop(context);
                              context.go('/settings');
                            },
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            Navigator.pop(context);
                            await ref.read(authServiceProvider).signOut();
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.error,
                            side: const BorderSide(color: AppColors.error),
                          ),
                          icon: const Icon(Icons.logout, size: 18),
                          label: const Text('Sign Out'),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : null,
      body: SafeArea(
        child: Column(
          children: [
            if (bannerText.isNotEmpty)
              Container(
                width: double.infinity,
                color: AppColors.primary,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.campaign_outlined,
                      color: AppColors.secondary,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        bannerText,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            if (showHeader)
              Container(
                width: double.infinity,
                color: AppColors.cream,
                padding: EdgeInsets.symmetric(
                  horizontal: isDesktop ? 32 : 16,
                  vertical: 14,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: maxContentWidth),
                    child: Row(
                      children: [
                        InkWell(
                          onTap: isLoggedIn
                              ? () {
                                  if (role == 'admin') {
                                    context.go('/admin/dashboard');
                                  } else if (role == 'companion') {
                                    context.go('/companion/dashboard');
                                  } else {
                                    context.go('/dashboard');
                                  }
                                }
                              : () => context.go('/welcome'),
                          child: const LogoWidget(iconSize: 32, fontSize: 22),
                        ),
                        if (isDesktop && navItems.isNotEmpty) ...[
                          const SizedBox(width: 24),
                          Expanded(
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: navItems.map((item) {
                                  final selected =
                                      currentLocation == item.route ||
                                      (item.route == '/dashboard' &&
                                          currentLocation == '/');
                                  return Padding(
                                    padding: const EdgeInsets.only(right: 6),
                                    child: TextButton.icon(
                                      onPressed: () => context.go(item.route),
                                      style: TextButton.styleFrom(
                                        backgroundColor: selected
                                            ? AppColors.primary
                                            : Colors.transparent,
                                        foregroundColor: selected
                                            ? Colors.white
                                            : AppColors.darkText,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 14,
                                          vertical: 10,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                        ),
                                      ),
                                      icon: Icon(item.icon, size: 18),
                                      label: Text(
                                        item.label,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                          ),
                        ] else
                          const Spacer(),
                        if (isLoggedIn && showNavigation) ...[
                          Stack(
                            children: [
                              IconButton(
                                tooltip: 'Notifications',
                                icon: const Icon(
                                  Icons.notifications_none,
                                  color: AppColors.darkText,
                                ),
                                onPressed: () => context.go('/notifications'),
                              ),
                              if (unreadCount > 0)
                                Positioned(
                                  right: 6,
                                  top: 6,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 5,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.error,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      unreadCount > 9 ? '9+' : '$unreadCount',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          if (isDesktop) ...[
                            IconButton(
                              tooltip: 'Profile',
                              icon: const Icon(
                                Icons.person_outline,
                                color: AppColors.darkText,
                              ),
                              onPressed: () => context.go('/profile'),
                            ),
                            IconButton(
                              tooltip: 'Settings',
                              icon: const Icon(
                                Icons.settings_outlined,
                                color: AppColors.darkText,
                              ),
                              onPressed: () => context.go('/settings'),
                            ),
                          ] else
                            Builder(
                              builder: (drawerCtx) => IconButton(
                                tooltip: 'Menu',
                                icon: const Icon(
                                  Icons.menu,
                                  color: AppColors.darkText,
                                ),
                                onPressed: () =>
                                    Scaffold.of(drawerCtx).openEndDrawer(),
                              ),
                            ),
                        ],
                        ?headerAction,
                      ],
                    ),
                  ),
                ),
              ),
            Expanded(
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxContentWidth),
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(
                      horizontal: isDesktop ? 32 : 16,
                      vertical: 24,
                    ),
                    child: body,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
