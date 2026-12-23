import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class PortfolioPage extends StatefulWidget {
  const PortfolioPage({super.key});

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

  static const _ink = Color(0xFF071018);

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _go(GlobalKey key) async {
    final target = key.currentContext;
    if (target == null) return;
    await Scrollable.ensureVisible(
      target,
      duration: const Duration(milliseconds: 520),
      curve: Curves.easeOutCubic,
      alignment: 0.08,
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
    final wide = MediaQuery.sizeOf(context).width >= 920;

    return Scaffold(
      backgroundColor: _ink,
      body: Column(
        children: [
          _NavBar(
            wide: wide,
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
                  _section(key: _about, child: const _About()),
                  _section(key: _skills, child: const _Skills()),
                  _section(key: _projects, child: const _Projects()),
                  _section(key: _experience, child: const _Experience()),
                  _section(
                    key: _contact,
                    child: _Contact(onOpen: _open),
                  ),
                  const _Footer(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _section({required Key key, required Widget child}) {
    return Container(
      key: key,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 28),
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
    required this.onHome,
    required this.onAbout,
    required this.onSkills,
    required this.onProjects,
    required this.onExperience,
    required this.onContact,
  });

  final bool wide;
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

    return Material(
      color: const Color(0xE6071018),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: Color(0xFF243444))),
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: Row(
              children: [
                const Text(
                  'LA',
                  style: TextStyle(
                    color: Color(0xFF3EE0C5),
                    fontWeight: FontWeight.w800,
                    fontSize: 22,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'Loganathan A',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                  ),
                ),
                if (wide)
                  ...links.map(
                    (link) => TextButton(
                      onPressed: link.$2,
                      child: Text(link.$1),
                    ),
                  )
                else
                  PopupMenuButton<VoidCallback>(
                    tooltip: 'Menu',
                    onSelected: (action) => action(),
                    itemBuilder: (context) => [
                      for (final link in links)
                        PopupMenuItem(value: link.$2, child: Text(link.$1)),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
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
    final intro = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0x223EE0C5),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: const Color(0x553EE0C5)),
          ),
          child: const Text(
            'Available for Flutter and Java roles',
            style: TextStyle(color: Color(0xFF3EE0C5), fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'Loganathan A',
          style: TextStyle(fontSize: 52, height: 1.05, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 10),
        const Text(
          'Mobile Developer  |  Flutter and Java',
          style: TextStyle(fontSize: 22, color: Color(0xFFF2B84B), fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 16),
        const Text(
          '3.5 years building production mobile applications and the REST APIs behind them. Flutter UI, Dart, BLoC, Java, Spring Boot, and PostgreSQL.',
          style: TextStyle(fontSize: 17, height: 1.55, color: Color(0xFF9BB0C3)),
        ),
        const SizedBox(height: 26),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            FilledButton.icon(
              onPressed: onResume,
              icon: const Icon(Icons.download_rounded),
              label: const Text('Download Resume'),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF3EE0C5),
                foregroundColor: const Color(0xFF06221C),
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
              ),
            ),
            OutlinedButton.icon(
              onPressed: onContact,
              icon: const Icon(Icons.mail_outline_rounded),
              label: const Text('Contact Me'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: const BorderSide(color: Color(0xFF3EE0C5)),
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
              ),
            ),
          ],
        ),
      ],
    );

    final card = Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF101C28),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: const Color(0xFF243444)),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Stat(value: '3.5', label: 'Years of experience'),
          SizedBox(height: 16),
          _Stat(value: '2', label: 'Store releases, Android and iOS'),
          SizedBox(height: 16),
          _Stat(value: 'Chennai', label: 'Tamil Nadu'),
        ],
      ),
    );

    if (!wide) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [intro, const SizedBox(height: 28), card],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(flex: 7, child: intro),
        const SizedBox(width: 36),
        Expanded(flex: 4, child: card),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: Color(0xFF3EE0C5))),
        Text(label, style: const TextStyle(color: Color(0xFF9BB0C3))),
      ],
    );
  }
}

