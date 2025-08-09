import 'package:grpc/grpc.dart';
import '../generated/media/v1/media.pbgrpc.dart';
import '../generated/timestamp/v1/timestamp.pbgrpc.dart';

class GrpcClient {
  late ClientChannel _mediaChannel;
  late ClientChannel _timestampChannel;
  late MediaStreamingServiceClient _mediaClient;
  late TimestampServiceClient _timestampClient;

  GrpcClient() {
    _initializeClients();
  }

  void _initializeClients() {
    // Initialize media service client
    _mediaChannel = ClientChannel(
      'localhost',
      port: 50052,
      options: const ChannelOptions(
        credentials: ChannelCredentials.insecure(),
      ),
    );
    _mediaClient = MediaStreamingServiceClient(_mediaChannel);

    // Initialize timestamp service client
    _timestampChannel = ClientChannel(
      'localhost',
      port: 50051,
      options: const ChannelOptions(
        credentials: ChannelCredentials.insecure(),
      ),
    );
    _timestampClient = TimestampServiceClient(_timestampChannel);
  }

  MediaStreamingServiceClient get mediaClient => _mediaClient;
  TimestampServiceClient get timestampClient => _timestampClient;

  void dispose() {
    _mediaChannel.shutdown();
    _timestampChannel.shutdown();
  }
}
