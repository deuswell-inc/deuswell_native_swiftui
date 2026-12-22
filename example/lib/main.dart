import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:deuswell_native_swiftui/deuswell_native_swiftui.dart';
import 'package:deuswell_native_swiftui_example/component_catalog.dart';
import 'package:deuswell_native_swiftui_example/component_detail_page.dart';

void main() {
  runApp(const NativeShowcaseApp());
}

class NativeShowcaseApp extends StatefulWidget {
  const NativeShowcaseApp({super.key});

  @override
  State<NativeShowcaseApp> createState() => _NativeShowcaseAppState();
}

class _NativeShowcaseAppState extends State<NativeShowcaseApp> {
  Brightness _brightness = Brightness.dark;

  void _toggleTheme() {
    setState(() {
      _brightness = _brightness == Brightness.dark
          ? Brightness.light
          : Brightness.dark;
    });
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoApp(
      title: 'Deuswell Native SwiftUI',
      theme: CupertinoThemeData(
        brightness: _brightness,
        primaryColor: CupertinoColors.activeBlue,
      ),
      home: ShowcaseHomePage(
        isDark: _brightness == Brightness.dark,
        onToggleTheme: _toggleTheme,
      ),
    );
  }
}

class ShowcaseHomePage extends StatefulWidget {
  const ShowcaseHomePage({
    super.key,
    required this.isDark,
    required this.onToggleTheme,
  });

  final bool isDark;
  final VoidCallback onToggleTheme;

  @override
  State<ShowcaseHomePage> createState() => _ShowcaseHomePageState();
}

class _ShowcaseHomePageState extends State<ShowcaseHomePage> {
  int _tabIndex = 0;
  DeusNativeCapabilities? _capabilities;
  DeusNativeTabBarStyle _tabBarStyle = DeusNativeTabBarStyle.withSearchButton;
  bool _quickActionsOpen = false;
  bool _tabBarMinimized = false;

  static const DeusNativeTabAccessory _playerAccessory = DeusNativeTabAccessory(
    title: 'Now Playing',
    subtitle: 'Deep Focus — Track 3',
    systemImage: 'music.note',
    trailingSystemImage: 'play.fill',
  );

  static const DeusNativeTabAccessory _inputAccessory = DeusNativeTabAccessory(
    title: '',
    systemImage: 'sparkles',
    trailingSystemImage: 'arrow.up.circle.fill',
    isInput: true,
    placeholder: 'Posez votre question...',
  );

  DeusNativeTabAccessory get _activeAccessory =>
      _tabBarStyle == DeusNativeTabBarStyle.withAccessoryAndSearch
          ? _inputAccessory
          : _playerAccessory;

  double _quickActionBottomInset(BuildContext context) {
    final safeBottom = MediaQuery.paddingOf(context).bottom;
    final hasAccessory = _tabBarStyle == DeusNativeTabBarStyle.withAccessory ||
        _tabBarStyle == DeusNativeTabBarStyle.withAccessoryAndSearch;
    if (hasAccessory) {
      if (_tabBarMinimized) {
        // Minimized player/input row: [active tab circle] [accessory] [+] (50pt + 2pt)
        return safeBottom + 60;
      }
      // Expanded: tabs pill (58pt) + spacing (8pt) + accessory (50pt / 44pt) + 2pt
      final accessoryHeight = _activeAccessory.isInput ? 44.0 : 50.0;
      return safeBottom + 58 + 8 + accessoryHeight + 10;
    }
    if (_tabBarStyle == DeusNativeTabBarStyle.compactPill && !_tabBarMinimized) {
      return safeBottom + 66;
    }
    // Standard / withSearchButton expanded (58pt + 2pt) or minimized pair pill (54+8+2)
    return safeBottom + 68;
  }

  @override
  void initState() {
    super.initState();
    unawaited(_loadCapabilities());
  }

  Future<void> _loadCapabilities() async {
    final caps = await DeusNativePlatformInfo.getCapabilities();
    if (!mounted) return;
    setState(() => _capabilities = caps);
  }

