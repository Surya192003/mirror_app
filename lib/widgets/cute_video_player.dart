import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class CuteVideoPlayer extends StatefulWidget {
  const CuteVideoPlayer({super.key});

  @override
  State<CuteVideoPlayer> createState() => _CuteVideoPlayerState();
}

class _CuteVideoPlayerState extends State<CuteVideoPlayer> {
  late VideoPlayerController _controller;

  @override
  void initState() {
    super.initState();
    // Using a sample fallback premium placeholder mp4 asset stream
    _controller = VideoPlayerController.networkUrl(
      Uri.parse('https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4')
    )..initialize().then((_) {
        setState(() {});
        _controller.setLooping(true);
        _controller.play();
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(title: const Text('Calm Dynamic Stream'), backgroundColor: Colors.transparent),
      body: Center(
        child: _controller.value.isInitialized
            ? AspectRatio(
                aspectRatio: _controller.value.aspectRatio,
                child: VideoPlayer(_controller),
              )
            : const CircularProgressIndicator(),
      ),
    );
  }
}