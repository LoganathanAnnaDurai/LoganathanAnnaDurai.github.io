import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:url_launcher/url_launcher.dart';

import 'app_theme.dart';
import 'experience.dart';
import 'widgets/atmosphere.dart';
import 'widgets/reveal.dart';

class PortfolioPage extends StatefulWidget {
  const PortfolioPage({
    super.key,
    required this.dark,
    required this.onToggleTheme,
  });

  final bool dark;
  final VoidCallback onToggleTheme;

  @override
  State<PortfolioPage> createState() => _PortfolioPageState();
}

class _PortfolioPageState extends State<PortfolioPage> {
  final _scroll = ScrollController();
  final _home = GlobalKey();
  final _about = GlobalKey();
  final _skills = GlobalKey();
  final _projects = GlobalKey();
  final _experience = GlobalKey();
  final _contact = GlobalKey();
  String _active = 'Home';
  bool _menuOpen = false;
  Timer? _dayTimer;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_syncActive);
    _scheduleDayTick();
  }

  void _scheduleDayTick() {
    _dayTimer?.cancel();
    _dayTimer = Timer(ExperienceClock.untilNextDay(), () {
      if (!mounted) return;
      setState(() {});
      _scheduleDayTick();
    });
  }

  @override
  void dispose() {
    _dayTimer?.cancel();
    _scroll.removeListener(_syncActive);
    _scroll.dispose();
    super.dispose();
  }

  void _syncActive() {
    final sections = <(String, GlobalKey)>[
      ('Home', _home),
      ('About', _about),
      ('Skills', _skills),
      ('Projects', _projects),
      ('Experience', _experience),
      ('Contact', _contact),
    ];
    String current = 'Home';
    for (final section in sections) {
      final ctx = section.$2.currentContext;
      if (ctx == null) continue;
      final box = ctx.findRenderObject() as RenderBox?;
      if (box == null || !box.hasSize) continue;
      if (box.localToGlobal(Offset.zero).dy <= 120) {
        current = section.$1;
      }
    }
    if (current != _active) {
      setState(() => _active = current);
    }
  }

  Future<void> _go(GlobalKey key) async {
    setState(() => _menuOpen = false);
    final target = key.currentContext;
    if (target == null) return;
    await Scrollable.ensureVisible(
      target,
      duration: const Duration(milliseconds: 720),
      curve: Curves.easeOutCubic,
      alignment: 0.04,
    );
  }

  Future<void> _open(String url) async {
    final uri = Uri.parse(url);
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> _downloadResume() async {
    final uri = Uri.base.resolve('assets/assets/Loganathan_A_Resume.pdf');
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 980;
    final palette = Palette.of(context);

    return Scaffold(
      backgroundColor: palette.bg,
      body: Stack(
        children: [
          const Positioned.fill(child: Atmosphere()),
          Column(
            children: [
              _NavBar(
                wide: wide,
                dark: widget.dark,
                active: _active,
                menuOpen: _menuOpen,
                onToggleMenu: () => setState(() => _menuOpen = !_menuOpen),
                onToggleTheme: widget.onToggleTheme,
                onHome: () => _go(_home),
                onAbout: () => _go(_about),
                onSkills: () => _go(_skills),
                onProjects: () => _go(_projects),
                onExperience: () => _go(_experience),
                onContact: () => _go(_contact),
              ),
              Expanded(
                child: SingleChildScrollView(
                  controller: _scroll,
                  child: Column(
                    children: [
                      _section(
                        key: _home,
                        wide: wide,
                        top: wide ? 28 : 18,
                        child: _Hero(
                          wide: wide,
                          onResume: _downloadResume,
                          onContact: () => _go(_contact),
                        ),
                      ),
                      _section(
                        key: _about,
                        wide: wide,
                        child: Reveal(
                          controller: _scroll,
                          child: _About(wide: wide),
                        ),
                      ),
                      _section(
                        key: _skills,
                        wide: wide,
                        child: Reveal(
                          controller: _scroll,
                          delay: const Duration(milliseconds: 60),
                          child: const _Skills(),
                        ),
                      ),
                      _section(
                        key: _projects,
                        wide: wide,
                        child: Reveal(
                          controller: _scroll,
                          delay: const Duration(milliseconds: 60),
                          child: _Projects(wide: wide),
                        ),
                      ),
                      _section(
                        key: _experience,
                        wide: wide,
                        child: Reveal(
                          controller: _scroll,
                          delay: const Duration(milliseconds: 60),
                          child: const _Experience(),
                        ),
                      ),
                      _section(
                        key: _contact,
                        wide: wide,
                        child: Reveal(
                          controller: _scroll,
                          delay: const Duration(milliseconds: 60),
                          child: _Contact(onOpen: _open),
                        ),
                      ),
                      const _Footer(),
                    ],
                  ),
                ),
              ),
            ],
          ),
          if (!wide && _menuOpen)
            _MobileMenu(
              active: _active,
              onClose: () => setState(() => _menuOpen = false),
              onHome: () => _go(_home),
              onAbout: () => _go(_about),
              onSkills: () => _go(_skills),
              onProjects: () => _go(_projects),
              onExperience: () => _go(_experience),
              onContact: () => _go(_contact),
            ),
        ],
      ),
    );
  }

  Widget _section({
    required Key key,
    required bool wide,
    required Widget child,
    double? top,
  }) {
    return Container(
      key: key,
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(wide ? 28 : 16, top ?? (wide ? 18 : 14), wide ? 28 : 16, wide ? 18 : 14),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: child,
        ),
      ),
    );
  }
}

