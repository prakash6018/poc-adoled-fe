import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../models/media_item.dart';
import '../services/device_service.dart';
import '../services/media_service.dart';

class AdsPlayerScreen extends StatefulWidget {
  const AdsPlayerScreen({super.key, required this.country, required this.city});

  final String country;
  final String city;

  @override
  State<AdsPlayerScreen> createState() => _AdsPlayerScreenState();
}

class _AdsPlayerScreenState extends State<AdsPlayerScreen> {
  final MediaService _mediaService = MediaService();
  final DeviceService _deviceService = DeviceService();

  late Future<List<MediaItem>> _futureMedias;

  @override
  void initState() {
    super.initState();
    _registerDeviceNonBlocking();
    _futureMedias = _mediaService.fetchByLocation(
      country: widget.country,
      city: widget.city,
    );
  }

  void _registerDeviceNonBlocking() async {
    try {
      await _deviceService.registerDevice(
        country: widget.country,
        city: widget.city,
      );
      // ignore: avoid_print
      print('Device registered');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Registration failed (non-blocking): $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ads Player')),
      body: FutureBuilder<List<MediaItem>>(
        future: _futureMedias,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text('Failed to load ads: ${snapshot.error}'),
              ),
            );
          }
          final items = snapshot.data ?? const <MediaItem>[];
          if (items.isEmpty) {
            return const Center(child: Text('No ads available for this location.'));
          }
          return ListView.builder(
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              final mime = item.mime ?? '';
              final url = item.fileUrl ?? '';
              if (mime.startsWith('video/') && url.isNotEmpty) {
                return _VideoItem(url: url, title: item.title);
              } else if (mime.startsWith('image/') && url.isNotEmpty) {
                return _ImageItem(url: url, title: item.title);
              }
              return ListTile(
                title: Text(item.title),
                subtitle: Text('Unsupported or missing media: ${item.mime ?? 'unknown'}'),
              );
            },
          );
        },
      ),
    );
  }
}

class _ImageItem extends StatelessWidget {
  const _ImageItem({required this.url, required this.title});

  final String url;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AspectRatio(
          aspectRatio: 16 / 9,
          child: Image.network(url, fit: BoxFit.cover),
        ),
        ListTile(title: Text(title), subtitle: const Text('Image')),
      ],
    );
  }
}

class _VideoItem extends StatefulWidget {
  const _VideoItem({required this.url, required this.title});

  final String url;
  final String title;

  @override
  State<_VideoItem> createState() => _VideoItemState();
}

class _VideoItemState extends State<_VideoItem> {
  late VideoPlayerController _controller;
  Future<void>? _init;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.networkUrl(Uri.parse(widget.url));
    _init = _controller.initialize().then((_) {
      if (mounted) setState(() {});
      _controller.setLooping(true);
      // On web, mute before playing to satisfy autoplay policies
      try {
        _controller.setVolume(0.0);
      } catch (_) {}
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FutureBuilder(
          future: _init,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const AspectRatio(
                aspectRatio: 16 / 9,
                child: Center(child: CircularProgressIndicator()),
              );
            }
            return AspectRatio(
              aspectRatio: _controller.value.aspectRatio == 0
                  ? 16 / 9
                  : _controller.value.aspectRatio,
              child: VideoPlayer(_controller),
            );
          },
        ),
        ListTile(title: Text(widget.title), subtitle: const Text('Video')),
      ],
    );
  }
}


