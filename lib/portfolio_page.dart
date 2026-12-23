import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:url_launcher/url_launcher.dart';

import 'app_theme.dart';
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

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_syncActive);
  }

  @override
  void dispose() {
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
      if (box.localToGlobal(Offset.zero).dy <= 140) {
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
      alignment: 0.06,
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
                        child: _Hero(
                          wide: wide,
                          onResume: _downloadResume,
                          onContact: () => _go(_contact),
                        ),
                      ),
                      _section(
                        key: _about,
                        child: Reveal(
                          controller: _scroll,
                          child: _About(wide: wide),
                        ),
                      ),
                      _section(
                        key: _skills,
                        child: Reveal(
                          controller: _scroll,
                          delay: const Duration(milliseconds: 80),
                          child: const _Skills(),
                        ),
                      ),
                      _section(
                        key: _projects,
                        child: Reveal(
                          controller: _scroll,
                          delay: const Duration(milliseconds: 80),
                          child: _Projects(wide: wide),
                        ),
                      ),
                      _section(
                        key: _experience,
                        child: Reveal(
                          controller: _scroll,
                          delay: const Duration(milliseconds: 80),
                          child: const _Experience(),
                        ),
                      ),
                      _section(
                        key: _contact,
                        child: Reveal(
                          controller: _scroll,
                          delay: const Duration(milliseconds: 80),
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

  Widget _section({required Key key, required Widget child}) {
    return Container(
      key: key,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 32),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1160),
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
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
          decoration: BoxDecoration(
            color: palette.nav,
            border: Border(bottom: BorderSide(color: palette.line)),
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1160),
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
                    icon: Icon(dark ? Icons.light_mode_rounded : Icons.dark_mode_rounded),
                  ),
                  if (!wide)
                    IconButton(
                      tooltip: 'Menu',
                      onPressed: onToggleMenu,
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
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Palette.of(context).accent),
            color: Palette.of(context).accentSoft,
          ),
          child: Text(
            'LA',
            style: TextStyle(
              color: Palette.of(context).accent,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.6,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Loganathan A', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
            Text('Flutter and Java', style: TextStyle(color: Palette.of(context).muted, fontSize: 12)),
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
    final color = widget.active || _hover ? Palette.of(context).text : Palette.of(context).muted;
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: TextButton(
        onPressed: widget.onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(widget.label, style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 14)),
            const SizedBox(height: 4),
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              height: 2,
              width: widget.active ? 18 : 0,
              decoration: BoxDecoration(
                color: Palette.of(context).accent,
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
          color: Palette.of(context).overlay,
          child: Align(
            alignment: Alignment.topCenter,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 84, 18, 18),
              child: GestureDetector(
                onTap: () {},
                child: _Glass(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final link in links)
                        ListTile(
                          title: Text(
                            link.$1,
                            style: TextStyle(
                              color: active == link.$1 ? Palette.of(context).accent : Palette.of(context).text,
                              fontWeight: FontWeight.w700,
                            ),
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
    final titleSize = wide ? 48.0 : 34.0;
    final intro = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '3.5 years building production mobile applications and the REST APIs behind them. Flutter UI, Dart, BLoC, Java, Spring Boot, and PostgreSQL.',
          style: TextStyle(fontSize: 15, height: 1.6, color: Palette.of(context).muted),
        )
            .animate()
            .fadeIn(delay: 240.ms, duration: 650.ms)
            .slideY(begin: 0.12, curve: Curves.easeOutCubic),
        const SizedBox(height: 30),
        Wrap(
          spacing: 12,
          runSpacing: 12,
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
        const SizedBox(height: 22),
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
        const SizedBox(height: 12),
        Text(
          'Mobile Developer  ·  Flutter and Java',
          style: TextStyle(
            fontSize: 16,
            color: Palette.of(context).gold,
            fontWeight: FontWeight.w700,
          ),
        )
            .animate()
            .fadeIn(delay: 160.ms, duration: 650.ms)
            .slideY(begin: 0.16, curve: Curves.easeOutCubic),
      ],
    );

    const stats = _HeroStats();

    if (!wide) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [header, const SizedBox(height: 18), intro, const SizedBox(height: 32), stats],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        header,
        const SizedBox(height: 22),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(flex: 7, child: intro),
            const SizedBox(width: 40),
            const Expanded(flex: 4, child: stats),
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
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Palette.of(context).accentSoft,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Palette.of(context).accent.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          FadeTransition(
            opacity: Tween(begin: 0.35, end: 1.0).animate(_pulse),
            child: Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: Palette.of(context).accent, shape: BoxShape.circle),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            'Available for Flutter and Java roles',
            style: TextStyle(color: Palette.of(context).accent, fontWeight: FontWeight.w700, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

class _HeroStats extends StatelessWidget {
  const _HeroStats();

  @override
  Widget build(BuildContext context) {
    return HoverLift(
      child: _Glass(
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('AT A GLANCE', style: TextStyle(color: Palette.of(context).accent, letterSpacing: 1.6, fontWeight: FontWeight.w800, fontSize: 11)),
            const SizedBox(height: 18),
            const _CountStat(value: 3.5, suffix: '', label: 'Years of experience', decimals: 1),
            const SizedBox(height: 14),
            const _CountStat(value: 2, suffix: '', label: 'Store releases, Android and iOS'),
            const SizedBox(height: 14),
            Text('Chennai', style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: Palette.of(context).accent, fontSize: 24)),
            Text('Tamil Nadu, India', style: TextStyle(color: Palette.of(context).muted, fontSize: 13)),
          ],
        ),
      ),
    )
        .animate()
        .fadeIn(delay: 280.ms, duration: 700.ms)
        .slideX(begin: 0.08, curve: Curves.easeOutCubic);
  }
}

class _CountStat extends StatelessWidget {
  const _CountStat({
    required this.value,
    required this.suffix,
    required this.label,
    this.decimals = 0,
  });

  final double value;
  final String suffix;
  final String label;
  final int decimals;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value),
      duration: const Duration(milliseconds: 1200),
      curve: Curves.easeOutCubic,
      builder: (context, animated, _) {
        final text = decimals == 0 ? animated.round().toString() : animated.toStringAsFixed(decimals);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$text$suffix',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: Palette.of(context).accent, fontSize: 28),
            ),
            Text(label, style: TextStyle(color: Palette.of(context).muted, fontSize: 13)),
          ],
        );
      },
    );
  }
}