class _NavBar extends StatelessWidget {
  const _NavBar({
    required this.wide,
    required this.dark,
    required this.active,
    required this.menuOpen,
    required this.onToggleMenu,
    required this.onToggleTheme,
    required this.onHome,
    required this.onAbout,
    required this.onSkills,
    required this.onProjects,
    required this.onExperience,
    required this.onContact,
  });

  final bool wide;
  final bool dark;
  final String active;
  final bool menuOpen;
  final VoidCallback onToggleMenu;
  final VoidCallback onToggleTheme;
  final VoidCallback onHome;
  final VoidCallback onAbout;
  final VoidCallback onSkills;
  final VoidCallback onProjects;
  final VoidCallback onExperience;
  final VoidCallback onContact;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    final links = [
      ('Home', onHome),
      ('About', onAbout),
      ('Skills', onSkills),
      ('Projects', onProjects),
      ('Experience', onExperience),
      ('Contact', onContact),
    ];

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: wide ? 28 : 16, vertical: 10),
          decoration: BoxDecoration(
            color: palette.nav,
            border: Border(bottom: BorderSide(color: palette.line)),
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1120),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: onHome,
                    child: const _BrandMark(),
                  ),
                  const Spacer(),
                  if (wide)
                    ...links.map(
                      (link) => _NavLink(
                        label: link.$1,
                        active: active == link.$1,
                        onTap: link.$2,
                      ),
                    ),
                  IconButton(
                    tooltip: dark ? 'Switch to light theme' : 'Switch to dark theme',
                    onPressed: onToggleTheme,
                    visualDensity: VisualDensity.compact,
                    icon: Icon(dark ? Icons.light_mode_rounded : Icons.dark_mode_rounded),
                  ),
                  if (!wide)
                    IconButton(
                      tooltip: 'Menu',
                      onPressed: onToggleMenu,
                      visualDensity: VisualDensity.compact,
                      icon: Icon(menuOpen ? Icons.close_rounded : Icons.menu_rounded),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BrandMark extends StatelessWidget {
  const _BrandMark();

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: palette.accent),
          ),
          clipBehavior: Clip.antiAlias,
          child: Image.asset(
            'assets/profile.jpg',
            fit: BoxFit.cover,
            alignment: const Alignment(0, -0.42),
            filterQuality: FilterQuality.medium,
          ),
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Loganathan A',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: MediaQuery.sizeOf(context).width < 980 ? 13 : 14,
              ),
            ),
            Text(
              'Flutter and Java',
              style: TextStyle(
                color: palette.muted,
                fontSize: MediaQuery.sizeOf(context).width < 980 ? 11 : 12,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _NavLink extends StatefulWidget {
  const _NavLink({required this.label, required this.active, required this.onTap});

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  State<_NavLink> createState() => _NavLinkState();
}

class _NavLinkState extends State<_NavLink> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    final color = widget.active || _hover ? palette.text : palette.muted;
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: TextButton(
        onPressed: widget.onTap,
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(widget.label, style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 13)),
            const SizedBox(height: 4),
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              height: 2,
              width: widget.active ? 16 : 0,
              decoration: BoxDecoration(
                color: palette.accent,
                borderRadius: BorderRadius.circular(99),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MobileMenu extends StatelessWidget {
  const _MobileMenu({
    required this.active,
    required this.onClose,
    required this.onHome,
    required this.onAbout,
    required this.onSkills,
    required this.onProjects,
    required this.onExperience,
    required this.onContact,
  });

  final String active;
  final VoidCallback onClose;
  final VoidCallback onHome;
  final VoidCallback onAbout;
  final VoidCallback onSkills;
  final VoidCallback onProjects;
  final VoidCallback onExperience;
  final VoidCallback onContact;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    final links = [
      ('Home', onHome),
      ('About', onAbout),
      ('Skills', onSkills),
      ('Projects', onProjects),
      ('Experience', onExperience),
      ('Contact', onContact),
    ];

    return Positioned.fill(
      child: GestureDetector(
        onTap: onClose,
        child: ColoredBox(
          color: palette.overlay,
          child: Align(
            alignment: Alignment.topCenter,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 68, 16, 16),
              child: GestureDetector(
                onTap: () {},
                child: _Panel(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final link in links)
                        ListTile(
                          dense: true,
                          visualDensity: VisualDensity.compact,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          tileColor: active == link.$1 ? palette.accentSoft : null,
                          title: Text(
                            link.$1,
                            style: TextStyle(
                              color: active == link.$1 ? palette.accent : palette.text,
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                          trailing: Icon(
                            Icons.arrow_outward_rounded,
                            size: 16,
                            color: active == link.$1 ? palette.accent : palette.muted,
                          ),
                          onTap: link.$2,
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ).animate().fadeIn(duration: 180.ms);
  }
}

class _Hero extends StatelessWidget {
  const _Hero({
    required this.wide,
    required this.onResume,
    required this.onContact,
  });

  final bool wide;
  final VoidCallback onResume;
  final VoidCallback onContact;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    final titleSize = wide ? 46.0 : 26.0;
    final intro = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${ExperienceClock.long()} building production mobile applications and the REST APIs behind them. Flutter UI, Dart, BLoC, Java, Spring Boot, and PostgreSQL.',
          style: TextStyle(fontSize: wide ? 15 : 13, height: 1.5, color: palette.muted),
        )
            .animate()
            .fadeIn(delay: 240.ms, duration: 650.ms)
            .slideY(begin: 0.12, curve: Curves.easeOutCubic),
        const SizedBox(height: 18),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: const [
            _Pill('Flutter'),
            _Pill('Java'),
            _Pill('BLoC'),
            _Pill('Spring Boot'),
            _Pill('PostgreSQL'),
          ],
        ),
        const SizedBox(height: 20),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            _GlowButton(
              label: 'Download Resume',
              icon: Icons.download_rounded,
              filled: true,
              onTap: onResume,
            ),
            _GlowButton(
              label: 'Contact Me',
              icon: Icons.arrow_outward_rounded,
              filled: false,
              onTap: onContact,
            ),
          ],
        )
            .animate()
            .fadeIn(delay: 320.ms, duration: 650.ms)
            .slideY(begin: 0.12, curve: Curves.easeOutCubic),
      ],
    );

    final header = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _AvailabilityChip()
            .animate()
            .fadeIn(duration: 500.ms)
            .slideY(begin: 0.2, curve: Curves.easeOutCubic),
        const SizedBox(height: 16),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            'Loganathan A',
            maxLines: 1,
            style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: titleSize),
          ),
        )
            .animate()
            .fadeIn(delay: 80.ms, duration: 650.ms)
            .slideY(begin: 0.16, curve: Curves.easeOutCubic),
        const SizedBox(height: 8),
        Text(
          'Mobile Developer  ·  Flutter and Java',
          style: TextStyle(
            fontSize: wide ? 15 : 13,
            color: palette.gold,
            fontWeight: FontWeight.w700,
          ),
        )
            .animate()
            .fadeIn(delay: 160.ms, duration: 650.ms)
            .slideY(begin: 0.16, curve: Curves.easeOutCubic),
      ],
    );

    final stats = _HeroStats(experience: ExperienceClock.short());

    if (!wide) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          header,
          const SizedBox(height: 14),
          intro,
          const SizedBox(height: 16),
          stats,
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        header,
        const SizedBox(height: 18),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(flex: 7, child: intro),
            const SizedBox(width: 18),
            Expanded(flex: 5, child: stats),
          ],
        ),
      ],
    );
  }
}

