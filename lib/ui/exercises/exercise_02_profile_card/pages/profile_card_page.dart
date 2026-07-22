import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/exercise_page_scaffold.dart';
import '../models/profile_info.dart';
import '../widgets/contact_info_card.dart';

class ProfileCardPage extends StatelessWidget {
  const ProfileCardPage({super.key});

  static const _profile = ProfileInfo(
    name: 'Thorng Vanthiev',
    role: 'Flutter Student Developer',
    phone: '+855 66 521 055',
    email: 'kwanthiev@gmail.com',
    address: 'Siemreap, Cambodia',
  );

  @override
  Widget build(BuildContext context) {
    return ExercisePageScaffold(
      title: 'Profile Card',
      body: SingleChildScrollView(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: const Column(
              children: [
                _ProfileOverview(profile: _profile),
                SizedBox(height: AppSpacing.large),
                _ContactSection(profile: _profile),
                SizedBox(height: AppSpacing.medium),
                _SocialSection(),
                SizedBox(height: AppSpacing.small),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileOverview extends StatelessWidget {
  const _ProfileOverview({required this.profile});

  final ProfileInfo profile;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      decoration: BoxDecoration(
        color: colors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: colors.outlineVariant),
        boxShadow: [
          BoxShadow(
            color: colors.shadow.withValues(alpha: 0.08),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        children: [
          Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.bottomCenter,
            children: [
              Container(
                height: 150,
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(27),
                  ),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [colors.primary, colors.tertiary],
                  ),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      right: -38,
                      top: -54,
                      child: _DecorativeCircle(
                        size: 160,
                        color: colors.onPrimary.withValues(alpha: 0.08),
                      ),
                    ),
                    Positioned(
                      left: -24,
                      bottom: -58,
                      child: _DecorativeCircle(
                        size: 130,
                        color: colors.onPrimary.withValues(alpha: 0.06),
                      ),
                    ),
                    Positioned(
                      left: AppSpacing.large,
                      top: AppSpacing.large,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: colors.onPrimary.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: colors.onPrimary.withValues(alpha: 0.22),
                          ),
                        ),
                        child: Text(
                          'MY PROFILE',
                          style: textTheme.labelSmall?.copyWith(
                            color: colors.onPrimary,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.4,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                bottom: -58,
                child: Container(
                  width: 124,
                  height: 124,
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: colors.surfaceContainerLowest,
                    boxShadow: [
                      BoxShadow(
                        color: colors.shadow.withValues(alpha: 0.16),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: const CircleAvatar(
                    backgroundImage: AssetImage(
                      'assets/images/profile/profile.jpg',
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 74),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.large,
              0,
              AppSpacing.large,
              AppSpacing.large,
            ),
            child: Column(
              children: [
                Text(
                  profile.name,
                  textAlign: TextAlign.center,
                  style: textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: AppSpacing.xSmall),
                Text(
                  profile.role,
                  textAlign: TextAlign.center,
                  style: textTheme.titleMedium?.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppSpacing.medium),
                Text(
                  'Focused on building clean, responsive, and thoughtful '
                  'mobile experiences with Flutter.',
                  textAlign: TextAlign.center,
                  style: textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                    height: 1.55,
                  ),
                ),
                const SizedBox(height: AppSpacing.medium),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: AppSpacing.small,
                  runSpacing: AppSpacing.small,
                  children: [
                    _ProfileTag(
                      icon: Icons.location_on_outlined,
                      label: profile.address,
                    ),
                    const _ProfileTag(
                      icon: Icons.flutter_dash,
                      label: 'Flutter',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DecorativeCircle extends StatelessWidget {
  const _DecorativeCircle({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }
}

class _ProfileTag extends StatelessWidget {
  const _ProfileTag({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: colors.secondaryContainer.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 17, color: colors.onSecondaryContainer),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: colors.onSecondaryContainer,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _ContactSection extends StatelessWidget {
  const _ContactSection({required this.profile});

  final ProfileInfo profile;

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      title: 'Contact details',
      subtitle: 'The best ways to reach me.',
      child: Column(
        children: [
          ContactInfoCard(
            key: const Key('profile_phone'),
            icon: Icons.phone_outlined,
            label: 'Phone',
            value: profile.phone,
          ),
          const SizedBox(height: AppSpacing.small),
          ContactInfoCard(
            key: const Key('profile_email'),
            icon: Icons.alternate_email,
            label: 'Email',
            value: profile.email,
          ),
          const SizedBox(height: AppSpacing.small),
          ContactInfoCard(
            key: const Key('profile_address'),
            icon: Icons.location_on_outlined,
            label: 'Location',
            value: profile.address,
          ),
        ],
      ),
    );
  }
}

class _SocialSection extends StatelessWidget {
  const _SocialSection();

  @override
  Widget build(BuildContext context) {
    return const _SectionCard(
      title: 'Find me online',
      subtitle: 'Connect with me across social platforms.',
      child: Row(
        children: [
          Expanded(
            child: _SocialProfile(
              assetPath: 'assets/icons/facebook.png',
              label: 'Facebook',
            ),
          ),
          SizedBox(width: AppSpacing.small),
          Expanded(
            child: _SocialProfile(
              assetPath: 'assets/icons/github.png',
              label: 'GitHub',
            ),
          ),
          SizedBox(width: AppSpacing.small),
          Expanded(
            child: _SocialProfile(
              assetPath: 'assets/icons/tik_tok.png',
              label: 'TikTok',
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.large),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
              letterSpacing: -0.2,
            ),
          ),
          const SizedBox(height: AppSpacing.xSmall),
          Text(
            subtitle,
            style: textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.medium),
          child,
        ],
      ),
    );
  }
}

class _SocialProfile extends StatelessWidget {
  const _SocialProfile({required this.assetPath, required this.label});

  final String assetPath;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Semantics(
      label: '$label profile',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 13),
        decoration: BoxDecoration(
          color: colors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: colors.outlineVariant.withValues(alpha: 0.8),
          ),
        ),
        child: Column(
          children: [
            Image.asset(assetPath, width: 26, height: 26),
            const SizedBox(height: AppSpacing.small),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(
                context,
              ).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
