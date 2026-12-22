import 'package:material_ui/material_ui.dart';
import 'package:joachim_ui/joachim_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await JoachimMascot.precacheAll();
  runApp(const GalleryApp());
}

class GalleryApp extends StatefulWidget {
  const GalleryApp({super.key, this.initialMode = ThemeMode.dark});

  final ThemeMode initialMode;

  @override
  State<GalleryApp> createState() => _GalleryAppState();
}

class _GalleryAppState extends State<GalleryApp> {
  late ThemeMode _mode = widget.initialMode;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Joachim',
      debugShowCheckedModeBanner: false,
      theme: JoachimTheme.light(),
      darkTheme: JoachimTheme.dark(),
      themeMode: _mode,
      // French gallery: French default labels (screen readers, tooltips).
      locale: const Locale('fr'),
      supportedLocales: JoachimLocalizations.supportedLocales,
      localizationsDelegates: const [...GlobalMaterialLocalizations.delegates, JoachimLocalizations.delegate],
      home: GalleryPage(
        mode: _mode,
        onMode: (m) => setState(() => _mode = m),
      ),
    );
  }
}

class GalleryPage extends StatefulWidget {
  const GalleryPage({super.key, required this.mode, required this.onMode});

  final ThemeMode mode;
  final ValueChanged<ThemeMode> onMode;

  @override
  State<GalleryPage> createState() => _GalleryPageState();
}

class _GalleryPageState extends State<GalleryPage> {
  int _tab = 0;
  String _filter = 'tous';
  String _period = 'semaine';
  bool _notif = true;
  bool _terms = false;
  final Set<String> _chips = {'Récents'};
  JoachimMascotState _state = JoachimMascotState.welcome;
  double _volume = .6;