class _AvailabilityChip extends StatefulWidget {
  const _AvailabilityChip();

  @override
  State<_AvailabilityChip> createState() => _AvailabilityChipState();
}

class _AvailabilityChipState extends State<_AvailabilityChip> with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: palette.accentSoft,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: palette.accent.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          FadeTransition(
            opacity: Tween(begin: 0.35, end: 1.0).animate(_pulse),
            child: Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: palette.accent, shape: BoxShape.circle),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            'Available for Flutter and Java roles',
            style: TextStyle(color: palette.accent, fontWeight: FontWeight.w700, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _HeroStats extends StatelessWidget {
  const _HeroStats({required this.experience});

  final String experience;

  @override
  Widget build(BuildContext context) {
    return _MetricGrid(
      items: [
        _Metric(value: experience, label: 'Experience'),
        const _Metric(value: '2', label: 'Store releases, Android and iOS'),
        const _Metric(value: 'Chennai', label: 'Tamil Nadu, India'),
        const _Metric(value: 'Flutter', label: 'with Java and Spring Boot'),
      ],
    )
        .animate()
        .fadeIn(delay: 280.ms, duration: 700.ms)
        .slideX(begin: 0.08, curve: Curves.easeOutCubic);
  }
}

class _Metric {
  const _Metric({required this.value, required this.label});

  final String value;
  final String label;
}

class _MetricGrid extends StatelessWidget {
  const _MetricGrid({required this.items});

  final List<_Metric> items;

  @override
  Widget build(BuildContext context) {
    Widget row(int start) {
      return IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: _MetricTile(item: items[start])),
            const SizedBox(width: 10),
            Expanded(child: _MetricTile(item: items[start + 1])),
          ],
        ),
      );
    }

    return Column(
      children: [
        row(0),
        const SizedBox(height: 10),
        row(2),
      ],
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({required this.item});

  final _Metric item;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    return HoverLift(
      child: _Panel(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                item.value,
                maxLines: 1,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: palette.accent,
                      fontSize: MediaQuery.sizeOf(context).width < 980 ? 18 : 22,
                    ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              item.label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: palette.muted,
                fontSize: MediaQuery.sizeOf(context).width < 980 ? 11 : 12,
                height: 1.3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _About extends StatelessWidget {
  const _About({required this.wide});

  final bool wide;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    final copy = _Panel(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _Heading(kicker: '02  About', title: 'A developer who ships production mobile apps'),
          const SizedBox(height: 12),
          Text(
            'Mobile Developer with ${ExperienceClock.long()} of experience building production mobile applications and the REST APIs behind them. Owned wHRMS, a human resource management mobile application, as the Flutter developer and structured it with Dart and BLoC. Currently at MaintWiz Technologies, building the full app UI, the eFTC menu for TBM1, TBM2, LTC, and TCM, work orders, speech-to-text, and Java Spring Boot services on PostgreSQL.',
            style: TextStyle(fontSize: wide ? 14 : 13, height: 1.5, color: palette.muted),
          ),
          const SizedBox(height: 10),
          Text(
            'Hands-on across requirement discussion, interface development, API integration, data validation, debugging, and production support.',
            style: TextStyle(fontSize: wide ? 14 : 13, height: 1.5, color: palette.muted),
          ),
        ],
      ),
    );

    const facts = Column(
      children: [
        _FactCard(label: 'Now', value: 'MaintWiz Technologies', detail: 'Software Developer, Chennai'),
        SizedBox(height: 10),
        _FactCard(label: 'Previous', value: 'Wesscosoft Technologies', detail: 'Flutter Developer, 2023 – 2025'),
        SizedBox(height: 10),
        _FactCard(label: 'Education', value: 'B.E. ECE, 2021', detail: 'SACS MAVMM Engineering College'),
      ],
    );

    if (!wide) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [copy, const SizedBox(height: 10), facts],
      );
    }

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(flex: 7, child: copy),
          const SizedBox(width: 12),
          const Expanded(flex: 4, child: facts),
        ],
      ),
    );
  }
}

