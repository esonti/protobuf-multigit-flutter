import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/video_provider.dart';
import '../providers/statistics_provider.dart';
import '../generated/media/v1/media.pb.dart';

class VideoPlayerScreen extends StatefulWidget {
  const VideoPlayerScreen({super.key});

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  StreamFormat? selectedFormat;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final videoProvider = context.read<VideoProvider>();
      final video = videoProvider.currentVideo;
      
      if (video != null && video.availableFormats.isNotEmpty) {
        selectedFormat = video.availableFormats.first;
        videoProvider.setStreamFormat(selectedFormat!);
        _loadStatistics();
      }
    });
  }

  void _loadStatistics() {
    final videoProvider = context.read<VideoProvider>();
    final statisticsProvider = context.read<StatisticsProvider>();
    
    if (videoProvider.currentVideo != null && selectedFormat != null) {
      statisticsProvider.loadStatistics(
        videoProvider.currentVideo!.id,
        selectedFormat!,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Video Player'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Consumer2<VideoProvider, StatisticsProvider>(
        builder: (context, videoProvider, statisticsProvider, child) {
          final video = videoProvider.currentVideo;
          
          if (video == null) {
            return const Center(
              child: Text('No video selected'),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Video Info
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          video.title,
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          video.description,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Duration: ${_formatDuration(video.durationSeconds)}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ),
                
                const SizedBox(height: 16),
                
                // Video Player Placeholder
                Container(
                  height: 200,
                  decoration: BoxDecoration(
                    color: Colors.black87,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.play_circle_fill,
                          size: 64,
                          color: Colors.white,
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Video Player\n(Mock Implementation)',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                ),
                
                const SizedBox(height: 16),
                
                // Controls
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Stream Format',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<StreamFormat>(
                          value: selectedFormat,
                          items: video.availableFormats.map((format) {
                            return DropdownMenuItem(
                              value: format,
                              child: Text(
                                format.name.replaceAll('STREAM_FORMAT_', ''),
                              ),
                            );
                          }).toList(),
                          onChanged: (StreamFormat? newFormat) {
                            if (newFormat != null) {
                              setState(() {
                                selectedFormat = newFormat;
                              });
                              videoProvider.setStreamFormat(newFormat);
                              _loadStatistics();
                            }
                          },
                          decoration: const InputDecoration(
                            border: OutlineInputBorder(),
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                          ),
                        ),
                        
                        const SizedBox(height: 16),
                        
                        // Like/Unlike Buttons
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () async {
                                  final success = await videoProvider.recordLike();
                                  if (success) {
                                    _loadStatistics();
                                    if (mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text('Like recorded!'),
                                          backgroundColor: Colors.green,
                                        ),
                                      );
                                    }
                                  }
                                },
                                icon: const Icon(Icons.thumb_up),
                                label: const Text('Like'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green,
                                  foregroundColor: Colors.white,
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () async {
                                  final success = await videoProvider.recordUnlike();
                                  if (success) {
                                    _loadStatistics();
                                    if (mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text('Unlike recorded!'),
                                          backgroundColor: Colors.orange,
                                        ),
                                      );
                                    }
                                  }
                                },
                                icon: const Icon(Icons.thumb_down),
                                label: const Text('Unlike'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.orange,
                                  foregroundColor: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                
                const SizedBox(height: 16),
                
                // Statistics
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Statistics',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 16),
                        
                        if (statisticsProvider.isLoading)
                          const Center(child: CircularProgressIndicator())
                        else if (statisticsProvider.error != null)
                          Center(
                            child: Text(
                              statisticsProvider.error!,
                              style: const TextStyle(color: Colors.red),
                            ),
                          )
                        else if (statisticsProvider.currentStatistics != null) ...[
                          Row(
                            children: [
                              Expanded(
                                child: _StatCard(
                                  title: 'Likes',
                                  value: statisticsProvider.currentStatistics!.likeCount.toString(),
                                  color: Colors.green,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: _StatCard(
                                  title: 'Unlikes',
                                  value: statisticsProvider.currentStatistics!.unlikeCount.toString(),
                                  color: Colors.orange,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Last updated: ${_formatTimestamp(statisticsProvider.currentStatistics!.lastUpdated)}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ] else
                          const Center(child: Text('No statistics available')),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  String _formatDuration(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '${minutes}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  String _formatTimestamp(timestamp) {
    // Mock timestamp formatting - in real implementation, convert protobuf timestamp
    return DateTime.now().toString().substring(0, 19);
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
