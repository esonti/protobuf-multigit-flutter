import 'package:flutter/material.dart';
import '../generated/media/v1/media.pb.dart';
import '../services/grpc_client.dart';

class VideoProvider extends ChangeNotifier {
  final GrpcClient _grpcClient;
  List<Video> _videos = [];
  Video? _currentVideo;
  StreamFormat _currentStreamFormat = StreamFormat.STREAM_FORMAT_HLS;
  bool _isLoading = false;
  String? _error;

  VideoProvider(this._grpcClient);

  List<Video> get videos => _videos;
  Video? get currentVideo => _currentVideo;
  StreamFormat get currentStreamFormat => _currentStreamFormat;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadVideos() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final request = ListVideosRequest()
        ..limit = 50
        ..offset = 0;

      final response = await _grpcClient.mediaClient.listVideos(request);
      _videos = response.videos;
    } catch (e) {
      _error = 'Failed to load videos: $e';
    }

    _isLoading = false;
    notifyListeners();
  }

  void selectVideo(Video video) {
    _currentVideo = video;
    notifyListeners();
  }

  void setStreamFormat(StreamFormat format) {
    _currentStreamFormat = format;
    notifyListeners();
  }

  Future<String?> getStreamUrl() async {
    if (_currentVideo == null) return null;

    try {
      final request = GetStreamUrlRequest()
        ..videoId = _currentVideo!.id
        ..format = _currentStreamFormat
        ..quality = 'auto';

      final response = await _grpcClient.mediaClient.getStreamUrl(request);
      return response.success ? response.streamUrl : null;
    } catch (e) {
      _error = 'Failed to get stream URL: $e';
      notifyListeners();
      return null;
    }
  }

  Future<bool> recordLike() async {
    if (_currentVideo == null) return false;

    try {
      final request = RecordLikeRequest()
        ..videoId = _currentVideo!.id
        ..streamFormat = _currentStreamFormat
        ..userId = 'flutter-user';

      final response = await _grpcClient.mediaClient.recordLike(request);
      return response.success;
    } catch (e) {
      _error = 'Failed to record like: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> recordUnlike() async {
    if (_currentVideo == null) return false;

    try {
      final request = RecordUnlikeRequest()
        ..videoId = _currentVideo!.id
        ..streamFormat = _currentStreamFormat
        ..userId = 'flutter-user';

      final response = await _grpcClient.mediaClient.recordUnlike(request);
      return response.success;
    } catch (e) {
      _error = 'Failed to record unlike: $e';
      notifyListeners();
      return false;
    }
  }
}
