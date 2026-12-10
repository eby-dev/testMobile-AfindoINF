import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import '../app/app_routes.dart';
import '../app/app_theme.dart';
import '../data/models/course.dart';
import '../data/models/lesson.dart';

class LessonPlayerPage extends StatefulWidget {
  const LessonPlayerPage({super.key, required this.arguments});

  final LessonPageArguments arguments;

  @override
  State<LessonPlayerPage> createState() => _LessonPlayerPageState();
}

class _LessonPlayerPageState extends State<LessonPlayerPage> {
  late int _selectedIndex;
  late YoutubePlayerController _playerController;
  bool _webViewError = false;
  int _playerKey = 0;

  Course get _course => widget.arguments.course;
  Lesson get _selectedLesson => _course.lessons[_selectedIndex];

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.arguments.lessonIndex;
    _playerController = _createPlayer(_selectedLesson);
  }

  YoutubePlayerController _createPlayer(Lesson lesson) {
    final playerController = YoutubePlayerController(
      key: lesson.videoId,
      params: const YoutubePlayerParams(
        showControls: true,
        showFullscreenButton: true,
        enableCaption: true,
        captionLanguage: 'id',
        interfaceLanguage: 'id',
        privacyEnhancedMode: true,
        strictRelatedVideos: true,
        color: 'white',
      ),
      onWebResourceError: (error) {
        if (!mounted) return;
        if (error.isForMainFrame ?? true) {
          setState(() => _webViewError = true);
        }
      },
    );
    unawaited(playerController.cueVideoById(videoId: lesson.videoId));
    return playerController;
  }

  @override
  void dispose() {
    unawaited(_playerController.close());
    super.dispose();
  }

  void _selectLesson(int index) {
    if (index == _selectedIndex) return;

    final previousController = _playerController;
    final nextLesson = _course.lessons[index];
    final nextController = _createPlayer(nextLesson);

    setState(() {
      _selectedIndex = index;
      _playerController = nextController;
      _webViewError = false;
      _playerKey++;
    });
    unawaited(previousController.close());
  }

  void _retryVideo() {
    final previousController = _playerController;
    final nextController = _createPlayer(_selectedLesson);

    setState(() {
      _playerController = nextController;
      _webViewError = false;
      _playerKey++;
    });
    unawaited(previousController.close());
  }

  @override
  Widget build(BuildContext context) {
    final contentWidth = MediaQuery.sizeOf(context).width > 760 ? 680.0 : null;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Kembali ke course',
          onPressed: Get.back<void>,
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: const Text('Video lesson'),
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: SizedBox(
            width: contentWidth,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 30),
              children: [
                Text(
                  _course.title.toUpperCase(),
                  style: const TextStyle(
                    color: AppColors.teal,
                    fontSize: 10,
                    letterSpacing: 1.3,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  _selectedLesson.title,
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(fontSize: 21),
                ),
                const SizedBox(height: 4),
                Text(
                  'Lesson ${_selectedIndex + 1} dari ${_course.lessons.length}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 18),
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: AspectRatio(
                    aspectRatio: 16 / 9,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        YoutubePlayer(
                          key: ValueKey(
                            '$_playerKey-${_selectedLesson.videoId}',
                          ),
                          controller: _playerController,
                          aspectRatio: 16 / 9,
                          autoFullScreen: false,
                          enableFullScreenOnVerticalDrag: false,
                        ),
                        if (_webViewError)
                          _PlayerError(onRetry: _retryVideo)
                        else
                          YoutubeValueBuilder(
                            controller: _playerController,
                            builder: (context, value) {
                              if (value.hasError) {
                                return _PlayerError(onRetry: _retryVideo);
                              }

                              final isLoading =
                                  value.playerState == PlayerState.unknown ||
                                  value.playerState == PlayerState.unStarted ||
                                  value.playerState == PlayerState.buffering;

                              if (!isLoading) return const SizedBox.shrink();
                              return const _PlayerLoading();
                            },
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 26),
                Row(
                  children: [
                    Text(
                      'Lesson course',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const Spacer(),
                    Text(
                      '${_course.lessons.length} video',
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ..._course.lessons.asMap().entries.map(
                  (entry) => Padding(
                    padding: const EdgeInsets.only(bottom: 9),
                    child: _PlayerLessonTile(
                      lesson: entry.value,
                      number: entry.key + 1,
                      isSelected: entry.key == _selectedIndex,
                      onTap: () => _selectLesson(entry.key),
                    ),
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

class _PlayerLoading extends StatelessWidget {
  const _PlayerLoading();

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xFF111820),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(color: Color(0xFF8EE0D0)),
          const SizedBox(height: 13),
          Text(
            'Memuat video…',
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: Colors.white70),
          ),
        ],
      ),
    );
  }
}

class _PlayerError extends StatelessWidget {
  const _PlayerError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xFF111820),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.cloud_off_rounded,
              color: Colors.white70,
              size: 30,
            ),
            const SizedBox(height: 10),
            const Text(
              'Video belum dapat diputar',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 5),
            const Text(
              'Periksa koneksi internet atau coba lagi.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70, fontSize: 12),
            ),
            const SizedBox(height: 10),
            TextButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Coba lagi'),
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF8EE0D0),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlayerLessonTile extends StatelessWidget {
  const _PlayerLessonTile({
    required this.lesson,
    required this.number,
    required this.isSelected,
    required this.onTap,
  });

  final Lesson lesson;
  final int number;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected ? AppColors.tealLight : AppColors.surface,
      borderRadius: BorderRadius.circular(17),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(17),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(17),
            border: Border.all(
              color: isSelected ? AppColors.teal : AppColors.border,
            ),
          ),
          child: Row(
            children: [
              Icon(
                isSelected ? Icons.equalizer_rounded : Icons.play_arrow_rounded,
                color: AppColors.teal,
                size: 21,
              ),
              const SizedBox(width: 10),
              Text(
                number.toString().padLeft(2, '0'),
                style: const TextStyle(
                  color: AppColors.muted,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Text(
                  lesson.title,
                  style: TextStyle(
                    color: AppColors.ink,
                    fontSize: 13,
                    fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                  ),
                ),
              ),
              if (isSelected)
                const Text(
                  'DIPUTAR',
                  style: TextStyle(
                    color: AppColors.teal,
                    fontSize: 9,
                    letterSpacing: 0.8,
                    fontWeight: FontWeight.w800,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
