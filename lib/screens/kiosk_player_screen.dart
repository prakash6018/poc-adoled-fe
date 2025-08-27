import 'dart:async';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../services/device_service.dart';
import '../services/media_service.dart';
import '../models/media_item.dart';
import '../core/config.dart';

class VideoPlayerWidget extends StatefulWidget {
  const VideoPlayerWidget({super.key});

  @override
  State<VideoPlayerWidget> createState() => _VideoPlayerWidgetState();
}

class _VideoPlayerWidgetState extends State<VideoPlayerWidget>
    with WidgetsBindingObserver {
  VideoPlayerController? _controller;
  List<MediaItem> _videos = const <MediaItem>[];
  int _currentIndex = 0;
  bool _isLoading = true;
  String _errorMessage = '';
  Timer? _refreshTimer;
  Timer? _retryTimer;
  bool _isInitializing = false;
  final DeviceService _deviceService = DeviceService();
  final MediaService _mediaService = MediaService();
  
  // Refresh ads every 30 minutes
  static const Duration _refreshInterval = Duration(minutes: 30);
  
  // Retry failed requests after 5 minutes
  static const Duration _retryInterval = Duration(minutes: 5);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializePlayer();
    _setupPeriodicRefresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller?.dispose();
    _refreshTimer?.cancel();
    _retryTimer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Resume video playback when app comes back to foreground
      _controller?.play();
    } else if (state == AppLifecycleState.paused) {
      // Pause video when app goes to background
      _controller?.pause();
    }
  }

  void _setupPeriodicRefresh() {
    _refreshTimer = Timer.periodic(_refreshInterval, (_) {
      _refreshAds();
    });
  }

  Future<void> _initializePlayer() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      // Register device (non-blocking intentionally for kiosk resilience)
      // Fire and forget registration with default location
      // ignore: unawaited_futures
      _deviceService.registerDevice(country: defaultCountry, city: defaultCity);
      
      // Fetch medias by location and filter to videos
      final medias = await _mediaService.fetchByLocation(country: defaultCountry, city: defaultCity);
      final videos = medias.where((m) => (m.mime ?? '').startsWith('video/') && (m.fileUrl ?? '').isNotEmpty).toList();
      
      if (videos.isEmpty) {
        setState(() {
          _errorMessage = 'No video ads available';
          _isLoading = false;
        });
        _scheduleRetry();
        return;
      }
      _videos = videos;
      _currentIndex = 0;
      await _loadCurrentVideo();
      
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to load ads: ${e.toString()}';
        _isLoading = false;
      });
      _scheduleRetry();
    }
  }

  void _scheduleRetry() {
    _retryTimer?.cancel();
    _retryTimer = Timer(_retryInterval, () {
      print('Retrying to fetch ads...');
      _initializePlayer();
    });
  }

  Future<void> _refreshAds() async {
    try {
      print('Refreshing ads...');
      final medias = await _mediaService.fetchByLocation(country: defaultCountry, city: defaultCity);
      final videos = medias.where((m) => (m.mime ?? '').startsWith('video/') && (m.fileUrl ?? '').isNotEmpty).toList();
      
      if (videos.isNotEmpty) {
        final previousLength = _videos.length;
        _videos = videos;
        if (previousLength != _videos.length) {
          _currentIndex = 0;
          await _loadCurrentVideo();
        }
      }
    } catch (e) {
      print('Failed to refresh ads: $e');
      // Continue playing current ads if refresh fails
    }
  }

  Future<void> _loadCurrentVideo() async {
    if (_videos.isEmpty) return;
    
    if (_isInitializing) return;
    _isInitializing = true;

    try {
      // Dispose previous controller
      await _controller?.dispose();

      final current = _videos[_currentIndex];
      final videoUrl = current.fileUrl!;
      print('Loading video: ${current.title} - $videoUrl');

      _controller = VideoPlayerController.networkUrl(Uri.parse(videoUrl));
      
      await _controller!.initialize();
      
      _controller!.addListener(_videoPlayerListener);
      
      setState(() {
        _isLoading = false;
        _errorMessage = '';
      });
      
      // Start playing; on web, ensure muted to satisfy autoplay policies
      try {
        await _controller!.setVolume(0.0);
      } catch (_) {}
      await _controller!.play();
      
    } catch (e) {
      print('Error loading video: $e');
      setState(() {
        _errorMessage = 'Error playing video: ${e.toString()}';
        _isLoading = false;
      });
      
      // Try next video after a delay
      Timer(const Duration(seconds: 3), _playNext);
    } finally {
      _isInitializing = false;
    }
  }

  void _videoPlayerListener() {
    if (_controller == null) return;
    
    // When video finishes, play next
    if (_controller!.value.position >= _controller!.value.duration) {
      _playNext();
    }
    
    // Handle errors
    if (_controller!.value.hasError) {
      print('Video player error: ${_controller!.value.errorDescription}');
      _playNext();
    }
  }

  void _playNext() {
    if (_videos.isEmpty) return;
    
    print('Playing next video...');
    _currentIndex = (_currentIndex + 1) % _videos.length;
    _loadCurrentVideo();
  }

  

  Widget _buildVideoPlayer() {
    if (_controller == null || !_controller!.value.isInitialized) {
      return const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
        ),
      );
    }

    return GestureDetector(
      onTap: () {
        // Toggle play/pause on tap (for testing, remove in production kiosk)
        if (_controller!.value.isPlaying) {
          _controller!.pause();
        } else {
          _controller!.play();
        }
      },
      onDoubleTap: _playNext, // Double tap to skip (for testing)
      child: Stack(
        children: [
          Center(
            child: AspectRatio(
              aspectRatio: _controller!.value.aspectRatio,
              child: VideoPlayer(_controller!),
            ),
          ),
          // Ad info overlay (optional, can be removed for full kiosk mode)
          if (_videos.isNotEmpty)
            Positioned(
              bottom: 20,
              left: 20,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _videos[_currentIndex].title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '${_currentIndex + 1} of ${_videos.length}',
                      style: const TextStyle(
                        color: Colors.white60,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.error_outline,
            size: 64,
            color: Colors.red,
          ),
          const SizedBox(height: 16),
          Text(
            _errorMessage,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _initializePlayer,
            child: const Text('Retry'),
          ),
          if (_retryTimer?.isActive == true) ...[
            const SizedBox(height: 16),
            const Text(
              'Auto retry in progress...',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 14,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
          ),
          SizedBox(height: 16),
          Text(
            'Loading ads...',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return _buildLoadingState();
    }

    if (_errorMessage.isNotEmpty) {
      return _buildErrorState();
    }

    return _buildVideoPlayer();
  }
}