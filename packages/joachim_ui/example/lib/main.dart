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
          JoTabBarItem(value: 0, label: 'Accueil', icon: JoachimIcons.home),
          JoTabBarItem(value: 1, label: 'Chercher', icon: JoachimIcons.search),
          JoTabBarItem(value: 2, label: 'Alertes', icon: JoachimIcons.bell, badge: true),
          JoTabBarItem(value: 3, label: 'Profil', icon: JoachimIcons.user),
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
                        JoButton.primary(label: 'Créer un projet', icon: JoachimIcons.plus, onPressed: () {}),
                        JoButton(label: 'Importer', onPressed: () {}),
                        JoButton(label: 'Annuler', variant: JoButtonVariant.ghost, onPressed: () {}),
                        JoButton(label: 'Supprimer', variant: JoButtonVariant.danger, onPressed: _confirmDelete),
                        const JoButton(label: 'Envoi…', loading: true, onPressed: null),
                        const JoButton(label: 'Désactivé', onPressed: null),
                      ],
                    ),
                    const SizedBox(height: JoachimSpace.s3),
                    Wrap(spacing: JoachimSpace.s2, children: [
                      JoIconButton(icon: JoachimIcons.settings, semanticLabel: 'Réglages', onPressed: () {}),
                      JoIconButton(
                          icon: JoachimIcons.bell,
                          semanticLabel: 'Notifications',
                          variant: JoIconButtonVariant.tonal,
                          badge: true,
                          onPressed: () {}),
                      JoIconButton(
                          icon: JoachimIcons.plus,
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
                    const JoTextField(label: 'Nom du projet', placeholder: 'Mon super projet', icon: JoachimIcons.terminal),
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
                    JoListItem(title: 'Profil', subtitle: 'Nom, photo, e-mail', icon: JoachimIcons.user, onTap: () {}),
                    JoListItem(title: 'Notifications', icon: JoachimIcons.bell, trailing: 'Activées', onTap: () {}),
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
                  _Section('États vides et dialogues', [
                    Container(
                      decoration: BoxDecoration(color: jo.surface1, borderRadius: JoachimShapes.bubble),
                      child: JoEmptyState(
                        title: 'Rien ici pour l’instant',
                        message: 'Crée ton premier projet, Joachim s’occupe du reste.',
                        actionLabel: 'Créer un projet',
                        actionIcon: JoachimIcons.plus,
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
          JoListItem(title: 'Copier le lien', icon: JoachimIcons.send, onTap: () => Navigator.pop(ctx)),
          JoListItem(title: 'Inviter par e-mail', icon: JoachimIcons.user, onTap: () => Navigator.pop(ctx)),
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
