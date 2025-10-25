import 'package:flutter/cupertino.dart'; // <-- ADDED IMPORT
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/routes/route_names.dart'; // <-- ADDED IMPORT

// --- ADDED IMPORT ---
import '../../../../core/utils/logger/app_logger.dart';
// --------------------

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    // -------------------------------------------------
    // THE FIX: Wrap the Scaffold in its own PopScope
    // -------------------------------------------------
    return PopScope(
      canPop: false, // We will handle the pop manually
      onPopInvoked: (didPop) async {
        if (didPop) {
          return; // Avoid loop if pop already happened
        }
        AppLogger.debug('📱 ProfilePage: Phone back button pressed.');
        // Manually navigate to home
        context.go(RouteNames.home);
      },
      child: Scaffold(
        body: CustomScrollView(
          slivers: [
            // App Bar
            SliverAppBar(
              expandedHeight: 200,
              pinned: true,
              backgroundColor: AppColors.primary,
              // --- REMOVED BACK BUTTON ---
              automaticallyImplyLeading: false,
              // ---------------------------
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppColors.primary,
                        AppColors.primaryDark,
                      ],
                    ),
                  ),
                  child: SafeArea(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(height: AppSpacing.xl),

                        // Profile Picture
                        Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.white,
                              width: 3,
                            ),
                          ),
                          child: const Center(
                            // --- ICON FIX ---
                            child: Icon(
                              CupertinoIcons.person_fill,
                              size: 50,
                              color: AppColors.primary,
                            ),
                          ),
                        ),

                        SizedBox(height: AppSpacing.md),

                        // User Name
                        Text(
                          'Guest User',
                          style: AppTypography.titleLarge.copyWith(
                            color: AppColors.white, // FIXED: onPrimary is white
                            fontWeight: FontWeight.w700,
                          ),
                        ),

                        SizedBox(height: AppSpacing.xs),

                        // Email
                        Text(
                          'guest@anissaatelier.com',
                          style: AppTypography.bodyMedium.copyWith(
                            // --- OPACITY FIX ---
                            color: AppColors.white.withAlpha((255 * 0.9).round()), // FIXED: onPrimary is white
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                IconButton(
                  // --- ICON FIX ---
                  icon: const Icon(CupertinoIcons.pencil, color: AppColors.white), // FIXED: onPrimary is white
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Edit profile coming soon!')),
                    );
                  },
                ),
              ],
            ),

            // Content
            SliverToBoxAdapter(
              child: Column(
                children: [
                  SizedBox(height: AppSpacing.lg),

                  // Quick Stats
                  const _QuickStats(),

                  SizedBox(height: AppSpacing.lg),

                  // Account Section
                  _Section(
                    title: 'ACCOUNT',
                    items: [
                      _MenuItem(
                        // --- ICON FIX ---
                        icon: CupertinoIcons.person,
                        title: 'Personal Information',
                        subtitle: 'Update your details',
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Personal info coming soon!')),
                          );
                        },
                      ),
                      _MenuItem(
                        // --- ICON FIX ---
                        icon: CupertinoIcons.lock,
                        title: 'Change Password',
                        subtitle: 'Update your password',
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Change password coming soon!')),
                          );
                        },
                      ),
                      _MenuItem(
                        // --- ICON FIX ---
                        icon: CupertinoIcons.location,
                        title: 'Addresses',
                        subtitle: 'Manage delivery addresses',
                        badge: '2',
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Addresses coming soon!')),
                          );
                        },
                      ),
                      _MenuItem(
                        // --- ICON FIX ---
                        icon: CupertinoIcons.creditcard,
                        title: 'Payment Methods',
                        subtitle: 'Manage your cards',
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Payment methods coming soon!')),
                          );
                        },
                      ),
                    ],
                  ),

                  SizedBox(height: AppSpacing.lg),

                  // Orders Section
                  _Section(
                    title: 'ORDERS',
                    items: [
                      _MenuItem(
                        // --- ICON FIX ---
                        icon: CupertinoIcons.bag,
                        title: 'My Orders',
                        subtitle: 'View order history',
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Orders coming soon!')),
                          );
                        },
                      ),
                      _MenuItem(
                        // --- ICON FIX ---
                        icon: CupertinoIcons.heart,
                        title: 'Wishlist',
                        subtitle: 'Your saved items',
                        badge: '5',
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Wishlist coming soon!')),
                          );
                        },
                      ),
                      _MenuItem(
                        // --- ICON FIX ---
                        icon: CupertinoIcons.tag,
                        title: 'Vouchers',
                        subtitle: 'Available discounts',
                        badge: 'NEW',
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Vouchers coming soon!')),
                          );
                        },
                      ),
                    ],
                  ),

                  SizedBox(height: AppSpacing.lg),

                  // Preferences Section
                  _Section(
                    title: 'PREFERENCES',
                    items: [
                      _MenuItem(
                        // --- ICON FIX ---
                        icon: CupertinoIcons.bell,
                        title: 'Notifications',
                        subtitle: 'Manage notifications',
                        trailing: Switch(
                          value: true,
                          onChanged: (value) {},
                          activeThumbColor: AppColors.primary, // FIXED: Use activeColor
                        ),
                        onTap: null,
                      ),
                      _MenuItem(
                        // --- ICON FIX ---
                        icon: CupertinoIcons.moon,
                        title: 'Dark Mode',
                        subtitle: 'Toggle dark theme',
                        trailing: Switch(
                          value: Theme.of(context).brightness == Brightness.dark, // FIXED: Reflect theme
                          onChanged: (value) {
                            // TODO: Add theme switching logic here (e.g., via a ThemeProvider)
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Theme switching coming soon!')),
                            );
                          },
                          activeThumbColor: AppColors.primary, // FIXED: Use activeColor
                        ),
                        onTap: null,
                      ),
                      _MenuItem(
                        // --- ICON FIX ---
                        icon: CupertinoIcons.globe,
                        title: 'Language',
                        subtitle: 'English',
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Language selection coming soon!')),
                          );
                        },
                      ),
                      _MenuItem(
                        // --- ICON FIX ---
                        icon: CupertinoIcons.building_2_fill,
                        title: 'Country',
                        subtitle: 'South Africa (ZAR)',
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Country selection coming soon!')),
                          );
                        },
                      ),
                    ],
                  ),

                  SizedBox(height: AppSpacing.lg),

                  // Support Section
                  _Section(
                    title: 'SUPPORT',
                    items: [
                      _MenuItem(
                        // --- ICON FIX ---
                        icon: CupertinoIcons.question_circle,
                        title: 'Help Center',
                        subtitle: 'FAQs and support',
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Help center coming soon!')),
                          );
                        },
                      ),
                      _MenuItem(
                        // --- ICON FIX ---
                        icon: CupertinoIcons.mail,
                        title: 'Contact Us',
                        subtitle: 'Get in touch',
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Contact us coming soon!')),
                          );
                        },
                      ),
                      _MenuItem(
                        // --- ICON FIX ---
                        icon: CupertinoIcons.info,
                        title: 'About',
                        subtitle: 'About Anissa Atelier',
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('About page coming soon!')),
                          );
                        },
                      ),
                      _MenuItem(
                        // --- ICON FIX ---
                        icon: CupertinoIcons.doc_text,
                        title: 'Terms & Privacy',
                        subtitle: 'Legal information',
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Terms & Privacy coming soon!')),
                          );
                        },
                      ),
                    ],
                  ),

                  SizedBox(height: AppSpacing.xl),

                  // Logout Button
                  Padding(
                    padding: AppSpacing.paddingH_MD,
                    child: OutlinedButton(
                      onPressed: () {
                        _showLogoutDialog(context);
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.error,
                        side: const BorderSide(color: AppColors.error),
                      ),
                      child: const Text('LOG OUT'),
                    ),
                  ),

                  SizedBox(height: AppSpacing.md),

                  // Version
                  Text(
                    'Version 1.0.0',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textTertiary(context), // FIXED: Theme-aware
                    ),
                  ),

                  SizedBox(height: AppSpacing.xxl),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Log Out'),
        content: const Text('Are you sure you want to log out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('CANCEL'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              // --- NAVIGATION FIX ---
              context.go(RouteNames.login);
            },
            child: const Text('LOG OUT', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }
}

