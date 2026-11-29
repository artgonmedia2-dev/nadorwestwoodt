import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:nador_mobile/core/constants/api_constants.dart';

class CacheInterceptor extends Interceptor {
  static const String cacheBoxName = 'api_cache_box';

  // Lazy-initialized box to avoid race conditions from multiple openBox calls
  Box? _box;

  Future<Box> _getBox() async {
    if (_box != null && _box!.isOpen) return _box!;
    _box = await Hive.openBox(cacheBoxName);
    return _box!;
  }

  // Stale-while-revalidate config
  final Map<String, Duration> _cacheDurations = {
    ApiConstants.products: const Duration(minutes: 5),
    ApiConstants.categories: const Duration(hours: 1),
  };

  // Paths that should never be cached (e.g. cart, orders, profile PII)
  final List<String> _noCachePaths = [
    ApiConstants.quoteCart,
    ApiConstants.cart,
    ApiConstants.orders,
    ApiConstants.quoteOrders,
    ApiConstants.profile, // Never cache user PII (name, email, phone) in plaintext
  ];

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    // Only cache GET requests
    if (options.method.toUpperCase() != 'GET') {
      _invalidateRelatedCache(options.path);
      return handler.next(options);
    }

    // Bypass cache for dynamic paths that should always be fresh
    if (_noCachePaths.any((p) => options.path.contains(p))) {
      return handler.next(options);
    }

    final cacheKey = _getCacheKey(options);
    try {
      final box = await _getBox();
      final cacheData = box.get(cacheKey);

      if (cacheData != null && cacheData is Map) {
        final map = Map<String, dynamic>.from(cacheData);
        final timestamp = (map['timestamp'] as num?)?.toInt() ?? 0;
        final data = map['data'];
        final saveTime = DateTime.fromMillisecondsSinceEpoch(timestamp);

        final cacheDuration = _getCacheDurationForPath(options.path);

        if (DateTime.now().difference(saveTime) < cacheDuration) {
          if (kDebugMode) {
            debugPrint('CacheInterceptor: Returning fresh cache for ${options.path}');
          }
          final response = Response(
            requestOptions: options,
            data: data,
            statusCode: 200,
          );
          return handler.resolve(response);
        }
      }
    } catch (e) {
      if (kDebugMode) debugPrint('Cache read error: $e');
    }

    options.extra['cacheKey'] = cacheKey;
    super.onRequest(options, handler);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) async {
    final cacheKey = response.requestOptions.extra['cacheKey'];

    if (cacheKey != null && response.statusCode == 200) {
      try {
        final box = await _getBox();
        await box.put(cacheKey, {
          'timestamp': DateTime.now().millisecondsSinceEpoch,
          'data': response.data,
        });
      } catch (e) {
        if (kDebugMode) debugPrint('Cache write error: $e');
      }
    }

    super.onResponse(response, handler);
  }

  String _getCacheKey(RequestOptions options) {
    if (options.queryParameters.isEmpty) return options.uri.toString();
    final sortedParams = Map.fromEntries(
      options.queryParameters.entries.toList()..sort((a, b) => a.key.compareTo(b.key)),
    );
    return '${options.uri.origin}${options.uri.path}?$sortedParams';
  }

  Duration _getCacheDurationForPath(String path) {
    for (final entry in _cacheDurations.entries) {
      if (path.contains(entry.key)) {
        return entry.value;
      }
    }
    return const Duration(minutes: 1);
  }

  void _invalidateRelatedCache(String path) async {
    try {
      final box = await _getBox();
      if (path.contains(ApiConstants.profile)) {
        final keysToRemove = box.keys
            .where((k) => k.toString().contains(ApiConstants.profile))
            .toList();
        await box.deleteAll(keysToRemove);
      }
    } catch (e) {
      if (kDebugMode) debugPrint('Cache invalidation error: $e');
    }
  }
}