class _FactCard extends StatelessWidget {
  const _FactCard({required this.label, required this.value, required this.detail});

  final String label;
  final String value;
  final String detail;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    return HoverLift(
      radius: 18,
      child: _Panel(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        child: Row(
          children: [
            Container(
              width: 3,
              height: 42,
              decoration: BoxDecoration(
                color: palette.gold,
                borderRadius: BorderRadius.circular(99),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label.toUpperCase(), style: TextStyle(color: palette.gold, fontSize: 11, letterSpacing: 1.3, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  Text(value, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                  const SizedBox(height: 2),
                  Text(detail, style: TextStyle(color: palette.muted, fontSize: 12)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Skills extends StatelessWidget {
  const _Skills();

  @override
  Widget build(BuildContext context) {
    const groups = [
      (Icons.code_rounded, 'Languages', ['Dart', 'Java', 'SQL', 'JSON']),
      (Icons.phone_iphone_rounded, 'Mobile', ['Flutter', 'BLoC', 'Speech-to-text', 'UI', 'iOS', 'REST API integration']),
      (Icons.dns_rounded, 'Backend', ['Java', 'Spring Boot', 'REST APIs', 'JDBC', 'API integration']),
      (Icons.storage_rounded, 'Database', ['PostgreSQL', 'SQL']),
      (Icons.rocket_launch_rounded, 'Delivery', ['Store release', 'App performance', 'Git', 'Debugging', 'Production support']),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _Heading(kicker: '03  Skills', title: 'Technical skills'),
        const SizedBox(height: 14),
        LayoutBuilder(
          builder: (context, constraints) {
            final cols = constraints.maxWidth >= 980 ? 3 : constraints.maxWidth >= 640 ? 2 : 1;
            final rows = <Widget>[];
            for (var i = 0; i < groups.length;) {
              final remaining = groups.length - i;
              final take = remaining < cols ? remaining : cols;
              rows.add(
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var j = 0; j < take; j++) ...[
                        if (j > 0) const SizedBox(width: 12),
                        Expanded(child: _SkillCard(icon: groups[i + j].$1, title: groups[i + j].$2, skills: groups[i + j].$3)),
                      ],
                    ],
                  ),
                ),
              );
              i += take;
              if (i < groups.length) rows.add(const SizedBox(height: 12));
            }
            return Column(children: rows);
          },
        ),
      ],
    );
  }
}

class _SkillCard extends StatelessWidget {
  const _SkillCard({required this.icon, required this.title, required this.skills});

  final IconData icon;
  final String title;
  final List<String> skills;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    return HoverLift(
      radius: 18,
      child: _Panel(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: palette.accentSoft,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, size: 17, color: palette.accent),
                ),
                const SizedBox(width: 10),
                Expanded(child: Text(title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 16))),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 7,
              runSpacing: 7,
              children: [for (final skill in skills) _Pill(skill)],
            ),
          ],
        ),
      ),
    );
  }
}