  void _openEntry(CatalogEntry entry) {
    unawaited(
      Navigator.of(context).push(
        CupertinoPageRoute<void>(
          builder: (_) => ComponentDetailPage(
            entry: entry,
            isDark: widget.isDark,
            onToggleTheme: widget.onToggleTheme,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final categories = CatalogCategory.values;
    final activeCategory = categories[_tabIndex];
    final entries = kCatalogEntries
        .where((e) => e.category == activeCategory)
        .toList();
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);
    final scaffoldBg = widget.isDark
        ? const Color(0xFF202125)
        : const Color(0xFFF2F2F7);

    return DeusNativeScaffold(
      backgroundColor: scaffoldBg,
      onTabBarMinimizedChanged: (m) => setState(() => _tabBarMinimized = m),
      navigationBar: DeusNativeNavigationBar(
        title: activeCategory.label,
        leadingActions: [
          DeusNativeBarAction(
            id: 'theme',
            systemImage: widget.isDark ? 'sun.max.fill' : 'moon.fill',
          ),
        ],
        trailingActions: const [
          DeusNativeBarAction(id: 'info', systemImage: 'info.circle'),
          DeusNativeBarAction(id: 'share', systemImage: 'square.and.arrow.up'),
        ],
        onAction: (id) async {
          if (id == 'theme') {
            widget.onToggleTheme();
          } else if (id == 'info') {
            final caps = _capabilities ?? DeusNativeCapabilities.unsupported;
            await DeusNativeAlertDialog.show(
              context,
              title: 'Runtime iOS',
              message:
                  'Version : ${caps.systemVersion}\n'
                  'Gauge : ${caps.supportsGauge}\n'
                  'MultiDatePicker : ${caps.supportsMultiDatePicker}\n'
                  'AnimatedSymbol : ${caps.supportsAnimatedSymbol}\n'
                  'NavigationStack : ${caps.supportsNavigationStack}',
              actions: const [DeusNativeMenuItem(id: 'ok', title: 'OK')],
            );
          } else if (id == 'share') {
            await DeusNativeActionSheet.show(
              context,
              title: 'Partager le catalogue',
              actions: const [
                DeusNativeMenuItem(id: 'copy', title: 'Copier le lien'),
                DeusNativeMenuItem(id: 'export', title: 'Exporter'),
                DeusNativeMenuItem(
                  id: 'cancel',
                  title: 'Annuler',
                  role: DeusNativeActionStyle.cancel,
                ),
              ],
            );
          }
        },
      ),
      tabBar: DeusNativeTabBar(
        key: ValueKey(_tabBarStyle),
        style: _tabBarStyle,
        selectedIndex: _tabIndex,
        searchSystemImage: _quickActionsOpen ? 'xmark' : 'plus',
        accessory: _activeAccessory,
        onAccessorySubmit: (text) async {
          await DeusNativeAlertDialog.show(
            context,
            title: 'Message envoyé',
            message: text,
            actions: const [DeusNativeMenuItem(id: 'ok', title: 'OK')],
          );
        },
        onSearchTap: () => setState(() => _quickActionsOpen = !_quickActionsOpen),
        items: const [
          DeusNativeTabItem(
            id: 'controls',
            title: 'Controls',
            systemImage: 'slider.horizontal.3',
          ),
          DeusNativeTabItem(
            id: 'pickers',
            title: 'Pickers',
            systemImage: 'calendar',
          ),
          DeusNativeTabItem(
            id: 'nav',
            title: 'Scroll',
            systemImage: 'magnifyingglass',
          ),
          DeusNativeTabItem(
            id: 'menus',
            title: 'Menus',
            systemImage: 'list.bullet',
          ),
          DeusNativeTabItem(
            id: 'modals',
            title: 'Modals',
            systemImage: 'rectangle.stack',
          ),
        ],
        onSelected: (index, _) => setState(() => _tabIndex = index),
      ),
      body: Stack(
        children: [
          Builder(
            builder: (innerContext) {
              final insets = MediaQuery.paddingOf(innerContext);
              return ListView(
                padding: EdgeInsets.fromLTRB(
                  16,
                  insets.top + 12,
                  16,
                  insets.bottom + 16,
                ),
                children: [
              if (_tabIndex == 0) ...[
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    'STYLE DE TAB BAR (LIQUID GLASS)',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: secondary,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 18),
                  child: _buildSurfaceCard(
                    isDark: widget.isDark,
                    padding: const EdgeInsets.all(10),
                    child: DeusNativeSegmentedControl(
                      selectedId: _tabBarStyle.name,
                      options: const [
                        DeusNativePickerOption(id: 'standard', label: 'Std'),
                        DeusNativePickerOption(
                          id: 'withSearchButton',
                          label: 'Search',
                        ),
                        DeusNativePickerOption(
                          id: 'withAccessory',
                          label: 'Player',
                        ),
                        DeusNativePickerOption(
                          id: 'withAccessoryAndSearch',
                          label: 'P+S',
                        ),
                        DeusNativePickerOption(
                          id: 'compactPill',
                          label: 'Pill',
                        ),
                      ],
                      onChanged: (id) {
                        setState(() {
                          _tabBarStyle = DeusNativeTabBarStyle.values.firstWhere(
                            (e) => e.name == id,
                            orElse: () => DeusNativeTabBarStyle.standard,
                          );
                        });
                      },
                    ),
                  ),
                ),
              ],
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  'TOUCHER UN COMPOSANT POUR VOIR LA DÉMO & LE CODE',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: secondary,
                  ),
                ),
              ),
              _buildSurfaceCard(
                isDark: widget.isDark,
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    for (var i = 0; i < entries.length; i++) ...[
                      if (i > 0)
                        Container(
                          margin: const EdgeInsets.only(left: 56),
                          height: 0.5,
                          color: CupertinoColors.separator
                              .resolveFrom(context)
                              .withValues(alpha: 0.5),
                        ),
                      CupertinoListTile(
                        backgroundColor: const Color(0x00000000),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        leading: Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: CupertinoColors.activeBlue.withValues(
                              alpha: 0.14,
                            ),
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: Icon(
                            entries[i].icon,
                            size: 18,
                            color: CupertinoColors.activeBlue,
                          ),
                        ),
                        title: Text(entries[i].name),
                        subtitle: Text(
                          '${entries[i].nativeApi} • ${entries[i].iosMin}',
                          style: TextStyle(fontSize: 12, color: secondary),
                        ),
                        trailing: const CupertinoListTileChevron(),
                        onTap: () => _openEntry(entries[i]),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          );
        },
      ),
          Positioned.fill(
            child: IgnorePointer(
              ignoring: !_quickActionsOpen,
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 220),
                opacity: _quickActionsOpen ? 1.0 : 0.0,
                child: GestureDetector(
                  onTap: () => setState(() => _quickActionsOpen = false),
                  child: ColoredBox(
                    color: CupertinoColors.black.withValues(alpha: 0.35),
                    child: AnimatedPadding(
                      duration: const Duration(milliseconds: 280),
                      curve: Curves.easeOutCubic,
                      padding: EdgeInsets.only(
                        bottom: _quickActionBottomInset(context),
                      ),
                      child: _quickActionsOpen
                          ? DeusNativeQuickActionOverlay(
                              onDismiss: () =>
                                  setState(() => _quickActionsOpen = false),
                              hintText: 'Maintenez appuyé pour modifier',
                              promptPlaceholder: '',
                              maxItems: 9,
                              availableItems: const [
                                DeusNativeQuickActionItem(
                                  id: 'water',
                                  title: 'Ajouter une\nhydratation',
                                  systemImage: 'drop.fill',
                                ),
                                DeusNativeQuickActionItem(
                                  id: 'gen_routine',
                                  title: 'Générer\nune routine',
                                  systemImage: 'sparkles',
                                ),
                                DeusNativeQuickActionItem(
                                  id: 'nap',
                                  title: 'Enregistrer\nla sieste',
                                  systemImage: 'moon.fill',
                                ),
                                DeusNativeQuickActionItem(
                                  id: 'caffeine',
                                  title: 'Ajouter de\nla caféine',
                                  systemImage: 'cup.and.saucer.fill',
                                ),
                              ],
                              items: const [
                                DeusNativeQuickActionItem(
                                  id: 'describe',
                                  title: 'Décrire\nl’aliment',
                                  systemImage: 'character.cursor.ibeam',
                                ),
                                DeusNativeQuickActionItem(
                                  id: 'import',
                                  title: 'Importer\nl’aliment',
                                  systemImage: 'photo.badge.plus',
                                ),
                                DeusNativeQuickActionItem(
                                  id: 'photo',
                                  title: 'Prendre une\nphoto',
                                  systemImage: 'camera.fill',
                                ),
                                DeusNativeQuickActionItem(
                                  id: 'scan',
                                  title: 'Scanner\nl’aliment',
                                  systemImage: 'barcode.viewfinder',
                                ),
                                DeusNativeQuickActionItem(
                                  id: 'ai',
                                  title: 'Demandez\nà l’IA',
                                  systemImage: 'sparkles',
                                  highlighted: true,
                                ),
                                DeusNativeQuickActionItem(
                                  id: 'search',
                                  title: 'Rechercher\nun aliment',
                                  systemImage: 'magnifyingglass',
                                ),
                                DeusNativeQuickActionItem(
                                  id: 'workout',
                                  title: 'Démarrer\nl’entraînement',
                                  systemImage:
                                      'figure.strengthtraining.traditional',
                                ),
                                DeusNativeQuickActionItem(
                                  id: 'routines',
                                  title: 'Voir les\nroutines',
                                  systemImage: 'list.clipboard.fill',
                                ),
                                DeusNativeQuickActionItem(
                                  id: 'activity',
                                  title: 'Enregistrer\nune activité',
                                  systemImage: 'figure.walk',
                                ),
                              ],
                              onItemTap: (id) async {
                                setState(() => _quickActionsOpen = false);
                                await DeusNativeAlertDialog.show(
                                  context,
                                  title: 'Action : $id',
                                  message:
                                      'Action lancée depuis le menu Liquid Glass.',
                                  actions: const [
                                    DeusNativeMenuItem(id: 'ok', title: 'OK'),
                                  ],
                                );
                              },
                              onPromptSubmit: (text) async {
                                setState(() => _quickActionsOpen = false);
                                await DeusNativeAlertDialog.show(
                                  context,
                                  title: 'Question envoyée',
                                  message: text,
                                  actions: const [
                                    DeusNativeMenuItem(id: 'ok', title: 'OK'),
                                  ],
                                );
                              },
                            )
                          : const SizedBox.shrink(),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSurfaceCard({
    required bool isDark,
    required EdgeInsetsGeometry padding,
    required Widget child,
  }) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: isDark
              ? const [Color(0xFF33353C), Color(0xFF2E3038)]
              : const [Color(0xFFFFFFFF), Color(0xFFFCFCFE)],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isDark
              ? const Color(0x0EFFFFFF)
              : const Color(0x0C000000),
          width: 0.5,
        ),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? const Color(0x24000000)
                : const Color(0x0C000000),
            blurRadius: isDark ? 6 : 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }
}
