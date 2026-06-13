import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:akenpro_cards/core/constants/app_colors.dart';
import 'package:akenpro_cards/core/models/affirmation_model.dart';
import 'package:akenpro_cards/core/providers/providers.dart';
import 'package:akenpro_cards/core/services/tts_service.dart';
import 'package:akenpro_cards/l10n/generated/app_localizations.dart';

class AffirmationFullscreenScreen extends ConsumerStatefulWidget {
  const AffirmationFullscreenScreen({super.key, this.startIndex = 0});

  final int startIndex;

  @override
  ConsumerState<AffirmationFullscreenScreen> createState() => _AffirmationFullscreenScreenState();
}

class _AffirmationFullscreenScreenState extends ConsumerState<AffirmationFullscreenScreen> {
  late final PageController _pageController;
  int _currentIndex = 0;
  bool _autoPlayOnSwipe = false;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.startIndex;
    _pageController = PageController(initialPage: widget.startIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _playCurrent(List<AffirmationModel> list) async {
    final locale = ref.read(localeProvider);
    final item = list[_currentIndex];
    await ref.read(ttsServiceProvider).speakAffirmation(
          text: item.contentFor(locale),
          title: item.titleFor(locale),
          affirmationId: item.id,
        );
    await ref.read(affirmationRepositoryProvider).incrementReadCount(item.id);
    ref.invalidate(statisticsProvider);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = ref.watch(localeProvider);
    final affirmations = ref.watch(affirmationsProvider((category: null, query: null)));
    final playback = ref.watch(ttsPlaybackProvider).valueOrNull ?? const TtsPlaybackInfo();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.close), onPressed: () => context.pop()),
        title: Text(l10n.masterVoice, style: const TextStyle(fontSize: 14)),
        actions: [
          IconButton(
            icon: Icon(_autoPlayOnSwipe ? Icons.sync : Icons.sync_disabled),
            tooltip: 'Putar otomatis saat geser',
            onPressed: () => setState(() => _autoPlayOnSwipe = !_autoPlayOnSwipe),
          ),
          IconButton(
            icon: const Icon(Icons.stop),
            onPressed: () => ref.read(ttsServiceProvider).stop(),
          ),
        ],
      ),
      body: affirmations.when(
        data: (list) {
          if (list.isEmpty) return const Center(child: Text('Tidak ada afirmasi'));
          final current = list[_currentIndex];
          final isPlaying = playback.affirmationId == current.id && playback.isPlaying;

          return Column(
            children: [
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: list.length,
                  onPageChanged: (i) {
                    setState(() => _currentIndex = i);
                    if (_autoPlayOnSwipe) _playCurrent(list);
                  },
                  itemBuilder: (context, index) {
                    final item = list[index];
                    return Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            item.titleFor(locale),
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 32),
                          Text(
                            item.contentFor(locale),
                            style: const TextStyle(fontSize: 20, height: 1.8),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 32),
                          Text('${index + 1} / ${list.length}', style: const TextStyle(color: AppColors.textMuted)),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Container(
                padding: const EdgeInsets.all(24),
                decoration: const BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.record_voice_over, color: AppColors.primary),
                        const SizedBox(width: 8),
                        Text(
                          isPlaying ? 'Sedang diputar...' : 'Suara pria berumur · intonasi berat',
                          style: const TextStyle(color: AppColors.textMuted, fontSize: 13),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton(
                          iconSize: 48,
                          icon: Icon(
                            isPlaying ? Icons.pause_circle_filled : Icons.play_circle_filled,
                            color: AppColors.primary,
                          ),
                          onPressed: () async {
                            if (isPlaying) {
                              await ref.read(ttsServiceProvider).stop();
                            } else {
                              await _playCurrent(list);
                            }
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    FilledButton(
                      onPressed: () async {
                        await ref.read(affirmationRepositoryProvider).incrementReadCount(current.id);
                        ref.invalidate(statisticsProvider);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Afirmasi dibaca! +5 poin')),
                          );
                        }
                      },
                      child: const Text('Tandai Dibaca'),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}
