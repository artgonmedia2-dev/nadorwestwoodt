import 'package:flutter/foundation.dart';
import 'package:nador_mobile/core/local/hive_service.dart';

class SyncOperation {
  final String id;
  final String endpoint;
  final String method;
  final Map<String, dynamic>? body;
  final int timestamp;
  int retryCount;

  SyncOperation({
    required this.id,
    required this.endpoint,
    required this.method,
    this.body,
    required this.timestamp,
    this.retryCount = 0,
  });

  Map<dynamic, dynamic> toMap() {
    return {
      'id': id,
      'endpoint': endpoint,
      'method': method,
      'body': body,
      'timestamp': timestamp,
      'retry_count': retryCount,
    };
  }

  factory SyncOperation.fromMap(Map<dynamic, dynamic> map) {
    return SyncOperation(
      id: map['id'] as String,
      endpoint: map['endpoint'] as String,
      method: map['method'] as String,
      body: map['body'] != null ? Map<String, dynamic>.from(map['body'] as Map) : null,
      timestamp: map['timestamp'] as int,
      retryCount: map['retry_count'] as int? ?? 0,
    );
  }
}

class SyncQueue {
  /// Add an operation to the pending queue
  Future<void> enqueue(SyncOperation operation) async {
    final box = HiveService.getPendingSyncBox();
    await box.put(operation.id, operation.toMap());
    if (kDebugMode) {
      debugPrint('SyncQueue: Operation enqueued ${operation.endpoint}');
    }
  }

  /// Remove an operation from the queue
  Future<void> dequeue(String id) async {
    final box = HiveService.getPendingSyncBox();
    await box.delete(id);
  }

  /// Get all pending operations ordered by timestamp (FIFO)
  List<SyncOperation> getPendingOperations() {
    final box = HiveService.getPendingSyncBox();
    final operations = box.values.map((map) => SyncOperation.fromMap(map)).toList();
    
    // Sort oldest first
    operations.sort((a, b) => a.timestamp.compareTo(b.timestamp));
    
    // Filter out operations older than 24 hours (86400000 ms)
    final now = DateTime.now().millisecondsSinceEpoch;
    final validOperations = operations.where((op) => (now - op.timestamp) <= 86400000).toList();
    
    // Cleanup expired operations from box
    final expiredOps = operations.where((op) => (now - op.timestamp) > 86400000);
    for (var op in expiredOps) {
      dequeue(op.id);
    }

    return validOperations;
  }

  /// Update retry count for an operation
  Future<void> updateRetryCount(String id, int currentCount) async {
    final box = HiveService.getPendingSyncBox();
    final map = box.get(id);
    if (map != null) {
      final op = SyncOperation.fromMap(map);
      op.retryCount = currentCount;
      await box.put(id, op.toMap());
    }
  }
}
