import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const MyApp());
}

// ─────────────────────────────────────────────
// THEME & COLORS
// ─────────────────────────────────────────────
class AppColors {
  static const Color bg = Color(0xFF0A0A0F);
  static const Color surface = Color(0xFF12121A);
  static const Color card = Color(0xFF1A1A28);
  static const Color navBg = Color(0xFF0E0E18);

  static const Color primary = Color(0xFF7C5CFC);
  static const Color primaryLight = Color(0xFFAA8FFF);
  static const Color accent = Color(0xFFFC5CF5);
  static const Color cyan = Color(0xFF00E5FF);
  static const Color amber = Color(0xFFFFB347);
  static const Color green = Color(0xFF00FF87);

  static const Color textPrimary = Color(0xFFF0F0FF);
  static const Color textSecondary = Color(0xFF8888AA);
  static const Color border = Color(0xFF252540);
}

// ─────────────────────────────────────────────
// APP ROOT
// ─────────────────────────────────────────────
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Premium NavBar',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.bg,
        fontFamily: 'sans-serif',
        colorScheme: const ColorScheme.dark(
          primary: AppColors.primary,
          secondary: AppColors.accent,
          surface: AppColors.surface,
        ),
      ),
      home: const MainScreen(),
    );
  }
}

// ─────────────────────────────────────────────
// NAV ITEM MODEL
// ─────────────────────────────────────────────
class NavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final Color color;
  final List<Color> gradient;

  const NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.color,
    required this.gradient,
  });
}

final List<NavItem> navItems = [
  NavItem(
    icon: Icons.home_outlined,
    activeIcon: Icons.home_rounded,
    label: 'Home',
    color: AppColors.primary,
    gradient: [AppColors.primary, AppColors.primaryLight],
  ),
  NavItem(
    icon: Icons.explore_outlined,
    activeIcon: Icons.explore_rounded,
    label: 'Explore',
    color: AppColors.cyan,
    gradient: [AppColors.cyan, const Color(0xFF0077FF)],
  ),
  NavItem(
    icon: Icons.add_circle_outline_rounded,
    activeIcon: Icons.add_circle_rounded,
    label: 'Create',
    color: AppColors.accent,
    gradient: [AppColors.accent, AppColors.primary],
  ),
  NavItem(
    icon: Icons.notifications_outlined,
    activeIcon: Icons.notifications_rounded,
    label: 'Alerts',
    color: AppColors.amber,
    gradient: [AppColors.amber, const Color(0xFFFF6B35)],
  ),
  NavItem(
    icon: Icons.person_outline_rounded,
    activeIcon: Icons.person_rounded,
    label: 'Profile',
    color: AppColors.green,
    gradient: [AppColors.green, const Color(0xFF00BFA5)],
  ),
];

// ─────────────────────────────────────────────
// MAIN SCREEN
// ─────────────────────────────────────────────
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen>
    with SingleTickerProviderStateMixin {
  int _selectedIndex = 0;

  final List<Widget> _pages = const [
    HomePage(),
    ExplorePage(),
    CreatePage(),
    AlertsPage(),
    ProfilePage(),
  ];

  void _onTabChanged(int index) {
    if (index == _selectedIndex) return;
    setState(() => _selectedIndex = index);
    HapticFeedback.lightImpact();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      extendBody: true,
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 350),
        transitionBuilder: (child, animation) {
          return FadeTransition(
            opacity: CurvedAnimation(
              parent: animation,
              curve: Curves.easeInOut,
            ),
            child: SlideTransition(
              position:
                  Tween<Offset>(
                    begin: const Offset(0, 0.04),
                    end: Offset.zero,
                  ).animate(
                    CurvedAnimation(
                      parent: animation,
                      curve: Curves.easeOutCubic,
                    ),
                  ),
              child: child,
            ),
          );
        },
        child: KeyedSubtree(
          key: ValueKey(_selectedIndex),
          child: _pages[_selectedIndex],
        ),
      ),
      bottomNavigationBar: PremiumNavBar(
        selectedIndex: _selectedIndex,
        onTabChanged: _onTabChanged,
      ),
    );
  }
}

// ─────────────────────────────────────────────
// PREMIUM NAVBAR
// ─────────────────────────────────────────────
class PremiumNavBar extends StatefulWidget {
  final int selectedIndex;
  final ValueChanged<int> onTabChanged;

  const PremiumNavBar({
    super.key,
    required this.selectedIndex,
    required this.onTabChanged,
  });

  @override
  State<PremiumNavBar> createState() => _PremiumNavBarState();
}

