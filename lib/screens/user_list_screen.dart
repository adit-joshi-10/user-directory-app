import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/user.dart';
import '../providers/user_provider.dart';
import '../theme/app_theme.dart';
import '../utils/page_transitions.dart';
import '../utils/user_sort_filter.dart';
import '../utils/view_state.dart';
import '../widgets/ambient_catalog_backdrop.dart';
import '../widgets/catalog_hero_banner.dart';
import '../widgets/search_bar_widget.dart';
import '../widgets/staggered_entrance.dart';
import '../widgets/state_placeholder.dart';
import '../widgets/user_card.dart';
import 'user_detail_screen.dart';

/// The two ways the directory can be browsed.
enum _BrowseMode { alphabetical, catalog }

class UserListScreen extends StatefulWidget {
  const UserListScreen({super.key});

  @override
  State<UserListScreen> createState() => _UserListScreenState();
}

class _UserListScreenState extends State<UserListScreen> {
  _BrowseMode _mode = _BrowseMode.alphabetical;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<UserProvider>().loadUsers();
    });
  }

  List<Object> _buildAlphabeticalItems(List<User> users) {
    final sorted = [...users]..sort(
        (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
      );

    final items = <Object>[];
    String? currentLetter;
    for (final user in sorted) {
      final letter = user.name.isNotEmpty ? user.name[0].toUpperCase() : '#';
      if (letter != currentLetter) {
        currentLetter = letter;
        items.add(letter);
      }
      items.add(user);
    }
    return items;
  }

  List<Object> _buildCatalogItems(List<User> users) {
    final processed = sortAndFilterUsers(users);
    if (processed.isEmpty) return [];
    return ['CATALOG · SORTED BY COMPANY · WEBSITE ON FILE', ...processed];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('The Directory'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppColors.divider),
        ),
      ),
      body: Column(
        children: [
          Consumer<UserProvider>(
            builder: (context, provider, _) {
              final tagline = provider.state == ViewState.success
                  ? '${provider.users.length} names on file · indexed and ready'
                  : 'a record for every name';
              return CatalogHeroBanner(tagline: tagline);
            },
          ),
          Expanded(
            child: Stack(
              children: [
                const Positioned.fill(child: AmbientCatalogBackdrop()),
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 640),
                    child: Column(
                      children: [
                        SearchBarWidget(
                          onChanged: (query) => context.read<UserProvider>().search(query),
                        ),
                        _ModeSwitcher(
                          mode: _mode,
                          onChanged: (mode) => setState(() => _mode = mode),
                        ),
                        const SizedBox(height: 4),
                        Expanded(
                          child: Consumer<UserProvider>(
                            builder: (context, provider, _) {
                              switch (provider.state) {
                                case ViewState.loading:
                                  return const Center(
                                    child: CircularProgressIndicator(color: AppColors.brass),
                                  );

                                case ViewState.error:
                                  return StatePlaceholder(
                                    icon: Icons.inventory_2_outlined,
                                    title: 'The catalog didn\'t open',
                                    subtitle: provider.errorMessage,
                                    onRetry: () => provider.loadUsers(),
                                  );

                                case ViewState.empty:
                                  final isSearching =
                                      provider.searchQuery.trim().isNotEmpty;
                                  return RefreshIndicator(
                                    color: AppColors.brass,
                                    onRefresh: provider.refreshUsers,
                                    child: ListView(
                                      physics: const BouncingScrollPhysics(
                                        parent: AlwaysScrollableScrollPhysics(),
                                      ),
                                      children: [
                                        SizedBox(
                                          height: MediaQuery.of(context).size.height * 0.6,
                                          child: StatePlaceholder(
                                            icon: isSearching
                                                ? Icons.search_off
                                                : Icons.inventory_2_outlined,
                                            title: isSearching
                                                ? 'No card matches "${provider.searchQuery}"'
                                                : 'The drawer is empty',
                                          ),
                                        ),
                                      ],
                                    ),
                                  );

                                case ViewState.success:
                                  final items = _mode == _BrowseMode.alphabetical
                                      ? _buildAlphabeticalItems(provider.users)
                                      : _buildCatalogItems(provider.users);

                                  if (items.isEmpty) {
                                    return RefreshIndicator(
                                      color: AppColors.brass,
                                      onRefresh: provider.refreshUsers,
                                      child: ListView(
                                        physics: const BouncingScrollPhysics(
                                          parent: AlwaysScrollableScrollPhysics(),
                                        ),
                                        children: [
                                          SizedBox(
                                            height: MediaQuery.of(context).size.height * 0.6,
                                            child: const StatePlaceholder(
                                              icon: Icons.link_off,
                                              title: 'No records with a website on file',
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  }

                                  return AnimatedSwitcher(
                                    duration: const Duration(milliseconds: 300),
                                    switchInCurve: Curves.easeOutCubic,
                                    switchOutCurve: Curves.easeIn,
                                    transitionBuilder: (child, animation) => FadeTransition(
                                      opacity: animation,
                                      child: ScaleTransition(
                                        scale: Tween<double>(begin: 0.97, end: 1.0)
                                            .animate(animation),
                                        child: child,
                                      ),
                                    ),
                                    child: RefreshIndicator(
                                      key: ValueKey(_mode),
                                      color: AppColors.brass,
                                      onRefresh: provider.refreshUsers,
                                      child: ListView.builder(
                                        physics: const BouncingScrollPhysics(
                                          parent: AlwaysScrollableScrollPhysics(),
                                        ),
                                        padding: const EdgeInsets.only(top: 4, bottom: 16),
                                        itemCount: items.length,
                                        itemBuilder: (context, index) {
                                          final item = items[index];
                                          if (item is String) {
                                            return _CatalogSectionHeader(letter: item);
                                          }
                                          final user = item as User;
                                          return StaggeredEntrance(
                                            index: index,
                                            child: UserCard(
                                              user: user,
                                              onTap: () {
                                                Navigator.push(
                                                  context,
                                                  catalogCardRoute(
                                                      UserDetailScreen(user: user)),
                                                );
                                              },
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  );
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeSwitcher extends StatelessWidget {
  final _BrowseMode mode;
  final ValueChanged<_BrowseMode> onChanged;

  const _ModeSwitcher({required this.mode, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: _ModeChip(
              label: 'A–Z BY NAME',
              selected: mode == _BrowseMode.alphabetical,
              onTap: () => onChanged(_BrowseMode.alphabetical),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _ModeChip(
              label: 'CATALOG (BY COMPANY)',
              selected: mode == _BrowseMode.catalog,
              onTap: () => onChanged(_BrowseMode.catalog),
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ModeChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(2),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(
          color: selected ? AppColors.ink : AppColors.card,
          border: Border.all(color: selected ? AppColors.ink : AppColors.divider),
          borderRadius: BorderRadius.circular(2),
        ),
        alignment: Alignment.center,
        child: AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 200),
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.6,
            color: selected ? AppColors.paper : AppColors.inkMuted,
          ),
          child: Text(label, textAlign: TextAlign.center),
        ),
      ),
    );
  }
}

class _CatalogSectionHeader extends StatelessWidget {
  final String letter;

  const _CatalogSectionHeader({required this.letter});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              letter,
              style: Theme.of(context).textTheme.labelLarge,
            ),
          ),
        ],
      ),
    );
  }
}