import 'package:flutter/material.dart';
import '../generated/media/v1/media.pb.dart';
import '../generated/statistics/v1/statistics.pb.dart';
import '../services/grpc_client.dart';

class StatisticsProvider extends ChangeNotifier {
  final GrpcClient _grpcClient;
  VideoStatisticsSummary? _currentStatistics;
  bool _isLoading = false;
  String? _error;

  StatisticsProvider(this._grpcClient);

  VideoStatisticsSummary? get currentStatistics => _currentStatistics;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadStatistics(String videoId, StreamFormat format) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final request = GetVideoStatisticsRequest()
        ..videoId = videoId
        ..streamFormat = format;

      final response = await _grpcClient.mediaClient.getVideoStatistics(request);
      
      if (response.success) {
        _currentStatistics = response.summary;
      } else {
        _error = response.errorMessage;
      }
    } catch (e) {
      _error = 'Failed to load statistics: $e';
    }

    _isLoading = false;
    notifyListeners();
  }

  void clearStatistics() {
    _currentStatistics = null;
    notifyListeners();
  }
}
