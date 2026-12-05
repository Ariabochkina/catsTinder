import 'package:flutter/material.dart';

import '../data/cat_api.dart';
import '../state/breed_catalog.dart';
import '../state/cat_session.dart';
import '../theme.dart';
import 'breeds/breeds_tab.dart';
import 'deck/deck_tab.dart';
import 'deck/like_counter.dart';
import 'likes_tab.dart';
import 'widgets/semantics_ids.dart';

/// Владелец состояния приложения: живёт всё время работы, поэтому смена
/// вкладки и переход в детали не сбрасывают кота, счётчик и породы.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  static const _cats = 0;
  static const _likes = 1;
  static const _breeds = 2;
  final _api = CatApi();
  late final _session = CatSession(_api);
  late final _catalog = BreedCatalog(_api);
  int _tab = _cats;

  @override
  void initState() {
    super.initState();
    _session.start();
  }

  @override
  void dispose() {
    _session.dispose();
    _catalog.dispose();
    _api.dispose();
    super.dispose();
  }

  void _selectTab(int index) {
    setState(() => _tab = index);
    if (index == _breeds) _catalog.ensureLoaded();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: _Brand(
          title: switch (_tab) {
            _cats => 'Kototinder',
            _likes => 'Likes',
            _ => 'Breeds',
          },
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: ListenableBuilder(
                listenable: _session,
                builder: (context, _) => LikeCounter(
                  likes: _session.likes,
                  onPressed: () => _selectTab(_likes),
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: IndexedStack(
          index: _tab,
          children: [
            DeckTab(session: _session),
            LikesTab(session: _session, onBrowse: () => _selectTab(_cats)),
            BreedsTab(catalog: _catalog),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: _selectTab,
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.style_outlined),
            selectedIcon: Icon(Icons.style_rounded),
            label: 'Cats',
          ),
          NavigationDestination(
            key: const Key(SemanticsIds.likesTab),
            icon: _TabIcon(
              identifier: SemanticsIds.likesTab,
              icon: Icons.favorite_border_rounded,
              onTap: () => _selectTab(_likes),
            ),
            selectedIcon: _TabIcon(
              identifier: SemanticsIds.likesTab,
              icon: Icons.favorite_rounded,
              onTap: () => _selectTab(_likes),
            ),
            label: 'Likes',
          ),
          NavigationDestination(
            key: const Key(SemanticsIds.breedsTab),
            icon: _TabIcon(
              identifier: SemanticsIds.breedsTab,
              icon: Icons.menu_book_outlined,
              onTap: () => _selectTab(_breeds),
            ),
            selectedIcon: _TabIcon(
              identifier: SemanticsIds.breedsTab,
              icon: Icons.menu_book_rounded,
              onTap: () => _selectTab(_breeds),
            ),
            label: 'Breeds',
          ),
        ],
      ),
    );
  }
}

/// Метка с действием для автопроверки без привязки к координатам.
class _TabIcon extends StatelessWidget {
  const _TabIcon({
    required this.identifier,
    required this.icon,
    required this.onTap,
  });

  final String identifier;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      identifier: identifier,
      button: true,
      onTap: onTap,
      excludeSemantics: true,
      child: Icon(icon),
    );
  }
}

class _Brand extends StatelessWidget {
  const _Brand({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(
          width: 32,
          height: 34,
          child: CustomPaint(
            painter: _CatMark(),
            child: Align(
              alignment: Alignment(0, 0.3),
              child: Icon(Icons.pets_rounded, color: Colors.white, size: 17),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Flexible(
          child: Text(
            title,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: AppFonts.display,
              fontSize: 26,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.5,
              height: 1.05,
              color: AppColors.ink,
            ),
          ),
        ),
      ],
    );
  }
}

class _CatMark extends CustomPainter {
  const _CatMark();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = AppColors.likeDeep;
    final ears = Path()
      ..moveTo(3, 15)
      ..lineTo(3, 5)
      ..quadraticBezierTo(3, 1, 7, 4)
      ..lineTo(16, 10)
      ..lineTo(25, 4)
      ..quadraticBezierTo(29, 1, 29, 5)
      ..lineTo(29, 15)
      ..close();
    canvas.drawPath(ears, paint);
    canvas.drawOval(const Rect.fromLTWH(1, 7, 30, 26), paint);
  }

  @override
  bool shouldRepaint(_CatMark oldDelegate) => false;
}