class _Projects extends StatelessWidget {
  const _Projects({required this.wide});

  final bool wide;

  @override
  Widget build(BuildContext context) {
    final maintwiz = _ProjectCard(
      index: '01',
      title: 'MaintWiz Mobile',
      stack: const ['Flutter', 'Java', 'Spring Boot', 'PostgreSQL'],
      points: const [
        'App-wide Flutter screens for work orders and the eFTC menu: TBM1, TBM2, LTC, and TCM.',
        'Work order screen performance, speech-to-text notes, and Java APIs for save, parts, and notifications.',
        'Live store releases, including Play Store signing updates.',
      ],
    );
    final whrms = _ProjectCard(
      index: '02',
      title: 'wHRMS',
      stack: const ['Flutter', 'Dart', 'BLoC', 'REST APIs'],
      points: const [
        'Built the wHRMS mobile application and owned the Flutter project end to end.',
        'Used BLoC so HR screens could grow without mixing screen code and API calls.',
        'Integrated mobile flows with backend services and delivered a working release.',
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _Heading(kicker: '04  Projects', title: 'Selected work'),
        const SizedBox(height: 14),
        if (wide)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: maintwiz),
                const SizedBox(width: 12),
                Expanded(child: whrms),
              ],
            ),
          )
        else
          Column(
            children: [
              maintwiz,
              const SizedBox(height: 12),
              whrms,
            ],
          ),
      ],
    );
  }
}

