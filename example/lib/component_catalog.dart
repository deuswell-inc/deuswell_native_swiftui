import 'package:cupertino_ui/cupertino_ui.dart';

enum CatalogCategory {
  controls('Controls'),
  pickers('Pickers'),
  navigation('Scroll & Nav'),
  menusLists('Menus & Lists'),
  modals('Modals');

  const CatalogCategory(this.label);
  final String label;
}

class CatalogEntry {
  const CatalogEntry({
    required this.id,
    required this.name,
    required this.category,
    required this.nativeApi,
    required this.iosMin,
    required this.icon,
    required this.summary,
    required this.effects,
    required this.codeSnippet,
  });

  final String id;
  final String name;
  final CatalogCategory category;
  final String nativeApi;
  final String iosMin;
  final IconData icon;
  final String summary;
  final String effects;
  final String codeSnippet;
}

const List<CatalogEntry> kCatalogEntries = [
  // Controls
  CatalogEntry(
    id: 'button',
    name: 'DeusNativeButton',
    category: CatalogCategory.controls,
    nativeApi: 'SwiftUI Button',
    iosMin: 'iOS 15+',
    icon: CupertinoIcons.hand_point_right_fill,
    summary:
        'Bouton iOS natif décliné en plusieurs styles (filled, bordered, tinted, plain, destructive).',
    effects: 'Animation de pression système iOS et retour haptique léger au clic.',
    codeSnippet: '''DeusNativeButton(
  label: 'Continuer',
  systemImage: 'arrow.right.circle.fill',
  style: DeusNativeButtonStyle.filled,
  onPressed: () {},
)''',
  ),
  CatalogEntry(
    id: 'switch',
    name: 'DeusNativeSwitch',
    category: CatalogCategory.controls,
    nativeApi: 'SwiftUI Toggle',
    iosMin: 'iOS 15+',
    icon: CupertinoIcons.switch_camera,
    summary: 'Interrupteur booléen natif iOS avec label et couleur tint optionnels.',
    effects: 'Glissement fluide natif et clic haptique système.',
    codeSnippet: '''DeusNativeSwitch(
  label: 'Notifications',
  value: enabled,
  onChanged: (v) => setState(() => enabled = v),
)''',
  ),
  CatalogEntry(
    id: 'checkbox',
    name: 'DeusNativeCheckbox',
    category: CatalogCategory.controls,
    nativeApi: 'SwiftUI Button + SF Symbol',
    iosMin: 'iOS 15+',
    icon: CupertinoIcons.checkmark_square_fill,
    summary:
        'Case à cocher native utilisant les SF Symbols (checkmark.square.fill / square).',
    effects: 'Retour haptique de sélection et support complet VoiceOver.',
    codeSnippet: '''DeusNativeCheckbox(
  label: 'Accepter les conditions',
  value: checked,
  onChanged: (v) => setState(() => checked = v),
)''',
  ),
  CatalogEntry(
    id: 'slider',
    name: 'DeusNativeSlider',
    category: CatalogCategory.controls,
    nativeApi: 'SwiftUI Slider',
    iosMin: 'iOS 15+',
    icon: CupertinoIcons.slider_horizontal_3,
    summary:
        'Curseur continu ou par paliers (step) synchronisé dans les deux sens avec Dart.',
    effects:
        'Haptique douce au début du glissement, cran de sélection à chaque step, impact ferme aux bornes min/max.',
    codeSnippet: '''DeusNativeSlider(
  value: value,
  min: 0,
  max: 1,
  step: 0.1,
  onEditingChanged: (dragging) {},
  onChanged: (v) => setState(() => value = v),
)''',
  ),
  CatalogEntry(
    id: 'stepper',
    name: 'DeusNativeStepper',
    category: CatalogCategory.controls,
    nativeApi: 'SwiftUI Stepper',
    iosMin: 'iOS 15+',
    icon: CupertinoIcons.plusminus,
    summary: 'Contrôle +/- natif pour incrémenter ou décrémenter une valeur.',
    effects: 'Retour haptique de sélection à chaque palier et auto-répétition native.',
    codeSnippet: '''DeusNativeStepper(
  label: 'Quantité: \$count',
  value: count,
  min: 0,
  max: 20,
  onChanged: (v) => setState(() => count = v),
)''',
  ),
  CatalogEntry(
    id: 'gauge',
    name: 'DeusNativeGauge',
    category: CatalogCategory.controls,
    nativeApi: 'SwiftUI Gauge',
    iosMin: 'iOS 16+',
    icon: CupertinoIcons.gauge,
    summary:
        'Jauge linéaire ou circulaire native (fallback ProgressView sur iOS 15).',
    effects: 'Rendu vectoriel fluide et animation de progression système.',
    codeSnippet: '''DeusNativeGauge(
  value: 0.65,
  label: 'Progression',
  currentValueLabel: '65%',
  style: DeusNativeGaugeStyle.linearCapacity,
)''',
  ),
  CatalogEntry(
    id: 'color_picker',
    name: 'DeusNativeColorPicker',
    category: CatalogCategory.controls,
    nativeApi: 'SwiftUI ColorPicker',
    iosMin: 'iOS 15+',
    icon: CupertinoIcons.eyedropper,
    summary: 'Sélecteur de couleur système iOS avec support de l’opacité.',
    effects: 'Ouvre la roue/grille/pipette native iOS dans une feuille modale.',
    codeSnippet: '''DeusNativeColorPicker(
  label: 'Couleur accent',
  color: color,
  onChanged: (c) => setState(() => color = c),
)''',
  ),
  CatalogEntry(
    id: 'symbol_group',
    name: 'DeusNativeSymbolGroup',
    category: CatalogCategory.controls,
    nativeApi: 'SwiftUI Capsule + SF Symbols',
    iosMin: 'iOS 15+',
    icon: CupertinoIcons.square_grid_2x2_fill,
    summary:
        'Groupe d’icônes SF Symbols dans une capsule native (standard ou compacte avec labels).',
    effects: 'Fond ultraThinMaterial, sélection pill et haptique au toucher.',
    codeSnippet: '''DeusNativeSymbolGroup(
  items: [
    DeusNativeSymbolGroupItem(id: 'list', systemImage: 'list.bullet'),
    DeusNativeSymbolGroupItem(id: 'grid', systemImage: 'square.grid.2x2', selected: true),
  ],
  onTap: (id) {},
)''',
  ),
  CatalogEntry(
    id: 'chips',
    name: 'DeusNativeChipGroup',
    category: CatalogCategory.controls,
    nativeApi: 'SwiftUI Liquid Glass Chips',
    iosMin: 'iOS 15+ / 26+',
    icon: CupertinoIcons.tag_fill,
    summary:
        'Chips de filtre/sélection scrollables (simple ou multi-sélection) avec SF Symbols et bouton supprimer optionnel.',
    effects: 'Liquid Glass iOS 26+, repli plein iOS 15–25 et haptique de sélection.',
    codeSnippet: '''DeusNativeChipGroup(
  selectedIds: selected,
  multiSelect: true,
  items: const [
    DeusNativeChipItem(id: 'all', label: 'Tous'),
    DeusNativeChipItem(id: 'swift', label: 'SwiftUI', systemImage: 'swift'),
    DeusNativeChipItem(id: 'fav', label: 'Favoris', systemImage: 'star.fill', deletable: true),
  ],
  onSelectionChanged: (ids) => setState(() => selected = ids),
)''',
  ),
  CatalogEntry(
    id: 'media',
    name: 'ActivityIndicator & SF Symbols',
    category: CatalogCategory.controls,
    nativeApi: 'ProgressView & .symbolEffect',
    iosMin: 'iOS 15+ / 17+',
    icon: CupertinoIcons.sparkles,
    summary: 'Indicateur circulaire natif, SF Symbol statique et symbole animé.',
    effects: 'Effet .symbolEffect(.bounce) natif sur iOS 17+.',
    codeSnippet: '''DeusNativeAnimatedSymbol(
  systemName: 'bell.badge.fill',
  effect: DeusNativeSymbolEffect.bounce,
  trigger: triggerCount,
)''',
  ),

  // Pickers
  CatalogEntry(
    id: 'segmented',
    name: 'DeusNativeSegmentedControl',
    category: CatalogCategory.pickers,
    nativeApi: 'SwiftUI Picker(.segmented)',
    iosMin: 'iOS 15+',
    icon: CupertinoIcons.rectangle_split_3x1,
    summary: 'Sélecteur segmenté natif avec labels et/ou SF Symbols.',
    effects: 'Animation de pilule glissante iOS et haptique de sélection.',
    codeSnippet: '''DeusNativeSegmentedControl(
  selectedId: selectedId,
  options: const [
    DeusNativePickerOption(id: 'swiftui', label: 'SwiftUI'),
    DeusNativePickerOption(id: 'uikit', label: 'UIKit'),
  ],
  onChanged: (id) => setState(() => selectedId = id),
)''',
  ),
  CatalogEntry(
    id: 'picker',
    name: 'DeusNativePicker',
    category: CatalogCategory.pickers,
    nativeApi: 'SwiftUI Picker',
    iosMin: 'iOS 15+',
    icon: CupertinoIcons.chevron_up_chevron_down,
    summary: 'Picker natif en mode menu déroulant, roue (wheel) ou inline.',
    effects: 'Roue inertielle avec clics haptiques système ou menu Liquid Glass.',
    codeSnippet: '''DeusNativePicker(
  label: 'Langue',
  selectedId: lang,
  style: DeusNativePickerStyle.wheel,
  options: const [
    DeusNativePickerOption(id: 'fr', label: 'Français'),
    DeusNativePickerOption(id: 'en', label: 'English'),
  ],
  onChanged: (id) => setState(() => lang = id),
)''',
  ),
  CatalogEntry(
    id: 'date_picker',
    name: 'DeusNativeDatePicker',
    category: CatalogCategory.pickers,
    nativeApi: 'SwiftUI DatePicker',
    iosMin: 'iOS 15+',
    icon: CupertinoIcons.calendar,
    summary:
        'Sélecteur de date/heure en style compact, wheel ou graphical (calendrier complet).',
    effects: 'Calendrier natif interactif et sérialisation UTC sans décalage.',
    codeSnippet: '''DeusNativeDatePicker(
  label: 'Rendez-vous',
  selectedDate: date,
  style: DeusNativeDatePickerStyle.graphical,
  onChanged: (d) => setState(() => date = d),
)''',
  ),
  CatalogEntry(
    id: 'multi_date_picker',
    name: 'DeusNativeMultiDatePicker',
    category: CatalogCategory.pickers,
    nativeApi: 'SwiftUI MultiDatePicker',
    iosMin: 'iOS 16+',
    icon: CupertinoIcons.calendar_badge_plus,
    summary: 'Sélection multiple de jours dans un calendrier iOS natif.',
    effects: 'Dates sérialisées en yyyy-MM-dd local pour éviter tout bug de fuseau.',
    codeSnippet: '''DeusNativeMultiDatePicker(
  selectedDates: dates,
  onChanged: (list) => setState(() => dates = list),
)''',
  ),
  CatalogEntry(
    id: 'text_inputs',
    name: 'DeusNativeTextField & TextEditor',
    category: CatalogCategory.pickers,
    nativeApi: 'SwiftUI TextField / TextEditor',
    iosMin: 'iOS 15+',
    icon: CupertinoIcons.textbox,
    summary: 'Champs de saisie simple ligne et multiligne natifs iOS.',
    effects: 'Clavier natif, Dictée, autocorrection et commandes focus()/unfocus().',
    codeSnippet: '''DeusNativeTextField(
  text: name,
  placeholder: 'Votre nom',
  onChanged: (v) => setState(() => name = v),
)''',
  ),
  CatalogEntry(
    id: 'ai_composer',
    name: 'DeusNativeAIComposer',
    category: CatalogCategory.pickers,
    nativeApi: 'SwiftUI Liquid Glass Composer',
    iosMin: 'iOS 15+ / 26+',
    icon: CupertinoIcons.sparkles,
    summary:
        'Zone de saisie façon assistant IA avec bouton +, mode (Adaptatif), micro, bouton d’envoi et bandeau Pro optionnel au-dessus.',
    effects: 'Liquid Glass iOS 26+, animation spring du bandeau Pro et retours haptiques.',
    codeSnippet: '''DeusNativeAIComposer(
  placeholder: 'Posez votre question...',
  modeLabel: 'Adaptatif',
  showUpgradeBanner: true,
  bannerTitle: 'Poursuivez la conversation',
  bannerActionLabel: 'Découvrir Pro',
  onBannerAction: () {},
  onSend: (text) {},
)''',
  ),
  CatalogEntry(
    id: 'input_variants',
    name: 'DeusNativeInput (Variantes)',
    category: CatalogCategory.pickers,
    nativeApi: 'SwiftUI Liquid Glass Inputs',
    iosMin: 'iOS 15+ / 26+',
    icon: CupertinoIcons.pencil_ellipsis_rectangle,
    summary:
        'Composant d’entrée autonome en 5 variantes : pill (44pt), search (avec clear), textField, textArea multiligne et password (œil).',
    effects: 'Liquid Glass iOS 26+, repli plein iOS 15–25 et haptiques natives.',
    codeSnippet: '''DeusNativeInput(
  value: text,
  variant: DeusNativeInputVariant.pill,
  placeholder: 'Écrire un message...',
  trailingSystemImage: 'arrow.up.circle.fill',
  onChanged: (v) => setState(() => text = v),
  onSubmitted: (v) {},
)''',
  ),

  // Scroll & Nav
  CatalogEntry(
    id: 'scroll_nav',
    name: 'DeusNativeScrollNavigationView',
    category: CatalogCategory.navigation,
    nativeApi: 'NavigationStack + .searchable',
    iosMin: 'iOS 16+ / 26+',
    icon: CupertinoIcons.search,
    summary:
        'Écran natif avec Large Title qui se replie au scroll, recherche .searchable et Scroll Edge Effect.',
    effects: 'Flou progressif haut/bas (.scrollEdgeEffectStyle soft/hard/auto).',
    codeSnippet: '''DeusNativeScrollNavigationView(
  title: 'Discover',
  scrollEdgeStyle: DeusNativeScrollEdgeStyle.soft,
  items: items,
  onItemTap: (id) {},
)''',
  ),
  CatalogEntry(
    id: 'sidebar',
    name: 'DeusNativeSidebar',
    category: CatalogCategory.navigation,
    nativeApi: 'SwiftUI List(.sidebar)',
    iosMin: 'iOS 15+ / 26+',
    icon: CupertinoIcons.sidebar_left,
    summary:
        'Sidebar native SwiftUI pour iPad / tablette avec sections groupées, SF Symbols, badges et recherche intégrée.',
    effects: 'Chrome Liquid Glass iOS 26+, repli matériel iOS 15–25 et haptique de sélection.',
    codeSnippet: '''DeusNativeSidebar(
  title: 'Workspace',
  selectedId: selected,
  showSearch: true,
  items: const [
    DeusNativeSidebarItem(id: 'home', title: 'Accueil', systemImage: 'house.fill'),
    DeusNativeSidebarItem(id: 'inbox', title: 'Boîte', systemImage: 'tray.fill', badge: '4', section: 'Favoris'),
  ],
  onSelected: (id) => setState(() => selected = id),
)''',
  ),
  CatalogEntry(
    id: 'tab_bar_styles',
    name: 'DeusNativeTabBar Styles',
    category: CatalogCategory.navigation,
    nativeApi: 'UITabBar / .glassEffect',
    iosMin: 'iOS 15+ / 26+',
    icon: CupertinoIcons.square_stack_3d_up_fill,
    summary:
        'Barre d’onglets native en 3 styles : Standard, bouton Search détaché ou mini-player accessoire.',
    effects: 'Effet Liquid Glass interactif (.glassEffect) et haptique de sélection.',
    codeSnippet: '''DeusNativeTabBar(
  style: DeusNativeTabBarStyle.withSearchButton,
  selectedIndex: tabIndex,
  items: items,
  onSearchTap: () {},
  onSelected: (index, id) {},
)''',
  ),

  // Menus & Lists
  CatalogEntry(
    id: 'popup_menu',
    name: 'DeusNativePopupMenu',
    category: CatalogCategory.menusLists,
    nativeApi: 'SwiftUI Menu',
    iosMin: 'iOS 15+',
    icon: CupertinoIcons.ellipsis_circle_fill,
    summary: 'Menu déroulant natif avec support des sous-menus imbriqués récursifs.',
    effects: 'Animation d’ouverture élastique native et flou d’arrière-plan iOS.',
    codeSnippet: '''DeusNativePopupMenu(
  label: 'Options',
  items: [
    DeusNativeMenuItem(
      id: 'export',
      title: 'Export As...',
      children: [
        DeusNativeMenuItem(id: 'pdf', title: 'PDF'),
      ],
    ),
  ],
  onSelected: (id) {},
)''',
  ),
  CatalogEntry(
    id: 'context_menu',
    name: 'DeusNativeContextMenu',
    category: CatalogCategory.menusLists,
    nativeApi: 'SwiftUI .contextMenu',
    iosMin: 'iOS 15+',
    icon: CupertinoIcons.hand_draw_fill,
    summary: 'Menu contextuel natif sur appui long avec sous-menus imbriqués.',
    effects: 'Aperçu zoomé avec flou système et impact haptique à l’ouverture.',
    codeSnippet: '''DeusNativeContextMenu(
  label: 'Appui long ici',
  items: menuItems,
  onSelected: (id) {},
)''',
  ),
  CatalogEntry(
    id: 'list_card',
    name: 'DeusNativeList & DeusNativeCard',
    category: CatalogCategory.menusLists,
    nativeApi: 'SwiftUI List / .regularMaterial',
    iosMin: 'iOS 15+',
    icon: CupertinoIcons.list_bullet,
    summary: 'Liste groupée native iOS et carte matériau (.regularMaterial).',
    effects: 'Surbrillance native au clic et coins continus Squircle.',
    codeSnippet: '''DeusNativeList(
  sectionTitle: 'Settings',
  items: items,
  onTap: (id) {},
)''',
  ),
  CatalogEntry(
    id: 'nav_stack',
    name: 'DeusNativeNavigationStack',
    category: CatalogCategory.menusLists,
    nativeApi: 'SwiftUI NavigationStack',
    iosMin: 'iOS 16+ (15 fallback)',
    icon: CupertinoIcons.arrow_right_square_fill,
    summary: 'Flux maître-détail natif autonome intégré dans un écran Flutter.',
    effects: 'Transition push/pop native et swipe-back iOS.',
    codeSnippet: '''DeusNativeNavigationStack(
  title: 'Explore',
  items: items,
  onSelect: (id) {},
)''',
  ),

  // Modals
  CatalogEntry(
    id: 'alert',
    name: 'DeusNativeAlertDialog',
    category: CatalogCategory.modals,
    nativeApi: 'UIAlertController(.alert)',
    iosMin: 'iOS 15+',
    icon: CupertinoIcons.exclamationmark_bubble_fill,
    summary: 'Alerte native synchronisée automatiquement avec le mode Dark / Light.',
    effects: 'Apparition native et flou système.',
    codeSnippet: '''final id = await DeusNativeAlertDialog.show(
  context,
  title: 'Supprimer ?',
  message: 'Action irréversible.',
  actions: const [
    DeusNativeMenuItem(id: 'cancel', title: 'Annuler', role: DeusNativeActionStyle.cancel),
    DeusNativeMenuItem(id: 'delete', title: 'Supprimer', role: DeusNativeActionStyle.destructive),
  ],
);''',
  ),
  CatalogEntry(
    id: 'action_sheet',
    name: 'DeusNativeActionSheet',
    category: CatalogCategory.modals,
    nativeApi: 'UIAlertController(.actionSheet)',
    iosMin: 'iOS 15+',
    icon: CupertinoIcons.rectangle_stack_fill,
    summary: 'Feuille d’actions native synchronisée avec le mode Dark / Light.',
    effects: 'Présentation par le bas et ancre popover sur iPad.',
    codeSnippet: '''final id = await DeusNativeActionSheet.show(
  context,
  title: 'Exporter',
  actions: const [
    DeusNativeMenuItem(id: 'pdf', title: 'PDF'),
    DeusNativeMenuItem(id: 'cancel', title: 'Annuler', role: DeusNativeActionStyle.cancel),
  ],
);''',
  ),
  CatalogEntry(
    id: 'sheet',
    name: 'DeusNativeSheet & PageSheet',
    category: CatalogCategory.modals,
    nativeApi: 'UISheetPresentationController / CupertinoSheetRoute',
    iosMin: 'iOS 15+',
    icon: CupertinoIcons.arrow_up_square_fill,
    summary:
        'Feuille modale native avec detents ET transition de page empilée (la page derrière se réduit avec coins arrondis).',
    effects: 'Swipe-to-dismiss interactif, empilement multi-feuilles et mode Dark / Light.',
    codeSnippet: '''await DeusNativePageSheet.push(
  context,
  builder: (_) => const MaPageDetail(),
);''',
  ),
  CatalogEntry(
    id: 'toast',
    name: 'DeusNativeToast',
    category: CatalogCategory.modals,
    nativeApi: 'SwiftUI .glassEffect Capsule',
    iosMin: 'iOS 15+ / 26+',
    icon: CupertinoIcons.chat_bubble_fill,
    summary:
        'Snackbar / toast flottant Liquid Glass avec icône, message, action optionnelle et fermeture par glissement vers le bas.',
    effects: 'Liquid Glass iOS 26+, apparition en ressort, haptique léger et auto-fermeture.',
    codeSnippet: '''DeusNativeToast.show(
  context,
  message: 'Aliment enregistré',
  style: DeusNativeToastStyle.success,
  actionLabel: 'Annuler',
  onAction: () {},
);''',
  ),
  CatalogEntry(
    id: 'popover',
    name: 'DeusNativePopover',
    category: CatalogCategory.modals,
    nativeApi: 'UIModalPresentationStyle.popover',
    iosMin: 'iOS 15+',
    icon: CupertinoIcons.chat_bubble_text_fill,
    summary: 'Vrai popover ancré à un bouton (y compris sur iPhone) en Dark / Light.',
    effects: 'Flèche orientée dynamiquement et fermeture au toucher extérieur.',
    codeSnippet: '''await DeusNativePopover.show(
  context,
  title: 'Actions rapides',
  sourceRect: rect,
  actions: const [
    DeusNativeMenuItem(id: 'pin', title: 'Épingler', systemImage: 'pin'),
  ],
);''',
  ),
];
