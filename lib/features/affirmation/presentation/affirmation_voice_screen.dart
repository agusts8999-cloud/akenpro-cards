import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:akenpro_cards/core/constants/app_colors.dart';
import 'package:akenpro_cards/core/models/affirmation_model.dart';
import 'package:akenpro_cards/core/providers/providers.dart';
import 'package:akenpro_cards/core/services/tts_service.dart';
import 'package:akenpro_cards/features/affirmation/presentation/widgets/affirmation_voice_bar.dart';

class AffirmationVoiceScreen extends ConsumerStatefulWidget {
  const AffirmationVoiceScreen({super.key});

  @override
  ConsumerState<AffirmationVoiceScreen> createState() => _AffirmationVoiceScreenState();
}

class _AffirmationVoiceScreenState extends ConsumerState<AffirmationVoiceScreen> {
  bool _loopAll = false;

  Future<void> _playItem(AffirmationModel item) async {
    final locale = ref.read(localeProvider);
    await ref.read(ttsServiceProvider).speakAffirmation(
          text: item.contentFor(locale),
          title: item.titleFor(locale),
          affirmationId: item.id,
        );
    await ref.read(affirmationRepositoryProvider).incrementReadCount(item.id);
    ref.invalidate(statisticsProvider);
  }

  Future<void> _playAll(List<AffirmationModel> items) async {
    if (items.isEmpty) return;
    final locale = ref.read(localeProvider);
    final queue = items
        .map((a) => (id: a.id, title: a.titleFor(locale), content: a.contentFor(locale)))
        .toList();
    await ref.read(ttsServiceProvider).playQueue(queue, loop: _loopAll);
  }

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider);
    final affirmations = ref.watch(affirmationsProvider((category: null, query: null)));
    final playback = ref.watch(ttsPlaybackProvider).valueOrNull ?? const TtsPlaybackInfo();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Suara Afirmasi'),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: AppColors.goldGradient,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                const Icon(Icons.record_voice_over, size: 48, color: Colors.black),
                const SizedBox(height: 12),
                const Text(
                  'Suara Master',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Suara pria berumur dengan intonasi berat.\nDidesain untuk memprogram pikiran Anda.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.black87, height: 1.5),
                ),
                const SizedBox(height: 16),
                affirmations.when(
                  data: (list) => Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      FilledButton.icon(
                        onPressed: list.isEmpty ? null : () => _playAll(list),
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.black,
                          foregroundColor: AppColors.primary,
                        ),
                        icon: Icon(playback.isPlaying ? Icons.headphones : Icons.play_arrow),
                        label: Text(playback.isPlaying ? 'Memutar...' : 'Putar Semua'),
                      ),
                      const SizedBox(width: 12),
                      FilterChip(
                        label: const Text('Loop'),
                        selected: _loopAll,
                        onSelected: (v) => setState(() => _loopAll = v),
                        selectedColor: Colors.black26,
                        checkmarkColor: Colors.black,
                      ),
                    ],
                  ),
                  loading: () => const SizedBox.shrink(),
                  error: (_, __) => const SizedBox.shrink(),
                ),
              ],
            ),
          ),
          Expanded(
            child: affirmations.when(
              data: (list) => ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                itemCount: list.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final item = list[index];
                  final isActive = playback.affirmationId == item.id && playback.isPlaying;
                  return Card(
                    color: isActive ? AppColors.primary.withValues(alpha: 0.12) : null,
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: isActive ? AppColors.primary : AppColors.divider,
                        child: Icon(
                          isActive ? Icons.graphic_eq : Icons.mic,
                          color: isActive ? Colors.black : AppColors.textMuted,
                        ),
                      ),
                      title: Text(item.titleFor(locale), style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(item.contentFor(locale), maxLines: 2, overflow: TextOverflow.ellipsis),
                      trailing: IconButton(
                        icon: Icon(
                          isActive ? Icons.pause_circle_filled : Icons.play_circle_fill,
                          color: AppColors.primary,
                          size: 36,
                        ),
                        onPressed: () async {
                          if (isActive) {
                            await ref.read(ttsServiceProvider).stop();
                          } else {
                            await _playItem(item);
                          }
                        },
                      ),
                    ),
                  );
                },
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
            ),
          ),
          const AffirmationVoiceBar(),
        ],
      ),
    );
  }
}
