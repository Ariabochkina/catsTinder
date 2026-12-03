import 'package:flutter/material.dart';

import '../data/cat_api.dart';
import '../state/breed_catalog.dart';
import '../state/cat_session.dart';
import '../theme.dart';
import 'breeds/breeds_tab.dart';
import 'deck/deck_tab.dart';
import 'deck/like_counter.dart';
import 'widgets/semantics_ids.dart';

/// Владелец состояния приложения: живёт всё время работы, поэтому смена
/// вкладки и переход в детали не сбрасывают кота, счётчик и породы.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  final _api = CatApi();
  late final _session = CatSession(_api);
  late final _catalog = BreedCatalog(_api);
  int _tab = 0;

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
    if (index == 1) _catalog.ensureLoaded();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: _tab == 0 ? const _Brand() : const Text('Breeds'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: ListenableBuilder(
                listenable: _session,
                builder: (context, _) => LikeCounter(likes: _session.likes),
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
            key: const Key(SemanticsIds.breedsTab),
            icon: _BreedsTabIcon(
              icon: Icons.menu_book_outlined,
              onTap: () => _selectTab(1),
            ),
            selectedIcon: _BreedsTabIcon(
              icon: Icons.menu_book_rounded,
              onTap: () => _selectTab(1),
            ),
            label: 'Breeds',
          ),
        ],
      ),
    );
  }
}

/// Метка `breeds_tab` вместе с действием, чтобы автопроверка могла нажать её
/// по identifier, а не только по координатам.
class _BreedsTabIcon extends StatelessWidget {
  const _BreedsTabIcon({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      identifier: SemanticsIds.breedsTab,
      button: true,
      onTap: onTap,
      excludeSemantics: true,
      child: Icon(icon),
    );
  }
}

class _Brand extends StatelessWidget {
  const _Brand();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: const BoxDecoration(
            color: AppColors.like,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.pets_rounded, color: Colors.white, size: 18),
        ),
        const SizedBox(width: 10),
        const Flexible(
          child: Text(
            'Kototinder',
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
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