  @override
  Widget build(BuildContext context) {
    final jo = context.jo;
    return Scaffold(
      appBar: JoTopBar(
        title: 'Joachim',
        actions: [
          JoSegmentedControl<ThemeMode>(
            semanticLabel: 'Thème',
            segments: const [
              JoSegment(value: ThemeMode.dark, label: 'Sombre'),
              JoSegment(value: ThemeMode.light, label: 'Clair'),
            ],
            value: widget.mode == ThemeMode.light ? ThemeMode.light : ThemeMode.dark,
            onChanged: widget.onMode,
          ),
        ],
      ),
      bottomNavigationBar: JoTabBar<int>(
        items: const [
          JoTabBarItem(value: 0, label: 'Accueil', icon: JoIcon(JoachimIcons.home)),
          JoTabBarItem(value: 1, label: 'Chercher', icon: JoIcon(JoachimIcons.search)),
          JoTabBarItem(value: 2, label: 'Alertes', icon: JoIcon(JoachimIcons.bell), badge: true),
          JoTabBarItem(value: 3, label: 'Profil', icon: JoIcon(JoachimIcons.user)),
        ],
        value: _tab,
        onChanged: (v) => setState(() => _tab = v),
      ),
      body: ListView(
        padding: const EdgeInsets.all(JoachimSpace.s4),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Section('Mascotte', [
                    Center(
                      child: JoachimMascotBubble(
                        state: _state,
                        title: 'Salut, moi c’est Joachim',
                        message: 'Choisis un état : je change de pose.',
                        live: true,
                      ),
                    ),
                    const SizedBox(height: JoachimSpace.s3),
                    Wrap(
                      spacing: JoachimSpace.s2,
                      runSpacing: JoachimSpace.s2,
                      children: [
                        for (final s in JoachimMascotState.values)
                          JoChip(label: s.name, selected: s == _state, onTap: () => setState(() => _state = s)),
                      ],
                    ),
                    const SizedBox(height: JoachimSpace.s4),
                    Wrap(
                      spacing: JoachimSpace.s3,
                      runSpacing: JoachimSpace.s3,
                      children: [
                        for (final p in JoachimPose.values)
                          Container(
                            padding: const EdgeInsets.all(JoachimSpace.s2),
                            decoration: BoxDecoration(color: jo.surface1, borderRadius: JoachimShapes.bubble),
                            child: Column(children: [
                              JoachimMascot(pose: p, size: 72, animate: false),
                              Text(p.name, style: JoachimTypeScale.mono.copyWith(fontSize: 12, color: jo.inkMuted)),
                            ]),
                          ),
                      ],
                    ),
                  ]),
                  _Section('Typographie', [
                    Text('Salut, moi c’est Joachim', style: Theme.of(context).textTheme.displayMedium),
                    Text('Tes projets', style: Theme.of(context).textTheme.headlineLarge),
                    Text('Joachim garde un œil sur tes fichiers.', style: Theme.of(context).textTheme.bodyLarge),
                    Text('> deploy --prod', style: JoachimTypeScale.mono.copyWith(color: jo.ink)),
                    Text('ÉTAPE 2 / 3', style: JoachimTypeScale.eyebrow.copyWith(color: jo.amberText)),
                  ]),
                  _Section('Actions', [
                    Wrap(
                      spacing: JoachimSpace.s2,
                      runSpacing: JoachimSpace.s2,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        JoButton.primary(label: 'Créer un projet', icon: const JoIcon(JoachimIcons.plus), onPressed: () {}),
                        JoButton(label: 'Importer', onPressed: () {}),
                        JoButton(label: 'Annuler', variant: JoButtonVariant.ghost, onPressed: () {}),
                        JoButton(label: 'Supprimer', variant: JoButtonVariant.danger, onPressed: _confirmDelete),
                        const JoButton(label: 'Envoi…', loading: true, onPressed: null),
                        const JoButton(label: 'Désactivé', onPressed: null),
                      ],
                    ),
                    const SizedBox(height: JoachimSpace.s3),
                    Wrap(spacing: JoachimSpace.s2, children: [
                      JoIconButton(icon: const JoIcon(JoachimIcons.settings), semanticLabel: 'Réglages', onPressed: () {}),
                      JoIconButton(
                          icon: const JoIcon(JoachimIcons.bell),
                          semanticLabel: 'Notifications',
                          variant: JoIconButtonVariant.tonal,
                          badge: true,
                          onPressed: () {}),
                      JoIconButton(
                          icon: const JoIcon(JoachimIcons.plus),
                          semanticLabel: 'Nouveau',
                          variant: JoIconButtonVariant.primary,
                          large: true,
                          onPressed: () {}),
                    ]),
                    const SizedBox(height: JoachimSpace.s3),
                    Wrap(spacing: JoachimSpace.s2, runSpacing: JoachimSpace.s2, children: [
                      for (final c in ['Récents', 'Favoris', 'Partagés'])
                        JoChip(
                          label: c,
                          selected: _chips.contains(c),
                          onTap: () => setState(() => _chips.contains(c) ? _chips.remove(c) : _chips.add(c)),
                        ),
                    ]),
                  ]),
                  _Section('Saisie', [
                    const JoPromptInput(placeholder: 'Rechercher ou taper une commande', shortcut: '⌘K'),
                    const SizedBox(height: JoachimSpace.s4),
                    const JoTextField(label: 'Nom du projet', placeholder: 'Mon super projet', icon: JoIcon(JoachimIcons.terminal)),
                    const SizedBox(height: JoachimSpace.s4),
                    const JoTextField(
                      label: 'E-mail',
                      placeholder: 'toi@exemple.fr',
                      error: 'Adresse incomplète. Ajoute le domaine après le @.',
                    ),
                    const SizedBox(height: JoachimSpace.s4),
                    const JoTextField(label: 'Surnom', optional: true, hint: 'Visible par ton équipe.'),
                    const SizedBox(height: JoachimSpace.s3),
                    JoSwitch(
                      value: _notif,
                      label: 'Notifications',
                      description: 'Joachim te prévient quand c’est prêt.',
                      onChanged: (v) => setState(() => _notif = v),
                    ),
                    JoCheckbox(
                      value: _terms,
                      label: 'J’accepte les conditions',
                      onChanged: (v) => setState(() => _terms = v),
                    ),
                    const SizedBox(height: JoachimSpace.s2),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: JoSegmentedControl<String>(
                        segments: const [
                          JoSegment(value: 'jour', label: 'Jour'),
                          JoSegment(value: 'semaine', label: 'Semaine'),
                          JoSegment(value: 'mois', label: 'Mois'),
                        ],
                        value: _period,
                        onChanged: (v) => setState(() => _period = v),
                      ),
                    ),
                  ]),
                  _Section('Retours', [
                    const Wrap(spacing: JoachimSpace.s2, runSpacing: JoachimSpace.s2, children: [
                      JoBadge('Brouillon'),
                      JoBadge('En ligne', tone: JoTone.success, dot: true),
                      JoBadge('Nouveau', tone: JoTone.warning),
                      JoBadge('Échec', tone: JoTone.danger),
                      JoBadge('Bêta', tone: JoTone.info),
                    ]),
                    const SizedBox(height: JoachimSpace.s4),
                    const JoBanner(
                      tone: JoTone.info,
                      title: 'Mise à jour disponible',
                      message: 'La version 2.4 apporte le mode hors ligne.',
                    ),
                    const SizedBox(height: JoachimSpace.s2),
                    JoBanner(
                      tone: JoTone.danger,
                      title: 'Envoi impossible',
                      message: 'Vérifie ta connexion et réessaie.',
                      actionLabel: 'Réessayer',
                      onAction: () {},
                    ),
                    const SizedBox(height: JoachimSpace.s4),
                    const JoTailProgress(value: 0.64, label: 'Synchronisation'),
                    const SizedBox(height: JoachimSpace.s4),
                    const JoTailProgress(label: 'Préparation'),
                    const SizedBox(height: JoachimSpace.s4),
                    const Row(children: [
                      JoSkeleton(width: 44, height: 44, round: true),
                      SizedBox(width: JoachimSpace.s3),
                      Expanded(
                        child: Column(children: [
                          JoSkeleton(),
                          SizedBox(height: JoachimSpace.s2),
                          JoSkeleton(width: 160),
                        ]),
                      ),
                    ]),
                    const SizedBox(height: JoachimSpace.s4),
                    Wrap(spacing: JoachimSpace.s2, runSpacing: JoachimSpace.s2, children: [
                      JoButton(
                        label: 'Afficher un toast',
                        onPressed: () => showJoToast(
                          context,
                          title: 'Projet créé.',
                          message: 'Tu peux l’ouvrir maintenant.',
                          tone: JoTone.success,
                          actionLabel: 'Ouvrir',
                          onAction: () {},
                        ),
                      ),
                      JoButton(label: 'Ouvrir une feuille', onPressed: _openSheet),
                    ]),
                    const SizedBox(height: JoachimSpace.s3),
                    const JoToast(title: 'Message envoyé.', message: 'Joachim s’occupe du reste.'),
                  ]),
                  _Section('Conteneurs', [
                    JoTabs<String>(
                      tabs: const [
                        JoTab(value: 'tous', label: 'Tous', count: 12),
                        JoTab(value: 'actifs', label: 'Actifs', count: 4),
                        JoTab(value: 'archives', label: 'Archivés'),
                      ],
                      value: _filter,
                      onChanged: (v) => setState(() => _filter = v),
                    ),
                    const SizedBox(height: JoachimSpace.s4),
                    LayoutBuilder(builder: (context, c) {
                      final w = c.maxWidth > 560 ? (c.maxWidth - JoachimSpace.s4) / 2 : c.maxWidth;
                      return Wrap(spacing: JoachimSpace.s4, runSpacing: JoachimSpace.s4, children: [
                        SizedBox(
                          width: w,
                          child: JoCard(
                            eyebrow: 'Étape 2 / 3',
                            title: 'Synchronisation',
                            footer: JoButton(label: 'Voir le détail', size: JoButtonSize.sm, onPressed: () {}),
                            onTap: () {},
                            child: const Text('Joachim garde un œil sur tes fichiers.'),
                          ),
                        ),
                        SizedBox(
                          width: w,
                          child: const JoCard(
                            amber: true,
                            eyebrow: 'Pro',
                            title: 'Passe à la vitesse supérieure',
                            child: Text('Projets illimités et historique complet.'),
                          ),
                        ),
                      ]);
                    }),
                    const SizedBox(height: JoachimSpace.s4),
                    JoListItem(title: 'Profil', subtitle: 'Nom, photo, e-mail', icon: const JoIcon(JoachimIcons.user), onTap: () {}),
                    JoListItem(title: 'Notifications', icon: const JoIcon(JoachimIcons.bell), trailing: 'Activées', onTap: () {}),
                    const JoListItem(
                      title: 'Joachim Da Silva',
                      subtitle: 'En ligne',
                      leading: JoAvatar(name: 'Joachim Da Silva', presence: JoPresence.online),
                    ),
                    const SizedBox(height: JoachimSpace.s3),
                    const Wrap(spacing: JoachimSpace.s3, crossAxisAlignment: WrapCrossAlignment.center, children: [
                      JoAvatar(name: 'Ana Lopes', size: JoAvatarSize.sm),
                      JoAvatar(name: 'Ben Moreau', presence: JoPresence.busy),
                      JoAvatar(name: 'Chloé', size: JoAvatarSize.lg, presence: JoPresence.offline),
                    ]),
                  ]),
                  _Section('Nouveautés 0.2', [
                    Wrap(
                      spacing: JoachimSpace.s2,
                      runSpacing: JoachimSpace.s2,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        for (final i in [
                          JoachimIcons.redo, JoachimIcons.save, JoachimIcons.folder, JoachimIcons.lock,
                          JoachimIcons.share, JoachimIcons.trash, JoachimIcons.copy, JoachimIcons.branch,
                        ])
                          JoIcon(i, color: jo.inkMuted),
                        JoIconButton(
                            icon: const JoIcon(JoachimIcons.bell), semanticLabel: 'Alertes', count: 12, onPressed: () {}),
                        JoButton(label: 'Icône Material', icon: const Icon(Icons.cloud_upload), onPressed: () {}),
                        JoMenuButton<String>(
                          onSelected: (v) => showJoToast(context, title: 'Menu : $v'),
                          items: const [
                            JoMenuItem(value: 'copier', label: 'Copier', icon: JoIcon(JoachimIcons.copy), shortcut: '⌘C'),
                            JoMenuItem(value: 'renommer', label: 'Renommer', icon: JoIcon(JoachimIcons.edit)),
                            JoMenuDivider(),
                            JoMenuItem(value: 'supprimer', label: 'Supprimer', icon: JoIcon(JoachimIcons.trash), destructive: true),
                          ],
                        ),
                        JoButton(
                          label: 'Fichier non enregistré',
                          variant: JoButtonVariant.secondary,
                          onPressed: () async {
                            final r = await showJoChoiceDialog<String>(
                              context,
                              title: 'Enregistrer main.dart ?',
                              message: 'Tes modifications seront perdues si tu ne les enregistres pas.',
                              actions: const [
                                JoDialogAction(label: 'Annuler', value: 'annuler', variant: JoButtonVariant.ghost),
                                JoDialogAction(label: 'Abandonner', value: 'abandonner', variant: JoButtonVariant.danger),
                                JoDialogAction(label: 'Enregistrer', value: 'enregistrer', variant: JoButtonVariant.primary),
                              ],
                            );
                            if (r != null && context.mounted) showJoToast(context, title: 'Choix : $r');
                          },
                        ),
                      ],
                    ),
                    const JoTextField(
                      label: 'Message de commit',
                      placeholder: 'feat: ajoute le mode sombre',
                      maxLines: null,
                      minLines: 3,
                    ),
                    const JoTextField(label: 'Jeton d’accès', obscureText: true, obscureToggle: true, icon: JoIcon(JoachimIcons.lock)),
                    JoSlider(value: _volume, label: 'Volume', valueLabel: (v) => '${(v * 100).round()} %', onChanged: (v) => setState(() => _volume = v)),
                    const JoLinearProgress(value: .62, semanticLabel: 'Téléversement'),
                    JoListItem(title: 'Synchronisation (indisponible)', icon: const JoIcon(JoachimIcons.refresh), enabled: false, onTap: () {}),
                    JoListItem(title: 'Supprimer le dépôt', icon: const JoIcon(JoachimIcons.trash), destructive: true, onTap: () {}),
                    const JoCard(title: 'Zone dangereuse', destructive: true, child: Text('Ces actions sont irréversibles.')),
                  ]),
                  _Section('États vides et dialogues', [
                    Container(
                      decoration: BoxDecoration(color: jo.surface1, borderRadius: JoachimShapes.bubble),
                      child: JoEmptyState(
                        title: 'Rien ici pour l’instant',
                        message: 'Crée ton premier projet, Joachim s’occupe du reste.',
                        actionLabel: 'Créer un projet',
                        actionIcon: const JoIcon(JoachimIcons.plus),
                        onAction: () {},
                        secondaryLabel: 'Importer',
                        onSecondary: () {},
                      ),
                    ),
                    const SizedBox(height: JoachimSpace.s10 + JoachimSpace.s4),
                    Center(
                      child: JoDialog(
                        title: 'Tout est prêt',
                        message: 'Ton espace est configuré. On commence ?',
                        pose: JoachimPose.fete,
                        cancelLabel: 'Plus tard',
                        confirmLabel: 'Commencer',
                        onCancel: () {},
                        onConfirm: () {},
                      ),
                    ),
                  ]),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete() async {
    final ok = await showJoDialog(
      context,
      title: 'Supprimer le projet ?',
      message: 'Les 12 fichiers seront supprimés définitivement.',
      pose: JoachimPose.surpris,
      danger: true,
      cancelLabel: 'Garder le projet',
      confirmLabel: 'Supprimer le projet',
    );
    if (!mounted || ok != true) return;
    showJoToast(context,
        title: 'Projet supprimé.', tone: JoTone.neutral, pose: JoachimPose.content, actionLabel: 'Annuler', onAction: () {});
  }

  void _openSheet() {
    showJoBottomSheet<void>(
      context,
      title: 'Partager le projet',
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          JoListItem(title: 'Copier le lien', icon: const JoIcon(JoachimIcons.send), onTap: () => Navigator.pop(ctx)),
          JoListItem(title: 'Inviter par e-mail', icon: const JoIcon(JoachimIcons.user), onTap: () => Navigator.pop(ctx)),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.title, this.children);

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final jo = context.jo;
    return Padding(
      padding: const EdgeInsets.only(bottom: JoachimSpace.s10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title.toUpperCase(), style: JoachimTypeScale.eyebrow.copyWith(color: jo.amberText)),
          const SizedBox(height: JoachimSpace.s4),
          ...children,
        ],
      ),
    );
  }
}