class _Experience extends StatelessWidget {
  const _Experience();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Heading(kicker: '05  Experience', title: 'Professional experience'),
        SizedBox(height: 14),
        _Job(
          role: 'Software Developer',
          company: 'MaintWiz Technologies, Chennai',
          period: 'Jun 2025 – Present',
          points: [
            'Work across the MaintWiz Flutter app UI and the Java APIs those screens call, including work order, list, detail, and production screens.',
            'Build and support eFTC flows TBM1, TBM2, LTC, and TCM.',
            'Support work order save, parts issue and return, SMS, email, and push notifications, and Dashboard and TPM Dashboard analytics.',
            'Release the app on Android and iOS and keep the builds aligned with the backend.',
          ],
        ),
        SizedBox(height: 12),
        _Job(
          role: 'Flutter Developer',
          company: 'Wesscosoft Technologies',
          period: 'Jul 2023 – Jun 2025',
          points: [
            'Owned wHRMS and delivered the Flutter project across the tenure from 10 Jul 2023 to 06 Jun 2025.',
            'Built the app in Flutter and Dart, with BLoC for screen state and API responses.',
            'Connected HR workflows to backend REST services, including form submission, data display, and status handling.',
            'Took the product from requirement discussion through development, testing, and release.',
          ],
        ),
      ],
    );
  }
}

class _Contact extends StatelessWidget {
  const _Contact({required this.onOpen});

  final Future<void> Function(String url) onOpen;

  @override
  Widget build(BuildContext context) {
    final tiles = [
      _ContactTile(
        icon: Icons.mail_outline_rounded,
        label: 'Email',
        value: 'loganathan03kathirvel@gmail.com',
        onTap: () => onOpen('mailto:loganathan03kathirvel@gmail.com'),
      ),
      _ContactTile(
        icon: Icons.phone_outlined,
        label: 'Phone',
        value: '8072836969',
        onTap: () => onOpen('tel:8072836969'),
      ),
      _ContactTile(
        icon: Icons.link_rounded,
        label: 'LinkedIn',
        value: 'loganathan-annadurai',
        onTap: () => onOpen('https://www.linkedin.com/in/loganathan-annadurai-6b08b1247'),
      ),
      _ContactTile(
        icon: Icons.work_outline_rounded,
        label: 'Naukri',
        value: 'Profile',
        onTap: () => onOpen('https://www.naukri.com/mnjuser/profile'),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _Heading(kicker: '06  Contact', title: 'Let’s talk'),
        const SizedBox(height: 8),
        Text(
          'Open to Flutter and Java roles. Reach out by email, phone, LinkedIn, or Naukri.',
          style: TextStyle(color: Palette.of(context).muted, fontSize: 14, height: 1.45),
        ),
        const SizedBox(height: 14),
        LayoutBuilder(
          builder: (context, constraints) {
            final cols = constraints.maxWidth >= 640 ? 2 : 1;
            final rows = <Widget>[];
            for (var i = 0; i < tiles.length; i += cols) {
              rows.add(
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var j = 0; j < cols; j++) ...[
                        if (j > 0) const SizedBox(width: 12),
                        Expanded(child: i + j < tiles.length ? tiles[i + j] : const SizedBox.shrink()),
                      ],
                    ],
                  ),
                ),
              );
              if (i + cols < tiles.length) rows.add(const SizedBox(height: 12));
            }
            return Column(children: rows);
          },
        ),
      ],
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 22),
      child: Text(
        'Loganathan A  ·  Flutter and Java  ·  Chennai',
        style: TextStyle(color: Palette.of(context).muted, fontSize: 12),
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading({required this.kicker, required this.title});

  final String kicker;
  final String title;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(kicker, style: TextStyle(color: palette.accent, fontWeight: FontWeight.w800, letterSpacing: 1.1, fontSize: 12)),
            const SizedBox(width: 10),
            Expanded(child: Container(height: 1, color: palette.line)),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          title,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontSize: MediaQuery.sizeOf(context).width < 980 ? 20 : 24,
              ),
        ),
      ],
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          width: double.infinity,
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: palette.line),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                palette.surface,
                Color.alphaBlend(palette.accentSoft, palette.surface),
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: dark ? 0.28 : 0.06),
                blurRadius: 22,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: palette.pill,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: palette.line),
      ),
      child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
    );
  }
}