class _About extends StatelessWidget {
  const _About();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _Heading(kicker: '02  About', title: 'Experienced Flutter and Java developer'),
        const SizedBox(height: 16),
        const Text(
          'Mobile Developer with 3.5 years of experience building production mobile applications and the REST APIs behind them. Owned wHRMS, a human resource management mobile application, as the Flutter developer and structured it with Dart and BLoC. Currently at MaintWiz Technologies, building the full app UI, the eFTC menu for TBM1, TBM2, LTC, and TCM, work orders, speech-to-text, and Java Spring Boot services on PostgreSQL.',
          style: TextStyle(fontSize: 16, height: 1.6, color: Color(0xFF9BB0C3)),
        ),
        const SizedBox(height: 14),
        const Text(
          'Hands-on across requirement discussion, interface development, API integration, data validation, debugging, and production support.',
          style: TextStyle(fontSize: 16, height: 1.6, color: Color(0xFF9BB0C3)),
        ),
        const SizedBox(height: 22),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: const [
            _Pill('Current company: MaintWiz Technologies'),
            _Pill('Previous: Wesscosoft Technologies'),
            _Pill('B.E. Electronics and Communication, 2021'),
          ],
        ),
      ],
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
        const SizedBox(height: 18),
        LayoutBuilder(
          builder: (context, constraints) {
            final twoCol = constraints.maxWidth >= 760;
            return Wrap(
              spacing: 14,
              runSpacing: 14,
              children: [
                for (final group in groups)
                  SizedBox(
                    width: twoCol ? (constraints.maxWidth - 14) / 2 : constraints.maxWidth,
                    child: _Panel(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(group.$1, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [for (final skill in group.$2) _Pill(skill)],
                          ),
                        ],
                      ),
                    ),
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
  const _Projects();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _Heading(kicker: '04  Projects', title: 'Selected work'),
        const SizedBox(height: 18),
        const _ProjectCard(
          title: 'MaintWiz Mobile',
          stack: 'Flutter, Java, Spring Boot, PostgreSQL, REST APIs',
          points: [
            'App-wide Flutter screens for work orders and the eFTC menu: TBM1, TBM2, LTC, and TCM.',
            'Work order screen performance, speech-to-text notes, and Java APIs for save, parts, and notifications.',
            'Live store releases, including Play Store signing updates.',
          ],
        ),
        const SizedBox(height: 14),
        const _ProjectCard(
          title: 'wHRMS',
          stack: 'Flutter, Dart, BLoC, REST APIs',
          points: [
            'Built the wHRMS mobile application and owned the Flutter project end to end.',
            'Used BLoC so HR screens could grow without mixing screen code and API calls.',
            'Integrated mobile flows with backend services and delivered a working release.',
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
        SizedBox(height: 18),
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
        const SizedBox(height: 18),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _ContactTile(
              icon: Icons.mail_outline,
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
              icon: Icons.link,
              label: 'LinkedIn',
              value: 'loganathan-annadurai',
              onTap: () => onOpen('https://www.linkedin.com/in/loganathan-annadurai-6b08b1247'),
            ),
            _ContactTile(
              icon: Icons.work_outline,
              label: 'Naukri',
              value: 'Profile',
              onTap: () => onOpen('https://www.naukri.com/mnjuser/profile'),
            ),
          ],
        ),
      ],
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.fromLTRB(22, 8, 22, 36),
      child: Text(
        'Loganathan A  ·  Flutter and Java  ·  Chennai',
        style: TextStyle(color: Color(0xFF9BB0C3)),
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
        Text(kicker, style: const TextStyle(color: Color(0xFF3EE0C5), fontWeight: FontWeight.w800, letterSpacing: 0.6)),
        const SizedBox(height: 6),
        Text(title, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w800)),
      ],
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF101C28),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF243444)),
      ),
      child: child,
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
        color: const Color(0xFF0C1822),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0xFF243444)),
      ),
      child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
    );
  }
}

class _ProjectCard extends StatelessWidget {
  const _ProjectCard({required this.title, required this.stack, required this.points});

  final String title;
  final String stack;
  final List<String> points;

  @override
  Widget build(BuildContext context) {
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text(stack, style: const TextStyle(color: Color(0xFFF2B84B), fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          for (final point in points)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('▸  ', style: TextStyle(color: Color(0xFF3EE0C5))),
                  Expanded(child: Text(point, style: const TextStyle(height: 1.45, color: Color(0xFF9BB0C3)))),
                ],
              ),
            ),
        ],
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
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(role, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text('$company  ·  $period', style: const TextStyle(color: Color(0xFFF2B84B), fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          for (final point in points)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(point, style: const TextStyle(height: 1.45, color: Color(0xFF9BB0C3))),
            ),
        ],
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
    return SizedBox(
      width: 250,
      child: Material(
        color: const Color(0xFF101C28),
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFF243444)),
            ),
            child: Row(
              children: [
                Icon(icon, color: const Color(0xFF3EE0C5)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label, style: const TextStyle(color: Color(0xFF9BB0C3), fontSize: 12)),
                      Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
