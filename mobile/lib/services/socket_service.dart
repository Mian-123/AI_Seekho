import 'dart:async';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import '../core/constants.dart';

class SocketService {
  static final SocketService _instance = SocketService._internal();
  factory SocketService() => _instance;
  SocketService._internal();

  IO.Socket? _socket;
  String? socketId;

  final _agentStepController =
      StreamController<Map<String, dynamic>>.broadcast();
  final _pipelineCompleteController =
      StreamController<Map<String, dynamic>>.broadcast();
  final _providerFoundController =
      StreamController<Map<String, dynamic>>.broadcast();

  Stream<Map<String, dynamic>> get agentStepStream =>
      _agentStepController.stream;
  Stream<Map<String, dynamic>> get pipelineCompleteStream =>
      _pipelineCompleteController.stream;
  Stream<Map<String, dynamic>> get providerFoundStream =>
      _providerFoundController.stream;

  bool get isConnected => _socket?.connected ?? false;

  void connect() {
    if (_socket != null && _socket!.connected) return;

    _socket = IO.io(
      '${AppConstants.socketUrl}/agent-trace',
      IO.OptionBuilder()
          .setTransports(['websocket', 'polling'])
          .disableAutoConnect()
          .build(),
    );

    _socket!.onConnect((_) {
      socketId = _socket!.id;
      print('[Socket] Connected: $socketId');
    });

    _socket!.onDisconnect((_) => print('[Socket] Disconnected'));

    _socket!.on('agent:step:start', (data) {
      if (!_agentStepController.isClosed) {
        _agentStepController.add({'type': 'start', 'data': data});
      }
    });

    _socket!.on('agent:step:complete', (data) {
      if (!_agentStepController.isClosed) {
        _agentStepController.add({'type': 'complete', 'data': data});
      }
    });

    _socket!.on('agent:pipeline:complete', (data) {
      if (!_pipelineCompleteController.isClosed) {
        _pipelineCompleteController.add(
            data is Map ? Map<String, dynamic>.from(data) : {});
      }
    });

    _socket!.on('agent:error', (data) {
      if (!_agentStepController.isClosed) {
        _agentStepController.add({'type': 'error', 'data': data});
      }
    });

    _socket!.connect();
  }

  void disconnect() {
    _socket?.disconnect();
    _socket = null;
  }
}