class _ProjectCard extends StatelessWidget {
  const _ProjectCard({
    required this.index,
    required this.title,
    required this.stack,
    required this.points,
  });

  final String index;
  final String title;
  final List<String> stack;
  final List<String> points;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    return HoverLift(
      child: _Panel(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: palette.goldSoft,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(index, style: TextStyle(color: palette.gold, fontWeight: FontWeight.w800, letterSpacing: 1.1, fontSize: 11)),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontSize: MediaQuery.sizeOf(context).width < 980 ? 17 : 20,
                  ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 7,
              runSpacing: 7,
              children: [for (final item in stack) _Pill(item)],
            ),
            const SizedBox(height: 12),
            for (final point in points)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Icon(Icons.circle, size: 6, color: palette.accent),
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: Text(point, style: TextStyle(height: 1.45, color: palette.muted, fontSize: 13))),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Job extends StatelessWidget {
  const _Job({
    required this.role,
    required this.company,
    required this.period,
    required this.points,
  });

  final String role;
  final String company;
  final String period;
  final List<String> points;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    return HoverLift(
      child: _Panel(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(role, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 17)),
                      const SizedBox(height: 4),
                      Text(company, style: TextStyle(color: palette.accent, fontWeight: FontWeight.w700, fontSize: 13)),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: palette.goldSoft,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(period, style: TextStyle(color: palette.gold, fontWeight: FontWeight.w700, fontSize: 11)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            for (final point in points)
              Padding(
                padding: const EdgeInsets.only(bottom: 7),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(color: palette.accent, shape: BoxShape.circle),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: Text(point, style: TextStyle(height: 1.45, color: palette.muted, fontSize: 13))),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ContactTile extends StatelessWidget {
  const _ContactTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    return HoverLift(
      radius: 18,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: _Panel(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: palette.accentSoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: palette.accent, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(label, style: TextStyle(color: palette.muted, fontSize: 12)),
                      Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                    ],
                  ),
                ),
                Icon(Icons.arrow_outward_rounded, size: 16, color: palette.muted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GlowButton extends StatefulWidget {
  const _GlowButton({
    required this.label,
    required this.icon,
    required this.filled,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool filled;
  final VoidCallback onTap;

  @override
  State<_GlowButton> createState() => _GlowButtonState();
}

class _GlowButtonState extends State<_GlowButton> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    final bg = widget.filled ? palette.accent : Colors.transparent;
    final fg = widget.filled ? palette.onAccent : palette.text;

    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedScale(
        scale: _hover ? 1.03 : 1,
        duration: const Duration(milliseconds: 180),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            boxShadow: _hover
                ? [
                    BoxShadow(
                      color: palette.accent.withValues(alpha: widget.filled ? 0.35 : 0.16),
                      blurRadius: 22,
                    ),
                  ]
                : const [],
          ),
          child: widget.filled
              ? FilledButton.icon(
                  onPressed: widget.onTap,
                  icon: Icon(widget.icon, size: 18),
                  label: Text(widget.label),
                  style: FilledButton.styleFrom(
                    backgroundColor: bg,
                    foregroundColor: fg,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                )
              : OutlinedButton.icon(
                  onPressed: widget.onTap,
                  icon: Icon(widget.icon, size: 18),
                  label: Text(widget.label),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: fg,
                    side: BorderSide(color: palette.accent),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
        ),
      ),
    );
  }
}