class _PremiumNavBarState extends State<PremiumNavBar>
    with TickerProviderStateMixin {
  late AnimationController _liquidController;
  late AnimationController _particleController;
  late AnimationController _waveController;
  late Animation<double> _liquidAnimation;

  int _prevIndex = 0;

  @override
  void initState() {
    super.initState();

    _liquidController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 550),
    );

    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();

    _liquidAnimation = CurvedAnimation(
      parent: _liquidController,
      curve: Curves.elasticOut,
    );
  }

  @override
  void didUpdateWidget(PremiumNavBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedIndex != widget.selectedIndex) {
      _prevIndex = oldWidget.selectedIndex;
      _liquidController.forward(from: 0);
      _particleController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _liquidController.dispose();
    _particleController.dispose();
    _waveController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    final navHeight = 70.0 + bottomPadding;
    final itemCount = navItems.length;
    final itemWidth = MediaQuery.of(context).size.width / itemCount;

    return Container(
      height: navHeight,
      decoration: BoxDecoration(
        color: AppColors.navBg,
        border: const Border(
          top: BorderSide(color: AppColors.border, width: 0.5),
        ),
        boxShadow: [
          BoxShadow(
            color: navItems[widget.selectedIndex].color.withOpacity(0.15),
            blurRadius: 30,
            spreadRadius: -5,
            offset: const Offset(0, -8),
          ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // ── Animated background blob ──
          AnimatedBuilder(
            animation: _liquidAnimation,
            builder: (context, _) {
              return Positioned(
                bottom: bottomPadding,
                left: widget.selectedIndex * itemWidth,
                child: _NavBlob(
                  width: itemWidth,
                  height: 70,
                  color: navItems[widget.selectedIndex].color,
                  animation: _liquidAnimation,
                ),
              );
            },
          ),

          // ── Ambient wave glow ──
          AnimatedBuilder(
            animation: _waveController,
            builder: (context, _) {
              return Positioned(
                bottom: bottomPadding,
                left: widget.selectedIndex * itemWidth + itemWidth / 2 - 40,
                child: _WaveGlow(
                  color: navItems[widget.selectedIndex].color,
                  animation: _waveController.value,
                ),
              );
            },
          ),

          // ── Burst particles on tab change ──
          AnimatedBuilder(
            animation: _particleController,
            builder: (context, _) {
              if (_particleController.value == 0)
                return const SizedBox.shrink();
              return Positioned(
                bottom: bottomPadding + 35,
                left: widget.selectedIndex * itemWidth + itemWidth / 2,
                child: _BurstParticles(
                  color: navItems[widget.selectedIndex].color,
                  progress: _particleController.value,
                ),
              );
            },
          ),

          // ── Nav items ──
          Padding(
            padding: EdgeInsets.only(bottom: bottomPadding),
            child: Row(
              children: List.generate(itemCount, (index) {
                final isSelected = index == widget.selectedIndex;
                return Expanded(
                  child: _NavItemWidget(
                    item: navItems[index],
                    isSelected: isSelected,
                    index: index,
                    onTap: () => widget.onTabChanged(index),
                    selectedAnimation: isSelected ? _liquidAnimation : null,
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// LIQUID BACKGROUND BLOB
// ─────────────────────────────────────────────
class _NavBlob extends StatelessWidget {
  final double width;
  final double height;
  final Color color;
  final Animation<double> animation;

  const _NavBlob({
    required this.width,
    required this.height,
    required this.color,
    required this.animation,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: SizedBox(
        width: width,
        height: height,
        child: CustomPaint(
          painter: _BlobPainter(color: color, progress: animation.value),
        ),
      ),
    );
  }
}

class _BlobPainter extends CustomPainter {
  final Color color;
  final double progress;

  _BlobPainter({required this.color, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withOpacity(0.12 * progress.clamp(0.0, 1.0))
      ..style = PaintingStyle.fill;

    final centerX = size.width / 2;
    final centerY = size.height / 2;
    final radius = size.width * 0.45 * progress.clamp(0.0, 1.0);

    final path = Path();
    final points = 6;
    for (int i = 0; i < points; i++) {
      final angle = (2 * pi / points) * i - pi / 2;
      final wobble = 1.0 + 0.2 * sin(progress * pi * 2 + i * 1.2);
      final r = radius * wobble;
      final x = centerX + r * cos(angle);
      final y = centerY + r * sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();

    canvas.drawPath(path, paint);

    // Top highlight line
    final linePaint = Paint()
      ..color = color.withOpacity(0.5 * progress.clamp(0.0, 1.0))
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      Offset(centerX - 16, 0),
      Offset(centerX + 16, 0),
      linePaint,
    );
  }

  @override
  bool shouldRepaint(_BlobPainter oldDelegate) => true;
}

// ─────────────────────────────────────────────
// AMBIENT WAVE GLOW
// ─────────────────────────────────────────────
class _WaveGlow extends StatelessWidget {
  final Color color;
  final double animation;

  const _WaveGlow({required this.color, required this.animation});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 80,
      height: 20,
      child: CustomPaint(
        painter: _WavePainter(color: color, progress: animation),
      ),
    );
  }
}

class _WavePainter extends CustomPainter {
  final Color color;
  final double progress;

  _WavePainter({required this.color, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withOpacity(0.15)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final path = Path();
    path.moveTo(0, size.height / 2);
    for (double x = 0; x <= size.width; x++) {
      final y =
          size.height / 2 +
          4 * sin((x / size.width * 2 * pi) + progress * 2 * pi);
      path.lineTo(x, y);
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_WavePainter oldDelegate) => true;
}

// ─────────────────────────────────────────────
// BURST PARTICLES
// ─────────────────────────────────────────────
class _BurstParticles extends StatelessWidget {
  final Color color;
  final double progress;

  const _BurstParticles({required this.color, required this.progress});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 60,
      height: 60,
      child: CustomPaint(
        painter: _ParticlePainter(color: color, progress: progress),
      ),
    );
  }
}

class _ParticlePainter extends CustomPainter {
  final Color color;
  final double progress;

  _ParticlePainter({required this.color, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    if (progress == 0) return;
    final paint = Paint()..color = color.withOpacity((1 - progress) * 0.8);
    final center = Offset(size.width / 2, size.height / 2);
    const count = 8;
    for (int i = 0; i < count; i++) {
      final angle = (2 * pi / count) * i;
      final dist = 28 * progress;
      final pos = Offset(
        center.dx + dist * cos(angle),
        center.dy + dist * sin(angle),
      );
      final radius = 2.5 * (1 - progress);
      canvas.drawCircle(pos, radius.clamp(0.0, 5.0), paint);
    }
  }

  @override
  bool shouldRepaint(_ParticlePainter old) => true;
}

// ─────────────────────────────────────────────
// INDIVIDUAL NAV ITEM WIDGET
// ─────────────────────────────────────────────
class _NavItemWidget extends StatefulWidget {
  final NavItem item;
  final bool isSelected;
  final int index;
  final VoidCallback onTap;
  final Animation<double>? selectedAnimation;

  const _NavItemWidget({
    required this.item,
    required this.isSelected,
    required this.index,
    required this.onTap,
    this.selectedAnimation,
  });

  @override
  State<_NavItemWidget> createState() => _NavItemWidgetState();
}

class _NavItemWidgetState extends State<_NavItemWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _pressController;
  late Animation<double> _scaleAnim;
  late Animation<double> _bounceAnim;

  @override
  void initState() {
    super.initState();
    _pressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 180),
    );
    _scaleAnim = Tween<double>(
      begin: 1.0,
      end: 0.88,
    ).animate(CurvedAnimation(parent: _pressController, curve: Curves.easeOut));
    _bounceAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _pressController, curve: Curves.elasticOut),
    );
  }

  @override
  void dispose() {
    _pressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isCenter = widget.index == 2;

    return GestureDetector(
      onTapDown: (_) => _pressController.forward(),
      onTapUp: (_) {
        _pressController.reverse();
        widget.onTap();
      },
      onTapCancel: () => _pressController.reverse(),
      behavior: HitTestBehavior.opaque,
      child: AnimatedBuilder(
        animation: Listenable.merge([
          _pressController,
          if (widget.selectedAnimation != null) widget.selectedAnimation!,
        ]),
        builder: (context, child) {
          final bounce = widget.isSelected && widget.selectedAnimation != null
              ? -6.0 * sin(widget.selectedAnimation!.value * pi)
              : 0.0;

          return Transform.translate(
            offset: Offset(0, bounce),
            child: Transform.scale(
              scale: _scaleAnim.value,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // ── Icon with ring for center button ──
                  isCenter
                      ? _CenterButton(
                          item: widget.item,
                          isSelected: widget.isSelected,
                          animation: widget.selectedAnimation,
                        )
                      : _IconWithGlow(
                          item: widget.item,
                          isSelected: widget.isSelected,
                          animation: widget.selectedAnimation,
                        ),
                  const SizedBox(height: 4),
                  // ── Label ──
                  AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 250),
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: widget.isSelected
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: widget.isSelected
                          ? widget.item.color
                          : AppColors.textSecondary,
                      letterSpacing: widget.isSelected ? 0.5 : 0,
                    ),
                    child: Text(widget.item.label),
                  ),
                  // ── Active dot ──
                  const SizedBox(height: 4),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOutCubic,
                    width: widget.isSelected ? 18 : 4,
                    height: 2.5,
                    decoration: BoxDecoration(
                      color: widget.isSelected
                          ? widget.item.color
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(2),
                      boxShadow: widget.isSelected
                          ? [
                              BoxShadow(
                                color: widget.item.color.withOpacity(0.7),
                                blurRadius: 6,
                                spreadRadius: 1,
                              ),
                            ]
                          : [],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────
// ICON WITH GLOW EFFECT
// ─────────────────────────────────────────────
class _IconWithGlow extends StatelessWidget {
  final NavItem item;
  final bool isSelected;
  final Animation<double>? animation;

  const _IconWithGlow({
    required this.item,
    required this.isSelected,
    this.animation,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
      width: 42,
      height: 34,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: isSelected ? item.color.withOpacity(0.15) : Colors.transparent,
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (isSelected)
            Container(
              width: 36,
              height: 28,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: item.color.withOpacity(0.35),
                    blurRadius: 14,
                    spreadRadius: 2,
                  ),
                ],
              ),
            ),
          ShaderMask(
            blendMode: BlendMode.srcIn,
            shaderCallback: (bounds) => isSelected
                ? LinearGradient(
                    colors: item.gradient,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ).createShader(bounds)
                : const LinearGradient(
                    colors: [AppColors.textSecondary, AppColors.textSecondary],
                  ).createShader(bounds),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: Icon(
                isSelected ? item.activeIcon : item.icon,
                key: ValueKey(isSelected),
                size: 22,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// CENTER CREATE BUTTON
// ─────────────────────────────────────────────
class _CenterButton extends StatelessWidget {
  final NavItem item;
  final bool isSelected;
  final Animation<double>? animation;

  const _CenterButton({
    required this.item,
    required this.isSelected,
    this.animation,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutBack,
      width: isSelected ? 46 : 42,
      height: isSelected ? 36 : 34,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: item.gradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(isSelected ? 14 : 12),
        boxShadow: isSelected
            ? [
                BoxShadow(
                  color: item.color.withOpacity(0.5),
                  blurRadius: 16,
                  spreadRadius: 2,
                  offset: const Offset(0, 2),
                ),
              ]
            : [],
      ),
      child: Icon(
        isSelected ? item.activeIcon : item.icon,
        color: Colors.white,
        size: isSelected ? 22 : 20,
      ),
    );
  }
}

// ─────────────────────────────────────────────
// PAGE SCREENS
// ─────────────────────────────────────────────
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return _PageShell(
      index: 0,
      title: 'Home',
      subtitle: 'Welcome back 👋',
      accentColor: AppColors.primary,
      child: Column(
        children: [
          _GlassCard(
            color: AppColors.primary,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppColors.primary, AppColors.accent],
                        ),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.flash_on,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Daily Streak',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                        const Text(
                          '14 Days 🔥',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppColors.primary.withOpacity(0.4),
                        ),
                      ),
                      child: Text(
                        'View',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: 0.65,
                    backgroundColor: AppColors.border,
                    valueColor: AlwaysStoppedAnimation(AppColors.primary),
                    minHeight: 5,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '65% to next milestone',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  label: 'Posts',
                  value: '248',
                  icon: Icons.grid_view_rounded,
                  color: AppColors.cyan,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  label: 'Followers',
                  value: '12.4K',
                  icon: Icons.people_rounded,
                  color: AppColors.accent,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class ExplorePage extends StatelessWidget {
  const ExplorePage({super.key});

  @override
  Widget build(BuildContext context) {
    return _PageShell(
      index: 1,
      title: 'Explore',
      subtitle: 'Discover new things',
      accentColor: AppColors.cyan,
      child: Column(
        children: [
          // Search bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Icon(Icons.search, color: AppColors.textSecondary, size: 20),
                const SizedBox(width: 10),
                Text(
                  'Search anything...',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _SectionLabel('Trending'),
          const SizedBox(height: 12),
          ...List.generate(
            3,
            (i) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _TrendingRow(index: i),
            ),
          ),
        ],
      ),
    );
  }
}

class CreatePage extends StatelessWidget {
  const CreatePage({super.key});

  @override
  Widget build(BuildContext context) {
    return _PageShell(
      index: 2,
      title: 'Create',
      subtitle: 'Express yourself',
      accentColor: AppColors.accent,
      child: Column(
        children: [
          _GlassCard(
            color: AppColors.accent,
            child: Column(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.accent, AppColors.primary],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.accent.withOpacity(0.4),
                        blurRadius: 20,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.add_rounded,
                    color: Colors.white,
                    size: 32,
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'New Post',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Share your moment with the world',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _QuickActionChip(label: '📸 Photo', color: AppColors.cyan),
              const SizedBox(width: 10),
              _QuickActionChip(label: '🎥 Video', color: AppColors.accent),
              const SizedBox(width: 10),
              _QuickActionChip(label: '✍️ Story', color: AppColors.amber),
            ],
          ),
        ],
      ),
    );
  }
}

class AlertsPage extends StatelessWidget {
  const AlertsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return _PageShell(
      index: 3,
      title: 'Alerts',
      subtitle: '3 new notifications',
      accentColor: AppColors.amber,
      child: Column(
        children: List.generate(
          4,
          (i) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _NotifCard(index: i),
          ),
        ),
      ),
    );
  }
}

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return _PageShell(
      index: 4,
      title: 'Profile',
      subtitle: '@yourhandle',
      accentColor: AppColors.green,
      child: Column(
        children: [
          _GlassCard(
            color: AppColors.green,
            child: Row(
              children: [
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.green, AppColors.cyan],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Icon(
                    Icons.person_rounded,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
                const SizedBox(width: 14),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Your Name',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '@yourhandle · Premium',
                      style: TextStyle(color: AppColors.green, fontSize: 13),
                    ),
                  ],
                ),
                const Spacer(),
                Icon(Icons.verified_rounded, color: AppColors.cyan, size: 22),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  label: 'Posts',
                  value: '248',
                  icon: Icons.grid_view_rounded,
                  color: AppColors.green,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatCard(
                  label: 'Likes',
                  value: '8.9K',
                  icon: Icons.favorite_rounded,
                  color: AppColors.accent,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatCard(
                  label: 'Saved',
                  value: '132',
                  icon: Icons.bookmark_rounded,
                  color: AppColors.amber,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// SHARED UI COMPONENTS
// ─────────────────────────────────────────────
class _PageShell extends StatelessWidget {
  final int index;
  final String title;
  final String subtitle;
  final Color accentColor;
  final Widget child;

  const _PageShell({
    required this.index,
    required this.title,
    required this.subtitle,
    required this.accentColor,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      title,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: accentColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: accentColor.withOpacity(0.3)),
                  ),
                  child: Icon(
                    navItems[index].activeIcon,
                    color: accentColor,
                    size: 22,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            child,
          ],
        ),
      ),
    );
  }
}

class _GlassCard extends StatelessWidget {
  final Color color;
  final Widget child;

  const _GlassCard({required this.color, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.08),
            blurRadius: 20,
            spreadRadius: 0,
          ),
        ],
      ),
      child: child,
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            label,
            style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: AppColors.textPrimary,
        fontSize: 16,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

class _TrendingRow extends StatelessWidget {
  final int index;
  const _TrendingRow({required this.index});

  static const _items = [
    ('#FlutterDev', '24.5K posts', AppColors.primary),
    ('#UIDesign', '18.2K posts', AppColors.cyan),
    ('#DarkMode', '12.8K posts', AppColors.accent),
  ];

  @override
  Widget build(BuildContext context) {
    final item = _items[index % _items.length];
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: item.$3.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(Icons.trending_up, color: item.$3, size: 18),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.$1,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                item.$2,
                style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
              ),
            ],
          ),
          const Spacer(),
          Icon(Icons.chevron_right, color: AppColors.textSecondary, size: 18),
        ],
      ),
    );
  }
}

class _NotifCard extends StatelessWidget {
  final int index;
  const _NotifCard({required this.index});

  static const _items = [
    (
      Icons.favorite_rounded,
      'Ayesha liked your post',
      '2m ago',
      AppColors.accent,
    ),
    (
      Icons.person_add_rounded,
      'Raza started following you',
      '15m ago',
      AppColors.cyan,
    ),
    (
      Icons.chat_bubble_rounded,
      'New comment on your reel',
      '1h ago',
      AppColors.primary,
    ),
    (Icons.star_rounded, 'Your post is trending!', '3h ago', AppColors.amber),
  ];

  @override
  Widget build(BuildContext context) {
    final item = _items[index % _items.length];
    final isNew = index < 3;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isNew ? item.$4.withOpacity(0.3) : AppColors.border,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: item.$4.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(item.$1, color: item.$4, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.$2,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  item.$3,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          if (isNew)
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: item.$4,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(color: item.$4.withOpacity(0.5), blurRadius: 4),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _QuickActionChip extends StatelessWidget {
  final String label;
  final Color color;

  const _QuickActionChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
