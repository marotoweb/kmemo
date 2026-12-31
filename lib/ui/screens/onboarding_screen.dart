import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../l10n/app_localizations.dart';
import '../../services/widget_service.dart';
import 'home_screen.dart';

/// Version of the onboarding content. Bump it when adding slides for a release.
const int kOnboardingVersion = 1;

/// SharedPreferences key holding the highest onboarding version already seen.
const String kOnboardingSeenVersionKey = 'onboarding_seen_version';

/// Returns the onboarding version already seen, including the old boolean flag
/// for builds that stored it before the versioned key.
int onboardingSeenVersionFromPrefs(SharedPreferences prefs) {
  final version = prefs.getInt(kOnboardingSeenVersionKey);
  if (version != null) return version;
  return (prefs.getBool('onboarding_seen') ?? false) ? kOnboardingVersion : 0;
}

/// Whether the guide has slides newer than [seenVersion].
bool shouldShowOnboarding(
  int seenVersion, {
  int currentVersion = kOnboardingVersion,
}) => seenVersion < currentVersion;

/// Short first-run guide and replayable feature overview.
///
/// The visuals are built from widgets and icons only: they never write notes
/// to the database. Finishing the first run opens the real home screen.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    this.firstRun = true,
    this.newerThanVersion = 0,
    this.includeWidgetSlide,
  });

  /// True on the first launch, false when opened again from Settings.
  final bool firstRun;

  /// Shows only slides introduced after this onboarding version.
  final int newerThanVersion;

  /// Overrides the Android-only widget slide for tests.
  final bool? includeWidgetSlide;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingSlide {
  const _OnboardingSlide({
    required this.version,
    required this.title,
    required this.body,
    required this.visual,
    this.secondaryBody,
  });

  final int version;
  final String title;
  final String body;
  final String? secondaryBody;
  final Widget visual;
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _page = 0;
  bool _finishing = false;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    if (_finishing) return;
    _finishing = true;
    if (widget.firstRun) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(kOnboardingSeenVersionKey, kOnboardingVersion);
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => const HomeScreen()),
      );
    } else {
      Navigator.of(context).pop();
    }
  }

  void _next(int pageCount) {
    if (_page >= pageCount - 1) {
      _finish();
      return;
    }
    _pageController.nextPage(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
    );
  }

  void _back() {
    if (_page == 0) return;
    _pageController.previousPage(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final isAndroid = widget.includeWidgetSlide ?? WidgetService.isSupported;
    final allSlides = <_OnboardingSlide>[
      _OnboardingSlide(
        version: 1,
        title: l10n.onboardingWelcomeTitle,
        body: isAndroid
            ? l10n.onboardingWelcomeBody
            : l10n.onboardingWelcomeBodyDesktop,
        visual: const _WelcomeVisual(),
      ),
      _OnboardingSlide(
        version: 1,
        title: l10n.onboardingCreateTitle,
        body: l10n.onboardingCreateBody,
        secondaryBody: isAndroid
            ? l10n.onboardingShareBody
            : l10n.onboardingShareBodyDesktop,
        visual: const _CreateShareVisual(),
      ),
      _OnboardingSlide(
        version: 1,
        title: l10n.onboardingOrganizeTitle,
        body: l10n.onboardingOrganizeBody,
        visual: const _OrganizeVisual(),
      ),
      if (isAndroid)
        _OnboardingSlide(
          version: 1,
          title: l10n.onboardingWidgetTitle,
          body: l10n.onboardingWidgetBody,
          visual: const _WidgetVisual(),
        ),
      _OnboardingSlide(
        version: 1,
        title: l10n.onboardingProtectTitle,
        body: l10n.onboardingProtectBody,
        secondaryBody: l10n.onboardingBackupBody,
        visual: const _ProtectVisual(),
      ),
      _OnboardingSlide(
        version: 1,
        title: l10n.onboardingFeedbackTitle,
        body: l10n.onboardingFeedbackBody,
        visual: const _FeedbackVisual(),
      ),
    ];
    final visibleSlides = allSlides
        .where((slide) => slide.version > widget.newerThanVersion)
        .toList();
    final pageCount = visibleSlides.length;
    if (pageCount == 0) return const SizedBox.shrink();
    final pages = [
      for (final slide in visibleSlides)
        _OnboardingPage(
          title: slide.title,
          body: slide.body,
          secondaryBody: slide.secondaryBody,
          visual: slide.visual,
        ),
    ];

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.only(top: 4, right: 8),
                child: TextButton(
                  key: const Key('onboarding-skip'),
                  onPressed: _finish,
                  child: Text(
                    widget.firstRun
                        ? l10n.onboardingSkip
                        : l10n.onboardingClose,
                  ),
                ),
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (page) => setState(() => _page = page),
                children: pages,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (int i = 0; i < pageCount; i++)
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          width: i == _page ? 22 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: i == _page
                                ? scheme.primary
                                : scheme.onSurface.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      if (_page > 0) ...[
                        IconButton(
                          key: const Key('onboarding-back'),
                          tooltip: l10n.onboardingBack,
                          onPressed: _back,
                          icon: const Icon(Icons.arrow_back),
                        ),
                        const SizedBox(width: 8),
                      ],
                      Expanded(
                        child: FilledButton(
                          key: const Key('onboarding-next'),
                          onPressed: () => _next(pageCount),
                          child: Text(
                            _page == pageCount - 1
                                ? (widget.firstRun
                                      ? (widget.newerThanVersion > 0
                                            ? l10n.onboardingContinue
                                            : l10n.onboardingStart)
                                      : l10n.onboardingClose)
                                : l10n.onboardingNext,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingPage extends StatefulWidget {
  const _OnboardingPage({
    required this.title,
    required this.body,
    required this.visual,
    this.secondaryBody,
  });

  final String title;
  final String body;
  final String? secondaryBody;
  final Widget visual;

  @override
  State<_OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<_OnboardingPage> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          controller: _scrollController,
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ExcludeSemantics(child: widget.visual),
                    const SizedBox(height: 26),
                    Text(
                      widget.title,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      widget.body,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        height: 1.4,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    if (widget.secondaryBody != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        widget.secondaryBody!,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          height: 1.4,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _WelcomeVisual extends StatelessWidget {
  const _WelcomeVisual();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 230,
      width: 260,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          Positioned(
            left: 10,
            top: 20,
            child: Transform.rotate(
              angle: -0.07,
              child: const _MiniNote(color: Color(0xFFFFE082), lines: 3),
            ),
          ),
          Positioned(
            right: 10,
            bottom: 18,
            child: Transform.rotate(
              angle: 0.07,
              child: const _MiniNote(
                color: Color(0xFFB3E5FC),
                lines: 2,
                checklist: true,
              ),
            ),
          ),
          SizedBox(
            width: 112,
            height: 112,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 112,
                  height: 112,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFC107),
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.18),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.edit_note_rounded,
                    size: 64,
                    color: Colors.black87,
                  ),
                ),
                Positioned(
                  right: -10,
                  bottom: -10,
                  child: Container(
                    width: 46,
                    height: 46,
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.2),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.asset(
                        'assets/icon/icon_orangebg.png',
                        fit: BoxFit.cover,
                      ),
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

class _CreateShareVisual extends StatelessWidget {
  const _CreateShareVisual();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 230,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            left: 6,
            top: 18,
            child: _RoundIcon(icon: Icons.call_received_rounded),
          ),
          Positioned(
            right: 6,
            bottom: 18,
            child: _RoundIcon(icon: Icons.share_outlined),
          ),
          Positioned(
            right: 24,
            top: 12,
            child: Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white, width: 3),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.16),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(11),
                child: Image.asset(
                  'assets/backgrounds/bg_2.jpg',
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          Container(
            width: 205,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF3C4),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.14),
                  blurRadius: 16,
                  offset: const Offset(0, 7),
                ),
              ],
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _Bar(width: 86, height: 10),
                SizedBox(height: 12),
                _Bar(width: 170),
                SizedBox(height: 6),
                _Bar(width: 142),
                SizedBox(height: 12),
                _CheckRow(width: 128),
                SizedBox(height: 8),
                _CheckRow(width: 100, checked: true),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OrganizeVisual extends StatelessWidget {
  const _OrganizeVisual();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 230,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            left: 6,
            top: 18,
            child: _TaggedNote(color: const Color(0xFFFFE082)),
          ),
          Positioned(
            right: 6,
            bottom: 16,
            child: const _TaggedNote(
              backgroundAsset: 'assets/backgrounds/bg_1.jpg',
            ),
          ),
          Positioned(
            right: 30,
            top: 6,
            child: _RoundIcon(icon: Icons.filter_list),
          ),
        ],
      ),
    );
  }
}