class _About extends StatelessWidget {
  const _About({required this.wide});

  final bool wide;

  @override
  Widget build(BuildContext context) {
    final copy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _Heading(kicker: '02  About', title: 'A developer who ships production mobile apps'),
        const SizedBox(height: 16),
        Text(
          'Mobile Developer with 3.5 years of experience building production mobile applications and the REST APIs behind them. Owned wHRMS, a human resource management mobile application, as the Flutter developer and structured it with Dart and BLoC. Currently at MaintWiz Technologies, building the full app UI, the eFTC menu for TBM1, TBM2, LTC, and TCM, work orders, speech-to-text, and Java Spring Boot services on PostgreSQL.',
          style: TextStyle(fontSize: 15, height: 1.65, color: Palette.of(context).muted),
        ),
        const SizedBox(height: 12),
        Text(
          'Hands-on across requirement discussion, interface development, API integration, data validation, debugging, and production support.',
          style: TextStyle(fontSize: 15, height: 1.65, color: Palette.of(context).muted),
        ),
      ],
    );

    const facts = Column(
      children: [
        _FactCard(label: 'Now', value: 'MaintWiz Technologies', detail: 'Software Developer, Chennai'),
        SizedBox(height: 12),
        _FactCard(label: 'Previous', value: 'Wesscosoft Technologies', detail: 'Flutter Developer, 2023 – 2025'),
        SizedBox(height: 12),
        _FactCard(label: 'Education', value: 'B.E. ECE, 2021', detail: 'SACS MAVMM Engineering College'),
      ],
    );

    if (!wide) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [copy, const SizedBox(height: 22), facts],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: 7, child: copy),
        const SizedBox(width: 28),
        Expanded(flex: 4, child: facts),
      ],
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
    return HoverLift(
      radius: 20,
      child: _Glass(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label.toUpperCase(), style: TextStyle(color: Palette.of(context).gold, fontSize: 11, letterSpacing: 1.4, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Text(value, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
            const SizedBox(height: 4),
            Text(detail, style: TextStyle(color: Palette.of(context).muted, fontSize: 13)),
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
      ('Languages', ['Dart', 'Java', 'SQL', 'JSON']),
      ('Mobile', ['Flutter', 'BLoC', 'Speech-to-text', 'UI', 'iOS', 'REST API integration']),
      ('Backend', ['Java', 'Spring Boot', 'REST APIs', 'JDBC', 'API integration']),
      ('Database', ['PostgreSQL', 'SQL']),
      ('Delivery', ['Store release', 'App performance', 'Git', 'Debugging', 'Production support']),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _Heading(kicker: '03  Skills', title: 'Technical skills'),
        const SizedBox(height: 22),
        LayoutBuilder(
          builder: (context, constraints) {
            final twoCol = constraints.maxWidth >= 760;
            return Wrap(
              spacing: 14,
              runSpacing: 14,
              children: [
                for (var i = 0; i < groups.length; i++)
                  SizedBox(
                    width: twoCol ? (constraints.maxWidth - 14) / 2 : constraints.maxWidth,
                    child: HoverLift(
                      radius: 22,
                      child: _Glass(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(groups[i].$1, style: Theme.of(context).textTheme.titleLarge),
                            const SizedBox(height: 14),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [for (final skill in groups[i].$2) _Pill(skill)],
                            ),
                          ],
                        ),
                      ),
                    )
                        .animate()
                        .fadeIn(delay: (80 * i).ms, duration: 450.ms)
                        .slideY(begin: 0.08),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _Projects extends StatelessWidget {
  const _Projects({required this.wide});

  final bool wide;

  @override
  Widget build(BuildContext context) {
    const maintwiz = _ProjectCard(
      index: '01',
      title: 'MaintWiz Mobile',
      stack: 'Flutter, Java, Spring Boot, PostgreSQL, REST APIs',
      points: [
        'App-wide Flutter screens for work orders and the eFTC menu: TBM1, TBM2, LTC, and TCM.',
        'Work order screen performance, speech-to-text notes, and Java APIs for save, parts, and notifications.',
        'Live store releases, including Play Store signing updates.',
      ],
    );
    const whrms = _ProjectCard(
      index: '02',
      title: 'wHRMS',
      stack: 'Flutter, Dart, BLoC, REST APIs',
      points: [
        'Built the wHRMS mobile application and owned the Flutter project end to end.',
        'Used BLoC so HR screens could grow without mixing screen code and API calls.',
        'Integrated mobile flows with backend services and delivered a working release.',
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _Heading(kicker: '04  Projects', title: 'Selected work'),
        const SizedBox(height: 22),
        if (wide)
          const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: maintwiz),
              SizedBox(width: 16),
              Expanded(child: whrms),
            ],
          )
        else
          const Column(
            children: [
              maintwiz,
              SizedBox(height: 14),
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
        SizedBox(height: 22),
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
        SizedBox(height: 14),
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _Heading(kicker: '06  Contact', title: 'Let’s talk'),
        const SizedBox(height: 10),
        Text(
          'Open to Flutter and Java roles. Reach out by email, phone, LinkedIn, or Naukri.',
          style: TextStyle(color: Palette.of(context).muted, fontSize: 15, height: 1.5),
        ),
        const SizedBox(height: 22),
        LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth >= 760 ? (constraints.maxWidth - 14) / 2 : constraints.maxWidth;
            return Wrap(
              spacing: 14,
              runSpacing: 14,
              children: [
                _ContactTile(
                  width: width,
                  icon: Icons.mail_outline_rounded,
                  label: 'Email',
                  value: 'loganathan03kathirvel@gmail.com',
                  onTap: () => onOpen('mailto:loganathan03kathirvel@gmail.com'),
                ),
                _ContactTile(
                  width: width,
                  icon: Icons.phone_outlined,
                  label: 'Phone',
                  value: '8072836969',
                  onTap: () => onOpen('tel:8072836969'),
                ),
                _ContactTile(
                  width: width,
                  icon: Icons.link_rounded,
                  label: 'LinkedIn',
                  value: 'loganathan-annadurai',
                  onTap: () => onOpen('https://www.linkedin.com/in/loganathan-annadurai-6b08b1247'),
                ),
                _ContactTile(
                  width: width,
                  icon: Icons.work_outline_rounded,
                  label: 'Naukri',
                  value: 'Profile',
                  onTap: () => onOpen('https://www.naukri.com/mnjuser/profile'),
                ),
              ],
            );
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
      padding: const EdgeInsets.fromLTRB(22, 8, 22, 36),
      child: Text(
        'Loganathan A  ·  Flutter and Java  ·  Chennai',
        style: TextStyle(color: Palette.of(context).muted, fontSize: 13),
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(kicker, style: TextStyle(color: Palette.of(context).accent, fontWeight: FontWeight.w800, letterSpacing: 1.2, fontSize: 12)),
        const SizedBox(height: 8),
        Text(title, style: Theme.of(context).textTheme.headlineMedium),
      ],
    );
  }
}

class _Glass extends StatelessWidget {
  const _Glass({required this.child, this.padding = const EdgeInsets.all(20)});

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          width: double.infinity,
          padding: padding,
          decoration: BoxDecoration(
            color: Palette.of(context).surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Palette.of(context).line),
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
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Palette.of(context).pill,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Palette.of(context).line),
      ),
      child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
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
  final String stack;
  final List<String> points;

  @override
  Widget build(BuildContext context) {
    return HoverLift(
      child: _Glass(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(index, style: TextStyle(color: Palette.of(context).gold, fontWeight: FontWeight.w800, letterSpacing: 1.4, fontSize: 12)),
            const SizedBox(height: 10),
            Text(title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 20)),
            const SizedBox(height: 6),
            Text(stack, style: TextStyle(color: Palette.of(context).accent, fontWeight: FontWeight.w700, fontSize: 13)),
            const SizedBox(height: 16),
            for (final point in points)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 7),
                      child: Icon(Icons.circle, size: 7, color: Palette.of(context).accent),
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: Text(point, style: TextStyle(height: 1.5, color: Palette.of(context).muted, fontSize: 14))),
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
    return HoverLift(
      child: _Glass(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 12,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(role, style: Theme.of(context).textTheme.titleLarge),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: Palette.of(context).goldSoft,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(period, style: TextStyle(color: Palette.of(context).gold, fontWeight: FontWeight.w700, fontSize: 12)),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(company, style: TextStyle(color: Palette.of(context).accent, fontWeight: FontWeight.w700, fontSize: 14)),
            const SizedBox(height: 14),
            for (final point in points)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(point, style: TextStyle(height: 1.5, color: Palette.of(context).muted, fontSize: 14)),
              ),
          ],
        ),
      ),
    );
  }
}

