import 'package:flutter/material.dart';

import '../state/breed_catalog.dart';
import '../state/cat_session.dart';
import '../theme.dart';
import 'breeds/breeds_tab.dart';
import 'deck/deck_tab.dart';
import 'widgets/semantics_ids.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  late final CatSession _session;
  late final BreedCatalog _catalog;
  int _tabIndex = 0;

  @override
  void initState() {
    super.initState();
    _session = CatSession();
    _catalog = BreedCatalog();
    _session.start();
  }

  @override
  void dispose() {
    _session.dispose();
    _catalog.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.mist,
      appBar: AppBar(
        title: const Text('Кототиндер'),
        actions: [
          ListenableBuilder(
            listenable: _session,
            builder: (context, _) {
              return Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Semantics(
                  identifier: SemanticsIds.likeCounter,
                  liveRegion: true,
                  child: Center(
                    child: Text(
                      '♥ ${_session.likeCount}',
                      key: const Key(SemanticsIds.likeCounter),
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                        color: AppColors.like,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: IndexedStack(
        index: _tabIndex,
        children: [
          DeckTab(session: _session),
          BreedsTab(catalog: _catalog),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (index) {
          setState(() => _tabIndex = index);
          if (index == 1) {
            _catalog.ensureLoaded();
          }
        },
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.pets_outlined),
            selectedIcon: Icon(Icons.pets),
            label: 'Коты',
          ),
          NavigationDestination(
            key: const Key(SemanticsIds.breedsTab),
            icon: Semantics(
              identifier: SemanticsIds.breedsTab,
              button: true,
              label: 'Породы',
              child: const Icon(Icons.menu_book_outlined),
            ),
            selectedIcon: const Icon(Icons.menu_book),
            label: 'Породы',
          ),
        ],
      ),
    );
  }
}