class _WidgetVisual extends StatelessWidget {
  const _WidgetVisual();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 230,
      child: Center(
        child: SizedBox(
          width: 238,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const _MockWidgetCard(
                    color: Color(0xFF4F7358),
                    images: ['bg_1.jpg', 'bg_2.jpg', 'bg_3.jpg'],
                    extraCount: 5,
                  ),
                  const SizedBox(height: 10),
                  const _MockWidgetCard(
                    color: Color(0xFF643B57),
                    images: ['bg_4.jpg', 'bg_5.jpg'],
                  ),
                ],
              ),
              Positioned(
                right: 8,
                bottom: 8,
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFC107),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white70, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.25),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: const Icon(Icons.add, color: Colors.black87, size: 24),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MockWidgetCard extends StatelessWidget {
  const _MockWidgetCard({
    required this.color,
    required this.images,
    this.extraCount,
  });

  final Color color;
  final List<String> images;
  final int? extraCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 92,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.16),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 40,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Row(
                  children: [
                    for (final image in images)
                      Expanded(
                        child: Image.asset(
                          'assets/backgrounds/$image',
                          fit: BoxFit.cover,
                        ),
                      ),
                  ],
                ),
                if (extraCount != null)
                  Positioned(
                    top: 4,
                    right: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '+$extraCount',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _Bar(
                    width: 92,
                    height: 9,
                    color: Colors.white.withValues(alpha: 0.92),
                  ),
                  const SizedBox(height: 7),
                  _Bar(
                    width: 146,
                    height: 6,
                    color: Colors.white.withValues(alpha: 0.55),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProtectVisual extends StatelessWidget {
  const _ProtectVisual();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      height: 230,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _RoundIcon(
                icon: Icons.cloud_sync_outlined,
                size: 64,
                background: const Color(0xFFB3E5FC),
                foreground: Colors.black87,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Icon(Icons.sync_alt, color: scheme.onSurfaceVariant),
              ),
              _RoundIcon(
                icon: Icons.enhanced_encryption_outlined,
                size: 64,
                background: const Color(0xFFC8E6C9),
                foreground: Colors.black87,
              ),
            ],
          ),
          const SizedBox(height: 22),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const _MiniProtectCard(
                icon: Icons.cloud_done_outlined,
                color: Color(0xFFB3E5FC),
              ),
              const SizedBox(width: 14),
              const _MiniProtectCard(
                icon: Icons.lock_outline,
                color: Color(0xFFC8E6C9),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FeedbackVisual extends StatelessWidget {
  const _FeedbackVisual();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 230,
      width: 260,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          Container(
            width: 196,
            height: 130,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFFFFE082),
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.14),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.75),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.lightbulb_outline,
                        size: 18,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(width: 10),
                    const _Bar(width: 78, height: 8),
                  ],
                ),
                const SizedBox(height: 16),
                const _Bar(width: 142, height: 7),
                const SizedBox(height: 8),
                const _Bar(width: 110, height: 7),
              ],
            ),
          ),
          Positioned(
            top: 12,
            right: 10,
            child: _RoundIcon(
              icon: Icons.chat_bubble_outline,
              size: 46,
              background: const Color(0xFFB3E5FC),
              foreground: Colors.black87,
            ),
          ),
          Positioned(
            bottom: 12,
            left: 10,
            child: _RoundIcon(
              icon: Icons.send_outlined,
              size: 46,
              background: const Color(0xFFC8E6C9),
              foreground: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniNote extends StatelessWidget {
  const _MiniNote({
    required this.color,
    this.lines = 3,
    this.checklist = false,
  });

  final Color color;
  final int lines;
  final bool checklist;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 156,
      height: 120,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.14),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _Bar(width: 72, height: 9),
          const SizedBox(height: 12),
          if (checklist) ...[
            const _CheckRow(width: 118),
            const SizedBox(height: 8),
            const _CheckRow(width: 96, checked: true),
          ] else
            for (int i = 0; i < lines; i++) ...[
              _Bar(width: i == lines - 1 ? 78 : 126),
              const SizedBox(height: 7),
            ],
        ],
      ),
    );
  }
}