// Quick Stats
class _QuickStats extends StatelessWidget {
  const _QuickStats();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpacing.paddingH_MD,
      child: Row(
        children: [
          Expanded(
            child: _StatCard(
              // --- ICON FIX ---
              icon: CupertinoIcons.bag,
              value: '12',
              label: 'Orders',
            ),
          ),
          SizedBox(width: AppSpacing.md),
          Expanded(
            child: _StatCard(
              // --- ICON FIX ---
              icon: CupertinoIcons.heart,
              value: '5',
              label: 'Wishlist',
            ),
          ),
          SizedBox(width: AppSpacing.md),
          Expanded(
            child: _StatCard(
              // --- ICON FIX ---
              icon: CupertinoIcons.tag,
              value: '3',
              label: 'Vouchers',
            ),
          ),
        ],
      ),
    );
  }
}

// Stat Card
class _StatCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: AppSpacing.paddingMD,
      decoration: BoxDecoration(
        color: AppColors.surface(context), // FIXED: Theme-aware
        borderRadius: AppSizing.borderRadiusMD,
        border: Border.all(color: AppColors.border(context)), // FIXED: Theme-aware
      ),
      child: Column(
        children: [
          Icon(icon, color: AppColors.primary, size: 28),
          SizedBox(height: AppSpacing.sm),
          Text(
            value,
            style: AppTypography.titleLarge.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary(context), // FIXED: Theme-aware
            ),
          ),
          Text(
            label,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary(context), // FIXED: Theme-aware
            ),
          ),
        ],
      ),
    );
  }
}

