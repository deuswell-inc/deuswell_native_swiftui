import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:deuswell_native_swiftui/deuswell_native_swiftui.dart';
import 'package:deuswell_native_swiftui_example/component_catalog.dart';
import 'package:flutter/services.dart';

class ComponentDetailPage extends StatefulWidget {
  const ComponentDetailPage({
    super.key,
    required this.entry,
    required this.isDark,
    required this.onToggleTheme,
  });

  final CatalogEntry entry;
  final bool isDark;
  final VoidCallback onToggleTheme;

  @override
  State<ComponentDetailPage> createState() => _ComponentDetailPageState();
}

class _ComponentDetailPageState extends State<ComponentDetailPage> {
  String _status = 'Interagis avec le composant ci-dessus';
  bool _copied = false;

  // Interactive preview states
  bool _boolVal = true;
  double _sliderVal = 0.5;
  bool _isDragging = false;
  double _stepperVal = 3;
  Color _colorVal = CupertinoColors.systemIndigo;
  String _selectedId = 'swiftui';
  String _sidebarId = 'home';
  bool _sidebarCollapsed = false;
  String _activeIcon = 'grid';
  DateTime _dateVal = DateTime.now();
  List<DateTime> _multiDates = [DateTime.now()];
  String _textVal = '';
  int _bounceCount = 0;
  DeusNativeScrollEdgeStyle _edgeStyle = DeusNativeScrollEdgeStyle.soft;
  DeusNativeTabBarStyle _tabStyle = DeusNativeTabBarStyle.withSearchButton;
  int _demoTabIdx = 0;
  String _searchText = '';
  bool _showUpgradeBanner = true;
  List<String> _chipSingle = const ['all'];
  List<String> _chipMulti = const ['swift', 'ios26'];
  bool _previewReady = false;
  final GlobalKey _popoverKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    // Wait until the route transition settles so UIKitView overlays never clip
    // or flash grey during CupertinoPageRoute's horizontal slide animation.
    Future<void>.delayed(const Duration(milliseconds: 280), () {
      if (mounted) setState(() => _previewReady = true);
    });
  }

  void _log(String msg) => setState(() => _status = msg);

  Future<void> _copyCode() async {
    await Clipboard.setData(ClipboardData(text: widget.entry.codeSnippet));
    if (!mounted) return;
    setState(() => _copied = true);
    await Future<void>.delayed(const Duration(seconds: 2));
    if (mounted) setState(() => _copied = false);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = CupertinoTheme.brightnessOf(context) == Brightness.dark;
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);
    final cardBg = CupertinoColors.secondarySystemGroupedBackground.resolveFrom(
      context,
    );

    final navBar = DeusNativeNavigationBar(
      title: widget.entry.name,
      leadingActions: const [
        DeusNativeBarAction(id: 'back', systemImage: 'chevron.left'),
      ],
      trailingActions: [
        DeusNativeBarAction(
          id: 'theme',
          systemImage: isDark ? 'sun.max.fill' : 'moon.fill',
        ),
      ],
      onAction: (id) {
        if (id == 'back') {
          Navigator.of(context).pop();
        } else if (id == 'theme') {
          widget.onToggleTheme();
        }
      },
    );

    if (widget.entry.id == 'scroll_nav') {
      final items = List.generate(
        24,
        (i) => DeusNativeListItem(
          id: 'item_$i',
          title: 'Library item ${i + 1}',
          subtitle: 'Recently Added • Soft Scroll Edge Effect',
          systemImage: 'clock.fill',
        ),
      );
      return CupertinoPageScaffold(
        child: SafeArea(
          bottom: false,
          child: DeusNativeScrollNavigationView(
            title: 'Library',
            showBackButton: true,
            onBack: () => Navigator.of(context).pop(),
            searchText: _searchText,
            scrollEdgeStyle: _edgeStyle,
            trailingActions: [
              DeusNativeBarAction(
                id: 'theme',
                systemImage: isDark ? 'sun.max.fill' : 'moon.fill',
              ),
              const DeusNativeBarAction(
                id: 'edge',
                systemImage: 'rectangle.topthird.inset.filled',
              ),
            ],
            onToolbarAction: (id) {
              if (id == 'theme') {
                widget.onToggleTheme();
              } else if (id == 'edge') {
                setState(() {
                  _edgeStyle = _edgeStyle == DeusNativeScrollEdgeStyle.soft
                      ? DeusNativeScrollEdgeStyle.hard
                      : DeusNativeScrollEdgeStyle.soft;
                });
              }
            },
            items: items,
            onSearchChanged: (q) => setState(() => _searchText = q),
            onItemTap: (id) => _log('Tap → $id'),
          ),
        ),
      );
    }

    return DeusNativeScaffold(
      navigationBar: navBar,
      body: Builder(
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
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _badge(widget.entry.nativeApi, CupertinoColors.activeBlue),
                  _badge(widget.entry.iosMin, CupertinoColors.systemGreen),
                ],
              ),
              const SizedBox(height: 16),
              _sectionTitle('APERÇU INTERACTIF', secondary),
              _glassSectionCard(
                cardBg: cardBg,
                cornerRadius: 18,
                child: _previewReady
                    ? _buildLiveDemo()
                    : const SizedBox(
                        height: 48,
                        child: Center(child: CupertinoActivityIndicator()),
                      ),
              ),
              const SizedBox(height: 8),
              Text(_status, style: TextStyle(fontSize: 12, color: secondary)),
              const SizedBox(height: 20),
              _sectionTitle('EXPLICATION', secondary),
              _glassSectionCard(
                cardBg: cardBg,
                cornerRadius: 18,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.entry.summary,
                      style: TextStyle(
                        fontSize: 15,
                        color: CupertinoColors.label.resolveFrom(context),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Effets iOS natifs : ${widget.entry.effects}',
                      style: TextStyle(fontSize: 13, color: secondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _sectionTitle('UTILISATION EN DART', secondary),
                  CupertinoButton(
                    padding: EdgeInsets.zero,
                    onPressed: () => unawaited(_copyCode()),
                    child: Text(_copied ? 'Copié ✓' : 'Copier'),
                  ),
                ],
              ),
              _glassSectionCard(
                cardBg: cardBg,
                cornerRadius: 16,
                child: Text(
                  widget.entry.codeSnippet,
                  style: TextStyle(
                    fontFamily: 'Courier',
                    fontSize: 12.5,
                    color: CupertinoColors.label.resolveFrom(context),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _glassSectionCard({
    required Color cardBg,
    required double cornerRadius,
    required Widget child,
  }) {
    if (!_previewReady) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(cornerRadius),
        ),
        child: child,
      );
    }
    return DeusNativeGlassCard(
      cornerRadius: cornerRadius,
      child: child,
    );
  }

  Widget _badge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  Widget _sectionTitle(String text, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  Widget _buildLiveDemo() {
    switch (widget.entry.id) {
      case 'button':
        return Column(
          children: [
            DeusNativeButton(
              label: 'Filled (Glass Prominent)',
              systemImage: 'arrow.right.circle.fill',
              style: DeusNativeButtonStyle.filled,
              onPressed: () => _log('Clic Filled'),
            ),
            const SizedBox(height: 8),
            DeusNativeButton(
              label: 'Bordered (Glass)',
              style: DeusNativeButtonStyle.bordered,
              onPressed: () => _log('Clic Bordered'),
            ),
            const SizedBox(height: 8),
            DeusNativeButton(
              label: 'Tinted',
              systemImage: 'sparkles',
              style: DeusNativeButtonStyle.tinted,
              tint: CupertinoColors.systemIndigo,
              onPressed: () => _log('Clic Tinted'),
            ),
            const SizedBox(height: 8),
            DeusNativeButton(
              label: 'Plain',
              style: DeusNativeButtonStyle.plain,
              onPressed: () => _log('Clic Plain'),
            ),
            const SizedBox(height: 8),
            DeusNativeButton(
              label: 'Borderless',
              style: DeusNativeButtonStyle.borderless,
              onPressed: () => _log('Clic Borderless'),
            ),
            const SizedBox(height: 8),
            DeusNativeButton(
              label: 'Destructive',
              systemImage: 'trash',
              style: DeusNativeButtonStyle.destructive,
              onPressed: () => _log('Clic Destructive'),
            ),
            const SizedBox(height: 8),
            const DeusNativeButton(
              label: 'Désactivé (enabled: false)',
              style: DeusNativeButtonStyle.filled,
              enabled: false,
            ),
          ],
        );
      case 'switch':
        return DeusNativeSwitch(
          label: 'Notifications',
          value: _boolVal,
          onChanged: (v) {
            setState(() => _boolVal = v);
            _log('Switch → $v');
          },
        );
      case 'checkbox':
        return DeusNativeCheckbox(
          label: 'Accepter les conditions',
          value: _boolVal,
          onChanged: (v) {
            setState(() => _boolVal = v);
            _log('Checkbox → $v');
          },
        );
      case 'slider':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DeusNativeSlider(
              value: _sliderVal,
              step: 0.1,
              onEditingChanged: (d) => setState(() => _isDragging = d),
              onChanged: (v) {
                setState(() => _sliderVal = v);
                _log(
                  'Valeur: ${(v * 100).round()}%${_isDragging ? " (glissement…)" : ""}',
                );
              },
            ),
            const SizedBox(height: 6),
            DeusNativeGauge(
              value: _sliderVal,
              label: _isDragging ? 'Haptique active…' : 'Cran par step (10%)',
              currentValueLabel: '${(_sliderVal * 100).round()}%',
            ),
          ],
        );
      case 'stepper':
        return DeusNativeStepper(
          label: 'Quantité : ${_stepperVal.toInt()}',
          value: _stepperVal,
          min: 0,
          max: 20,
          onChanged: (v) {
            setState(() => _stepperVal = v);
            _log('Stepper → ${v.toInt()}');
          },
        );
      case 'gauge':
        return Column(
          children: [
            DeusNativeGauge(
              value: _sliderVal,
              label: 'Linéaire',
              currentValueLabel: '${(_sliderVal * 100).round()}%',
            ),
            const SizedBox(height: 12),
            DeusNativeSlider(
              value: _sliderVal,
              onChanged: (v) => setState(() => _sliderVal = v),
            ),
          ],
        );
      case 'color_picker':
        return DeusNativeColorPicker(
          label: 'Couleur accent',
          color: _colorVal,
          onChanged: (c) {
            setState(() => _colorVal = c);
            _log(
              'Couleur: 0x${DeusNativeColorCodec.encode(c)?.toRadixString(16)}',
            );
          },
        );
      case 'chips':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Sélection simple', style: TextStyle(fontSize: 12)),
            const SizedBox(height: 6),
            DeusNativeChipGroup(
              selectedIds: _chipSingle,
              items: const [
                DeusNativeChipItem(id: 'all', label: 'Tous'),
                DeusNativeChipItem(
                  id: 'new',
                  label: 'Nouveaux',
                  systemImage: 'sparkles',
                ),
                DeusNativeChipItem(
                  id: 'top',
                  label: 'Populaires',
                  systemImage: 'flame.fill',
                ),
                DeusNativeChipItem(
                  id: 'saved',
                  label: 'Enregistrés',
                  systemImage: 'bookmark.fill',
                ),
              ],
              onSelectionChanged: (ids) {
                setState(() => _chipSingle = ids);
                _log('Chip simple → $ids');
              },
            ),
            const SizedBox(height: 14),
            const Text(
              'Multi-sélection + suppression',
              style: TextStyle(fontSize: 12),
            ),
            const SizedBox(height: 6),
            DeusNativeChipGroup(
              multiSelect: true,
              selectedIds: _chipMulti,
              items: const [
                DeusNativeChipItem(
                  id: 'swift',
                  label: 'SwiftUI',
                  systemImage: 'swift',
                ),
                DeusNativeChipItem(
                  id: 'ios26',
                  label: 'iOS 26+',
                  systemImage: 'iphone',
                ),
                DeusNativeChipItem(
                  id: 'glass',
                  label: 'Liquid Glass',
                  deletable: true,
                ),
                DeusNativeChipItem(
                  id: 'haptics',
                  label: 'Haptics',
                  systemImage: 'waveform',
                  deletable: true,
                ),
              ],
              onSelectionChanged: (ids) {
                setState(() => _chipMulti = ids);
                _log('Chips multi → $ids');
              },
              onDelete: (id) => _log('Chip supprimé → $id'),
            ),
          ],
        );
      case 'symbol_group':
        return Column(
          children: [
            DeusNativeSymbolGroup(
              items: [
                DeusNativeSymbolGroupItem(
                  id: 'list',
                  systemImage: 'list.bullet',
                  selected: _activeIcon == 'list',
                ),
                DeusNativeSymbolGroupItem(
                  id: 'grid',
                  systemImage: 'square.grid.2x2',
                  selected: _activeIcon == 'grid',
                ),
                DeusNativeSymbolGroupItem(
                  id: 'map',
                  systemImage: 'map',
                  selected: _activeIcon == 'map',
                ),
                const DeusNativeSymbolGroupItem(
                  id: 'share',
                  systemImage: 'square.and.arrow.up',
                ),
              ],
              onTap: (id) {
                setState(() => _activeIcon = id);
                _log('SymbolGroup → $id');
              },
            ),
            const SizedBox(height: 10),
            DeusNativeSymbolGroup(
              compact: true,
              items: const [
                DeusNativeSymbolGroupItem(
                  id: 'edit',
                  systemImage: 'pencil',
                  label: 'Edit',
                ),
                DeusNativeSymbolGroupItem(
                  id: 'pin',
                  systemImage: 'pin',
                  label: 'Pin',
                ),
                DeusNativeSymbolGroupItem(
                  id: 'del',
                  systemImage: 'trash',
                  role: DeusNativeActionStyle.destructive,
                ),
              ],
              onTap: (id) => _log('Compact → $id'),
            ),
          ],
        );
      case 'media':
        return Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                const DeusNativeActivityIndicator(label: 'Chargement'),
                DeusNativeSymbolImage(
                  systemName: 'swift',
                  size: 28,
                  color: _colorVal,
                ),
                DeusNativeAnimatedSymbol(
                  systemName: 'bell.badge.fill',
                  size: 28,
                  color: CupertinoColors.systemOrange,
                  trigger: _bounceCount,
                ),
              ],
            ),
            const SizedBox(height: 10),
            DeusNativeButton(
              label: 'Déclencher Bounce',
              style: DeusNativeButtonStyle.bordered,
              onPressed: () {
                setState(() => _bounceCount++);
                _log('Bounce #$_bounceCount');
              },
            ),
          ],
        );
      case 'segmented':
        return DeusNativeSegmentedControl(
          selectedId: _selectedId,
          options: const [
            DeusNativePickerOption(id: 'swiftui', label: 'SwiftUI'),
            DeusNativePickerOption(id: 'uikit', label: 'UIKit'),
            DeusNativePickerOption(id: 'flutter', label: 'Flutter'),
          ],
          onChanged: (id) {
            setState(() => _selectedId = id);
            _log('Segment → $id');
          },
        );
      case 'picker':
        return Column(
          children: [
            DeusNativePicker(
              label: 'Style menu',
              selectedId: _selectedId,
              style: DeusNativePickerStyle.menu,
              options: const [
                DeusNativePickerOption(id: 'swiftui', label: 'Français'),
                DeusNativePickerOption(id: 'uikit', label: 'English'),
                DeusNativePickerOption(id: 'flutter', label: 'Español'),
              ],
              onChanged: (id) {
                setState(() => _selectedId = id);
                _log('Picker → $id');
              },
            ),
            DeusNativePicker(
              label: 'Style roue',
              selectedId: _selectedId,
              style: DeusNativePickerStyle.wheel,
              height: 120,
              options: const [
                DeusNativePickerOption(id: 'swiftui', label: 'Français'),
                DeusNativePickerOption(id: 'uikit', label: 'English'),
                DeusNativePickerOption(id: 'flutter', label: 'Español'),
              ],
              onChanged: (id) {
                setState(() => _selectedId = id);
                _log('Wheel → $id');
              },
            ),
          ],
        );
      case 'date_picker':
        return Column(
          children: [
            DeusNativeDatePicker(
              label: 'Compact (Date)',
              selectedDate: _dateVal,
              onChanged: (d) {
                setState(() => _dateVal = d);
                _log('Date → ${DeusNativeDateCodec.encodeDay(d)}');
              },
            ),
            const SizedBox(height: 8),
            DeusNativeDatePicker(
              label: 'Heure (Time)',
              mode: DeusNativeDatePickerMode.time,
              selectedDate: _dateVal,
              onChanged: (d) {
                setState(() => _dateVal = d);
                _log(
                  'Heure → ${d.hour}:${d.minute.toString().padLeft(2, '0')}',
                );
              },
            ),
            const SizedBox(height: 8),
            DeusNativeDatePicker(
              label: 'Date & Heure',
              mode: DeusNativeDatePickerMode.dateAndTime,
              selectedDate: _dateVal,
              onChanged: (d) {
                setState(() => _dateVal = d);
                _log(
                  'Date & Heure → ${DeusNativeDateCodec.encodeDay(d)} ${d.hour}:${d.minute.toString().padLeft(2, '0')}',
                );
              },
            ),
            const SizedBox(height: 8),
            DeusNativeDatePicker(
              label: 'Calendrier',
              style: DeusNativeDatePickerStyle.graphical,
              height: 320,
              selectedDate: _dateVal,
              onChanged: (d) {
                setState(() => _dateVal = d);
                _log('Calendrier → ${DeusNativeDateCodec.encodeDay(d)}');
              },
            ),
          ],
        );
      case 'multi_date_picker':
        return DeusNativeMultiDatePicker(
          selectedDates: _multiDates,
          onChanged: (list) {
            setState(() => _multiDates = list);
            _log('${list.length} date(s) sélectionnée(s)');
          },
        );
      case 'text_inputs':
        return Column(
          children: [
            DeusNativeTextField(
              text: _textVal,
              placeholder: 'Saisie native SwiftUI...',
              onChanged: (v) {
                setState(() => _textVal = v);
                _log('TextField: "$v"');
              },
            ),
            const SizedBox(height: 10),
            DeusNativeTextEditor(
              text: _textVal,
              height: 96,
              onChanged: (v) => setState(() => _textVal = v),
            ),
          ],
        );
      case 'ai_composer':
        return Column(
          children: [
            DeusNativeSwitch(
              label: 'Bandeau "Poursuivez la conversation"',
              value: _showUpgradeBanner,
              onChanged: (v) => setState(() => _showUpgradeBanner = v),
            ),
            const SizedBox(height: 12),
            DeusNativeAIComposer(
              showUpgradeBanner: _showUpgradeBanner,
              modeOptions: const [
                DeusNativeMenuItem(id: 'adaptive', title: 'Adaptatif', systemImage: 'sparkles'),
                DeusNativeMenuItem(id: 'fast', title: 'Rapide', systemImage: 'bolt.fill'),
                DeusNativeMenuItem(id: 'deep', title: 'Approfondi', systemImage: 'brain.head.profile'),
              ],
              onModeSelected: (id) => _log('Mode sélectionné → $id'),
              onSend: (text) => _log('Envoyé → "$text"'),
              onAttachTap: () => _log('Bouton + touché'),
              onModeTap: () => _log('Mode Adaptatif touché'),
              onMicTap: () => _log('Micro touché'),
              onBannerAction: () => _log('Découvrir Pro → touché'),
            ),
          ],
        );
      case 'input_variants':
        return Column(
          children: [
            DeusNativeInput(
              value: _textVal,
              variant: DeusNativeInputVariant.pill,
              placeholder: 'Capsule 44pt (style Apple)...',
              leadingSystemImage: 'sparkles',
              trailingSystemImage: 'arrow.up.circle.fill',
              onChanged: (v) => setState(() => _textVal = v),
              onSubmitted: (v) => _log('Pill → "$v"'),
            ),
            const SizedBox(height: 12),
            DeusNativeInput(
              value: _searchText,
              variant: DeusNativeInputVariant.search,
              placeholder: 'Rechercher...',
              onChanged: (v) => setState(() => _searchText = v),
              onSubmitted: (v) => _log('Search → "$v"'),
            ),
            const SizedBox(height: 12),
            DeusNativeInput(
              value: _textVal,
              variant: DeusNativeInputVariant.textField,
              placeholder: 'Champ texte standard...',
              leadingSystemImage: 'person.fill',
              onChanged: (v) => setState(() => _textVal = v),
            ),
            const SizedBox(height: 12),
            DeusNativeInput(
              value: _textVal,
              variant: DeusNativeInputVariant.password,
              placeholder: 'Mot de passe...',
              onChanged: (v) => setState(() => _textVal = v),
            ),
            const SizedBox(height: 12),
            DeusNativeInput(
              value: _textVal,
              variant: DeusNativeInputVariant.textArea,
              placeholder: 'Zone de texte multiligne (TextArea)...',
              onChanged: (v) => setState(() => _textVal = v),
            ),
          ],
        );
      case 'scroll_nav':
        final items = List.generate(
          16,
          (i) => DeusNativeListItem(
            id: 'item_$i',
            title: 'Library item ${i + 1}',
            subtitle: 'Recently Added',
            systemImage: 'clock.fill',
          ),
        );
        return Column(
          children: [
            DeusNativeSegmentedControl(
              selectedId: _edgeStyle.name,
              options: const [
                DeusNativePickerOption(id: 'soft', label: 'Soft'),
                DeusNativePickerOption(id: 'hard', label: 'Hard'),
                DeusNativePickerOption(id: 'automatic', label: 'Auto'),
              ],
              onChanged: (id) {
                setState(() {
                  _edgeStyle = DeusNativeScrollEdgeStyle.values.firstWhere(
                    (e) => e.name == id,
                    orElse: () => DeusNativeScrollEdgeStyle.soft,
                  );
                });
                _log('ScrollEdgeStyle → $id');
              },
            ),
            const SizedBox(height: 10),
            DeusNativeScrollNavigationView(
              title: 'Library',
              height: 360,
              searchText: _searchText,
              scrollEdgeStyle: _edgeStyle,
              items: items,
              onSearchChanged: (q) => setState(() => _searchText = q),
              onItemTap: (id) => _log('Tap → $id'),
            ),
          ],
        );
      case 'sidebar':
        return SizedBox(
          height: 360,
          child: Stack(
            children: [
              Positioned.fill(
                child: AnimatedPadding(
                  duration: const Duration(milliseconds: 360),
                  curve: Curves.easeOutCubic,
                  padding: EdgeInsets.only(
                    left: _sidebarCollapsed ? 0 : 228,
                    top: _sidebarCollapsed ? 62 : 0,
                  ),
                  child: Center(
                    child: Text(
                      'Sélection :\n$_sidebarId\n(${_sidebarCollapsed ? 'App Bar' : 'Sidebar'})',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 14),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 0,
                left: 0,
                right: _sidebarCollapsed ? 0 : null,
                bottom: _sidebarCollapsed ? null : 0,
                child: DeusNativeSidebar(
                  title: 'Workspace',
                  width: _sidebarCollapsed ? null : 220,
                  height: _sidebarCollapsed ? 58 : 360,
                  showSearch: true,
                  collapsible: true,
                  isCollapsed: _sidebarCollapsed,
                  onCollapsedChanged: (collapsed) {
                    setState(() => _sidebarCollapsed = collapsed);
                    _log(
                      collapsed
                          ? 'Sidebar réduite → App Bar'
                          : 'App Bar → Sidebar',
                    );
                  },
                  selectedId: _sidebarId,
                  items: const [
                    DeusNativeSidebarItem(
                      id: 'home',
                      title: 'Accueil',
                      systemImage: 'house.fill',
                    ),
                    DeusNativeSidebarItem(
                      id: 'inbox',
                      title: 'Boîte',
                      systemImage: 'tray.fill',
                      badge: '4',
                      section: 'Favoris',
                    ),
                    DeusNativeSidebarItem(
                      id: 'starred',
                      title: 'Favoris',
                      systemImage: 'star.fill',
                      section: 'Favoris',
                    ),
                    DeusNativeSidebarItem(
                      id: 'projects',
                      title: 'Projets',
                      systemImage: 'folder.fill',
                      section: 'Espace',
                    ),
                    DeusNativeSidebarItem(
                      id: 'settings',
                      title: 'Réglages',
                      systemImage: 'gearshape.fill',
                      section: 'Espace',
                    ),
                  ],
                  onSelected: (id) {
                    setState(() => _sidebarId = id);
                    _log('Sidebar → $id');
                  },
                  onSearchChanged: (q) => _log('Sidebar search → $q'),
                ),
              ),
            ],
          ),
        );
      case 'tab_bar_styles':
        return Column(
          children: [
            DeusNativeSegmentedControl(
              selectedId: _tabStyle.name,
              options: const [
                DeusNativePickerOption(id: 'standard', label: 'Std'),
                DeusNativePickerOption(id: 'withSearchButton', label: 'Search'),
                DeusNativePickerOption(id: 'withAccessory', label: 'Player'),
                DeusNativePickerOption(
                  id: 'withAccessoryAndSearch',
                  label: 'P+S',
                ),
                DeusNativePickerOption(id: 'compactPill', label: 'Pill'),
              ],
              onChanged: (id) {
                setState(() {
                  _tabStyle = DeusNativeTabBarStyle.values.firstWhere(
                    (e) => e.name == id,
                    orElse: () => DeusNativeTabBarStyle.standard,
                  );
                });
                _log('TabBar style → $id');
              },
            ),
            const SizedBox(height: 12),
            DeusNativeTabBar(
              key: ValueKey(_tabStyle),
              style: _tabStyle,
              selectedIndex: _demoTabIdx,
              accessory: const DeusNativeTabAccessory(
                title: 'Now Playing',
                subtitle: 'Deep Focus — Track 3',
                systemImage: 'music.note',
                trailingSystemImage: 'play.fill',
              ),
              items: const [
                DeusNativeTabItem(
                  id: 'home',
                  title: 'Home',
                  systemImage: 'house.fill',
                ),
                DeusNativeTabItem(
                  id: 'profile',
                  title: 'Profile',
                  systemImage: 'person.fill',
                ),
                DeusNativeTabItem(
                  id: 'settings',
                  title: 'Settings',
                  systemImage: 'gearshape.fill',
                ),
              ],
              onSearchTap: () => _log('Tap bouton Search détaché'),
              onAccessoryTap: () => _log('Tap mini-player accessoire'),
              onSelected: (i, id) {
                setState(() => _demoTabIdx = i);
                _log('Tab → $id ($i)');
              },
            ),
          ],
        );
      case 'popup_menu':
      case 'context_menu':
        const items = [
          DeusNativeMenuItem(
            id: 'edit',
            title: 'Modifier',
            systemImage: 'pencil',
          ),
          DeusNativeMenuItem(
            id: 'export',
            title: 'Exporter sous...',
            systemImage: 'square.and.arrow.up',
            children: [
              DeusNativeMenuItem(
                id: 'pdf',
                title: 'Document PDF',
                systemImage: 'doc.richtext',
              ),
              DeusNativeMenuItem(
                id: 'png',
                title: 'Image PNG',
                systemImage: 'photo',
              ),
              DeusNativeMenuItem(
                id: 'more',
                title: 'Autres formats',
                systemImage: 'ellipsis',
                children: [
                  DeusNativeMenuItem(id: 'csv', title: 'CSV'),
                  DeusNativeMenuItem(id: 'json', title: 'JSON'),
                ],
              ),
            ],
          ),
          DeusNativeMenuItem(
            id: 'del',
            title: 'Supprimer',
            systemImage: 'trash',
            role: DeusNativeActionStyle.destructive,
          ),
        ];
        if (widget.entry.id == 'popup_menu') {
          return DeusNativePopupMenu(
            label: 'Ouvrir menu imbriqué',
            systemImage: 'ellipsis.circle',
            items: items,
            onSelected: (id) => _log('Menu → $id'),
          );
        }
        return DeusNativeContextMenu(
          label: 'Appui long pour sous-menu',
          subtitle: 'Contient des menus imbriqués',
          systemImage: 'doc.text',
          items: items,
          onSelected: (id) => _log('ContextMenu → $id'),
        );
      case 'list_card':
        return Column(
          children: [
            DeusNativeCard(
              title: 'DeusNativeCard (Liquid Glass)',
              subtitle: 'Composition SwiftUI native iOS 26+',
              systemImage: 'sparkles',
              onTap: () => _log('Tap DeusNativeCard'),
            ),
            const SizedBox(height: 12),
            DeusNativeList(
              sectionTitle: 'Paramètres',
              height: 180,
              items: const [
                DeusNativeListItem(
                  id: 'wifi',
                  title: 'Wi-Fi',
                  trailingText: 'On',
                  systemImage: 'wifi',
                ),
                DeusNativeListItem(
                  id: 'bt',
                  title: 'Bluetooth',
                  trailingText: 'Actif',
                  systemImage: 'antenna.radiowaves.left.and.right',
                ),
              ],
              onTap: (id) => _log('List → $id'),
            ),
          ],
        );
      case 'nav_stack':
        return DeusNativeNavigationStack(
          title: 'Explorer',
          height: 220,
          items: const [
            DeusNativeListItem(
              id: 'a',
              title: 'Article 1',
              subtitle: 'Ouvre une vue SwiftUI',
              systemImage: 'doc.text',
            ),
            DeusNativeListItem(
              id: 'b',
              title: 'Article 2',
              subtitle: 'Swipe-back natif',
              systemImage: 'star.fill',
            ),
          ],
          onSelect: (id) => _log('NavStack → $id'),
        );
      case 'toast':
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            DeusNativeButton(
              label: 'Succès',
              systemImage: 'checkmark.circle.fill',
              style: DeusNativeButtonStyle.tinted,
              onPressed: () {
                DeusNativeToast.show(
                  context,
                  message: 'Aliment enregistré',
                  style: DeusNativeToastStyle.success,
                  actionLabel: 'Annuler',
                  onAction: () => _log('Toast → Annuler'),
                );
                _log('Toast succès');
              },
            ),
            DeusNativeButton(
              label: 'Info',
              systemImage: 'info.circle.fill',
              style: DeusNativeButtonStyle.tinted,
              onPressed: () {
                DeusNativeToast.show(
                  context,
                  message: 'Synchronisation en cours…',
                );
                _log('Toast info');
              },
            ),
            DeusNativeButton(
              label: 'Erreur',
              systemImage: 'xmark.octagon.fill',
              style: DeusNativeButtonStyle.tinted,
              onPressed: () {
                DeusNativeToast.show(
                  context,
                  message: 'Connexion perdue',
                  style: DeusNativeToastStyle.error,
                  actionLabel: 'Réessayer',
                  onAction: () => _log('Toast → Réessayer'),
                );
                _log('Toast erreur');
              },
            ),
            DeusNativeButton(
              label: 'Gradient',
              systemImage: 'sparkles',
              style: DeusNativeButtonStyle.filled,
              onPressed: () {
                DeusNativeToast.show(
                  context,
                  message: 'Nouvel objectif atteint',
                  systemImage: 'sparkles',
                  gradientColors: const [
                    Color(0xFF5E5CE6),
                    Color(0xFFBF5AF2),
                    Color(0xFF0A84FF),
                  ],
                  actionLabel: 'Voir',
                  onAction: () => _log('Toast → Voir'),
                );
                _log('Toast gradient');
              },
            ),
          ],
        );
      case 'alert':
        return DeusNativeButton(
          label: 'Afficher AlertDialog natif',
          onPressed: () async {
            final res = await DeusNativeAlertDialog.show(
              context,
              title: 'Supprimer le brouillon ?',
              message: 'Cette action est irréversible.',
              actions: const [
                DeusNativeMenuItem(
                  id: 'cancel',
                  title: 'Annuler',
                  role: DeusNativeActionStyle.cancel,
                ),
                DeusNativeMenuItem(
                  id: 'delete',
                  title: 'Supprimer',
                  role: DeusNativeActionStyle.destructive,
                ),
              ],
            );
            _log('AlertDialog → $res');
          },
        );
      case 'action_sheet':
        return DeusNativeButton(
          label: 'Afficher ActionSheet natif',
          onPressed: () async {
            final res = await DeusNativeActionSheet.show(
              context,
              title: 'Format d’export',
              actions: const [
                DeusNativeMenuItem(id: 'pdf', title: 'PDF'),
                DeusNativeMenuItem(id: 'csv', title: 'CSV'),
                DeusNativeMenuItem(
                  id: 'cancel',
                  title: 'Annuler',
                  role: DeusNativeActionStyle.cancel,
                ),
              ],
            );
            _log('ActionSheet → $res');
          },
        );
      case 'sheet':
        return Column(
          children: [
            DeusNativeButton(
              label: 'Sheet fixe 50% (reste à 50%)',
              onPressed: () async {
                final res = await DeusNativeSheet.show(
                  context,
                  title: 'Feuille fixe 50%',
                  message: 'Reste exactement à 50% (ne monte pas jusqu’en haut).',
                  detents: const [DeusNativeSheetDetent.medium],
                  showGrabber: true,
                  actions: const [
                    DeusNativeMenuItem(
                      id: 'ok',
                      title: 'Confirmer',
                      systemImage: 'checkmark.circle',
                    ),
                    DeusNativeMenuItem(
                      id: 'archive',
                      title: 'Archiver',
                      systemImage: 'archivebox',
                    ),
                  ],
                );
                _log('Sheet 50% fixe → $res');
              },
            ),
            const SizedBox(height: 10),
            DeusNativeButton(
              label: 'Sheet 50% → plein écran',
              systemImage: 'arrow.up.and.down.circle',
              style: DeusNativeButtonStyle.bordered,
              onPressed: () async {
                final res = await DeusNativeSheet.show(
                  context,
                  title: 'Feuille redimensionnable',
                  message: 'Ouvre à 50% et monte jusqu’en haut quand tu tires la poignée.',
                  detents: const [
                    DeusNativeSheetDetent.medium,
                    DeusNativeSheetDetent.large,
                  ],
                  showGrabber: true,
                  actions: const [
                    DeusNativeMenuItem(id: 'ok', title: 'Confirmer', systemImage: 'checkmark.circle'),
                    DeusNativeMenuItem(id: 'archive', title: 'Archiver', systemImage: 'archivebox'),
                  ],
                );
                _log('Sheet 50%→100% → $res');
              },
            ),
            const SizedBox(height: 10),
            DeusNativeButton(
              label: 'Ouvrir vraie Page Sheet native empilée',
              systemImage: 'rectangle.stack.badge.plus',
              style: DeusNativeButtonStyle.bordered,
              onPressed: () async {
                await DeusNativePageSheet.showNative(
                  context,
                  title: 'Score de stress',
                  subtitle: 'La page derrière se réduit avec le vrai rayon continu iOS 26/27.',
                  stackButtonTitle: 'Empiler une 2e feuille native',
                );
              },
            ),
          ],
        );
      case 'popover':
        return Container(
          key: _popoverKey,
          child: DeusNativeButton(
            label: 'Afficher Popover natif',
            onPressed: () async {
              final box =
                  _popoverKey.currentContext?.findRenderObject() as RenderBox?;
              final rect = box != null
                  ? box.localToGlobal(Offset.zero) & box.size
                  : const Rect.fromLTWH(100, 300, 100, 44);
              final res = await DeusNativePopover.show(
                context,
                title: 'Actions rapides',
                message: 'Popover ancré en Dark / Light',
                sourceRect: rect,
                actions: const [
                  DeusNativeMenuItem(
                    id: 'pin',
                    title: 'Épingler',
                    systemImage: 'pin',
                  ),
                  DeusNativeMenuItem(
                    id: 'dup',
                    title: 'Dupliquer',
                    systemImage: 'plus.square.on.square',
                  ),
                ],
              );
              _log('Popover → $res');
            },
          ),
        );
      default:
        return const SizedBox.shrink();
    }
  }
}
