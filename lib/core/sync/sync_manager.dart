import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:nador_mobile/core/network/network_info.dart';
import 'package:nador_mobile/core/sync/sync_queue.dart';

class SyncManager {
  final NetworkInfo _networkInfo;
  final SyncQueue _syncQueue;
  final Dio _dio;
  
  StreamSubscription? _connectivitySubscription;
  bool _isProcessing = false;

  SyncManager(this._networkInfo, this._syncQueue, this._dio) {
    _initConnectivityListener();
  }

  void _initConnectivityListener() {
    _connectivitySubscription = _networkInfo.onConnectivityChanged.listen((results) {
      if (results.contains(ConnectivityResult.wifi) || 
          results.contains(ConnectivityResult.mobile) ||
          results.contains(ConnectivityResult.ethernet)) {
        // We are online, process the queue!
        processQueue();
      }
    });
  }

  Future<void> processQueue() async {
    if (_isProcessing) return;
    
    final operations = _syncQueue.getPendingOperations();
    if (operations.isEmpty) return;

    if (kDebugMode) {
      debugPrint('SyncManager: Processing ${operations.length} pending operations');
    }

    _isProcessing = true;

    for (var operation in operations) {
      try {
        await _executeOperation(operation);
        // On success, dequeue
        await _syncQueue.dequeue(operation.id);
      } on DioException catch (e) {
        final statusCode = e.response?.statusCode;
        
        if (statusCode == 409) {
          // Conflict. Usually requires user choice. For now, mark as failed/dequeue.
          // Or implement a callback to UI.
          await _syncQueue.dequeue(operation.id);
        } else if (statusCode == 404 || statusCode == 400 || statusCode == 422) {
          // Client errors, probably won't succeed on retry -> discard
          await _syncQueue.dequeue(operation.id);
        } else {
          // 5xx or Network error -> Retry later
          if (operation.retryCount >= 5) {
            await _syncQueue.dequeue(operation.id); // Max retries exceeded
          } else {
            // Wait with backoff before continuing queue processing
            await _syncQueue.updateRetryCount(operation.id, operation.retryCount + 1);
            await Future.delayed(Duration(seconds: 2 * operation.retryCount));
          }
        }
      } catch (e) {
        // Unknown error, try again next time unless max retries exceeded
        if (operation.retryCount >= 5) {
          await _syncQueue.dequeue(operation.id);
        } else {
          await _syncQueue.updateRetryCount(operation.id, operation.retryCount + 1);
        }
      }
    }

    _isProcessing = false;
  }

  Future<Response> _executeOperation(SyncOperation op) async {
    final options = Options(
      method: op.method,
      headers: {
        // Prevent duplicate server-side processing on retries
        'Idempotency-Key': op.id,
      },
    );
    return await _dio.request(
      op.endpoint,
      data: op.body,
      options: options,
    );
  }

  void dispose() {
    _connectivitySubscription?.cancel();
  }
}