// Section
class _Section extends StatelessWidget {
  final String title;
  final List<_MenuItem> items;

  const _Section({
    required this.title,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: AppSpacing.paddingH_MD,
          child: Text(
            title,
            style: AppTypography.labelLarge.copyWith(
              letterSpacing: 1.5,
              color: AppColors.textSecondary(context), // FIXED: Theme-aware
            ),
          ),
        ),
        SizedBox(height: AppSpacing.sm),
        Container(
          margin: AppSpacing.paddingH_MD,
          decoration: BoxDecoration(
            color: AppColors.surface(context), // FIXED: Theme-aware
            borderRadius: AppSizing.borderRadiusMD,
            border: Border.all(color: AppColors.border(context)), // FIXED: Theme-aware
          ),
          child: Column(
            children: [
              for (int i = 0; i < items.length; i++) ...[
                items[i],
                if (i < items.length - 1)
                  Divider(height: 1, indent: 60, color: AppColors.divider(context)), // FIXED: Theme-aware
              ],
            ],
          ),
        ),
      ],
    );
  }
}

// Menu Item
class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String? badge;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _MenuItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.badge,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: AppSpacing.paddingMD,
        child: Row(
          children: [
            // Icon
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                // --- OPACITY FIX ---
                color: AppColors.primary.withAlpha((255 * 0.1).round()),
                borderRadius: AppSizing.borderRadiusSM,
              ),
              child: Icon(
                icon,
                color: AppColors.primary,
                size: 22,
              ),
            ),

            SizedBox(width: AppSpacing.md),

            // Title & Subtitle
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        title,
                        style: AppTypography.bodyMedium.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (badge != null) ...[
                        SizedBox(width: AppSpacing.sm),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: AppSizing.borderRadiusXS,
                          ),
                          child: Text(
                            badge!,
                            style: AppTypography.labelSmall.copyWith(
                              color: AppColors.white, // FIXED: onPrimary is white
                              fontSize: 10,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  SizedBox(height: AppSpacing.xs),
                  Text(
                    subtitle,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textSecondary(context), // FIXED: Theme-aware
                    ),
                  ),
                ],
              ),
            ),

            // Trailing
            trailing ??
                Icon(
                  // --- ICON FIX ---
                  CupertinoIcons.chevron_right,
                  color: AppColors.textTertiary(context), // FIXED: Theme-aware
                ),
          ],
        ),
      ),
    );
  }
}