class _ContactTile extends StatelessWidget {
  const _ContactTile({
    required this.width,
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final double width;
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: HoverLift(
        radius: 20,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(24),
            child: _Glass(
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: Palette.of(context).accentSoft,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(icon, color: Palette.of(context).accent),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(label, style: TextStyle(color: Palette.of(context).muted, fontSize: 12)),
                        Text(value, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                      ],
                    ),
                  ),
                  Icon(Icons.arrow_outward_rounded, size: 18, color: Palette.of(context).muted),
                ],
              ),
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
    final bg = widget.filled ? Palette.of(context).accent : Colors.transparent;
    final fg = widget.filled ? Palette.of(context).onAccent : Palette.of(context).text;

    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedScale(
        scale: _hover ? 1.03 : 1,
        duration: const Duration(milliseconds: 180),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: _hover
                ? [
                    BoxShadow(
                      color: Palette.of(context).accent.withValues(alpha: widget.filled ? 0.35 : 0.16),
                      blurRadius: 22,
                    ),
                  ]
                : const [],
          ),
          child: widget.filled
              ? FilledButton.icon(
                  onPressed: widget.onTap,
                  icon: Icon(widget.icon),
                  label: Text(widget.label),
                  style: FilledButton.styleFrom(
                    backgroundColor: bg,
                    foregroundColor: fg,
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                )
              : OutlinedButton.icon(
                  onPressed: widget.onTap,
                  icon: Icon(widget.icon),
                  label: Text(widget.label),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: fg,
                    side: BorderSide(color: Palette.of(context).accent),
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                ),
        ),
      ),
    );
  }
}