class _TaggedNote extends StatelessWidget {
  const _TaggedNote({this.color, this.backgroundAsset});

  final Color? color;
  final String? backgroundAsset;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isImage = backgroundAsset != null;
    return Container(
      width: 170,
      height: 126,
      decoration: BoxDecoration(
        color: color,
        image: backgroundAsset == null
            ? null
            : DecorationImage(
                image: AssetImage(backgroundAsset!),
                fit: BoxFit.cover,
              ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Container(
          color: isImage ? Colors.black.withValues(alpha: 0.18) : null,
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Bar(
                width: 78,
                height: 9,
                color: isImage ? Colors.white70 : Colors.black26,
              ),
              const SizedBox(height: 10),
              _Bar(
                width: 132,
                color: isImage ? Colors.white54 : Colors.black12,
              ),
              const SizedBox(height: 6),
              _Bar(
                width: 106,
                color: isImage ? Colors.white54 : Colors.black12,
              ),
              const Spacer(),
              Row(
                children: [
                  _TagChip(
                    background: scheme.surface,
                    tagColor: const Color(0xFF2E7D32),
                  ),
                  const SizedBox(width: 6),
                  _TagChip(
                    background: scheme.surface,
                    tagColor: const Color(0xFF1565C0),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TagChip extends StatelessWidget {
  const _TagChip({required this.background, required this.tagColor});

  final Color background;
  final Color tagColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: background.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.sell, size: 10, color: tagColor),
          const SizedBox(width: 4),
          Container(
            width: 24,
            height: 5,
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.24),
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniProtectCard extends StatelessWidget {
  const _MiniProtectCard({required this.icon, required this.color});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 128,
      height: 96,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 26, color: Colors.black87),
          const Spacer(),
          const _Bar(width: 72, height: 7),
          const SizedBox(height: 6),
          const _Bar(width: 50, height: 7),
        ],
      ),
    );
  }
}

class _RoundIcon extends StatelessWidget {
  const _RoundIcon({
    required this.icon,
    this.size = 46,
    this.background,
    this.foreground,
  });

  final IconData icon;
  final double size;
  final Color? background;
  final Color? foreground;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background ?? scheme.surface,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.14),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Icon(icon, size: size * 0.48, color: foreground ?? scheme.primary),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.width, this.height = 6, this.color});

  final double width;
  final double height;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color ?? Colors.black.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(height / 2),
      ),
    );
  }
}

class _CheckRow extends StatelessWidget {
  const _CheckRow({required this.width, this.checked = false});

  final double width;
  final bool checked;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          checked ? Icons.check_box_outlined : Icons.check_box_outline_blank,
          size: 14,
          color: Colors.black45,
        ),
        const SizedBox(width: 7),
        Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: _Bar(width: width),
          ),
        ),
      ],
    );
  }
}
