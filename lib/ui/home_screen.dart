import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../data/models/launch_model.dart';
import '../data/models/rocket_model.dart';
import '../data/providers/home_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(
      viewportFraction: 0.76,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _openWikipedia(String? url) async {
    if (url == null || url.trim().isEmpty) return;

    final uri = Uri.tryParse(url);
    if (uri == null) return;

    if (!await canLaunchUrl(uri)) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<HomeProvider>(
      builder: (context, provider, _) {
        return Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(
            child: provider.isInitialLoading
                ? const Center(
              child: CircularProgressIndicator(),
            )
                : provider.errorMessage != null && provider.rockets.isEmpty
                ? _ErrorState(
              message: provider.errorMessage!,
              onRetry: provider.retry,
            )
                : Column(
              children: [
                const SizedBox(height: 10),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Center(
                    child: Text(
                      'SpaceX Launches',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.screenTitle,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                _RocketSlider(
                  pageController: _pageController,
                  rockets: provider.rockets,
                  selectedIndex: provider.selectedRocketIndex,
                  onPageChanged: provider.onRocketChanged,
                ),
                const SizedBox(height: 10),
                _PageIndicator(
                  count: provider.rockets.length,
                  currentIndex: provider.selectedRocketIndex,
                ),
                const SizedBox(height: 18),
                Expanded(
                  child: Padding(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Text(
                              'Missions',
                              style: AppTextStyles.sectionTitle,
                            ),
                            const Spacer(),
                            if (provider.isLaunchesLoading)
                              const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Expanded(
                          child: provider.launches.isEmpty &&
                              !provider.isLaunchesLoading
                              ? const _EmptyLaunchesState()
                              : ListView.separated(
                            padding: const EdgeInsets.only(
                              bottom: 16,
                            ),
                            itemCount: provider.launches.length,
                            separatorBuilder: (_, __) =>
                            const SizedBox(height: 8),
                            itemBuilder: (context, index) {
                              final launch =
                              provider.launches[index];
                              return _LaunchCard(
                                launch: launch,
                                onTap: () => _openWikipedia(
                                  launch.wikipediaUrl,
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _RocketSlider extends StatelessWidget {
  final PageController pageController;
  final List<RocketModel> rockets;
  final int selectedIndex;
  final ValueChanged<int> onPageChanged;

  const _RocketSlider({
    required this.pageController,
    required this.rockets,
    required this.selectedIndex,
    required this.onPageChanged,
  });

  @override
  Widget build(BuildContext context) {
    if (rockets.isEmpty) {
      return const SizedBox(
        height: 220,
        child: Center(
          child: Text(
            'No rockets found',
            style: AppTextStyles.body,
          ),
        ),
      );
    }

    return SizedBox(
      height: 210,
      child: PageView.builder(
        controller: pageController,
        itemCount: rockets.length,
        onPageChanged: onPageChanged,
        clipBehavior: Clip.none,
        itemBuilder: (context, index) {
          return AnimatedBuilder(
            animation: pageController,
            child: _RocketCard(rocket: rockets[index]),
            builder: (context, child) {
              double page = selectedIndex.toDouble();

              if (pageController.hasClients &&
                  pageController.position.hasContentDimensions) {
                page = pageController.page ?? selectedIndex.toDouble();
              }

              final distance = (page - index).abs();

              final scale = (1 - (distance * 0.12)).clamp(0.88, 1.0);
              final opacity = (1 - (distance * 0.14)).clamp(0.72, 1.0);

              final verticalInset = distance * 11;
              final horizontalInset = distance * 1.2;

              return Transform.scale(
                scale: scale,
                alignment: Alignment.center,
                child: Opacity(
                  opacity: opacity,
                  child: Padding(
                    padding: EdgeInsets.only(
                      left: 2 + horizontalInset,
                      right: 2 + horizontalInset,
                      top: verticalInset,
                      bottom: verticalInset,
                    ),
                    child: child,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _RocketCard extends StatelessWidget {
  final RocketModel rocket;

  const _RocketCard({
    required this.rocket,
  });

  @override
  Widget build(BuildContext context) {
    final imageUrl = rocket.previewImage;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
      ),
      clipBehavior: Clip.antiAlias,
      child: imageUrl.isNotEmpty
          ? Image.network(
        imageUrl,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) {
          return _RocketImageFallback(title: rocket.name);
        },
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return const Center(
            child: SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          );
        },
      )
          : _RocketImageFallback(title: rocket.name),
    );
  }
}

class _RocketImageFallback extends StatelessWidget {
  final String title;

  const _RocketImageFallback({
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.sliderSide,
      alignment: Alignment.center,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Text(
          title,
          textAlign: TextAlign.center,
          style: AppTextStyles.missionTitle,
        ),
      ),
    );
  }
}

class _PageIndicator extends StatelessWidget {
  final int count;
  final int currentIndex;

  const _PageIndicator({
    required this.count,
    required this.currentIndex,
  });

  @override
  Widget build(BuildContext context) {
    if (count <= 1) return const SizedBox.shrink();

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        count,
            (index) {
          final isSelected = index == currentIndex;

          return AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            width: 10,
            height: 10,
            margin: const EdgeInsets.symmetric(horizontal: 3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isSelected ? AppColors.indicatorActive : Colors.transparent,
              border: Border.all(
                color: AppColors.indicatorBorder,
                width: 1.4,
              ),
            ),
          );
        },
      ),
    );
  }
}

class _LaunchCard extends StatelessWidget {
  final LaunchModel launch;
  final VoidCallback onTap;

  const _LaunchCard({
    required this.launch,
    required this.onTap,
  });

  String _formatDate(DateTime? date) {
    if (date == null) return '--/--/----';
    return DateFormat('dd/MM/yyyy').format(date.toLocal());
  }

  String _formatTime(DateTime? date) {
    if (date == null) return '--:--';
    return DateFormat('hh:mm a').format(date.toLocal());
  }

  @override
  Widget build(BuildContext context) {
    final hasWikipedia =
        launch.wikipediaUrl != null && launch.wikipediaUrl!.trim().isNotEmpty;

    return Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: hasWikipedia ? onTap : null,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 96,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _formatDate(launch.launchDateLocal),
                      style: AppTextStyles.missionDate,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _formatTime(launch.launchDateLocal),
                      style: AppTextStyles.missionTime,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 1),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        launch.missionName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.missionTitle,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        launch.launchSiteName,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.missionSubtitle,
                      ),
                      if (hasWikipedia) ...[
                        const SizedBox(height: 8),
                        Row(
                          children: const [
                            Icon(
                              Icons.open_in_new_rounded,
                              size: 14,
                              color: AppColors.accent,
                            ),
                            SizedBox(width: 6),
                            Text(
                              'Wikipedia',
                              style: AppTextStyles.wikiLink,
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyLaunchesState extends StatelessWidget {
  const _EmptyLaunchesState();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24),
        child: Text(
          'No launches found for this rocket.',
          textAlign: TextAlign.center,
          style: AppTextStyles.body,
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  final Future<void> Function() onRetry;

  const _ErrorState({
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              color: AppColors.error,
              size: 44,
            ),
            const SizedBox(height: 14),
            const Text(
              'Something went wrong',
              style: AppTextStyles.errorTitle,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTextStyles.body,
            ),
            const SizedBox(height: 18),
            ElevatedButton(
              onPressed: onRetry,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}