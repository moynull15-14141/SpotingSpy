import 'package:hive/hive.dart';
import 'package:logger/logger.dart';
import 'dart:convert';

/// Cache entry with timestamp for expiration management
class CacheEntry {
  final String key;
  final dynamic data;
  final DateTime timestamp;
  final Duration? ttl; // Time to live

  CacheEntry({
    required this.key,
    required this.data,
    required this.timestamp,
    this.ttl,
  });

  bool get isExpired {
    if (ttl == null) return false;
    return DateTime.now().difference(timestamp) > ttl!;
  }

  Map<String, dynamic> toJson() => {
        'key': key,
        'data': data,
        'timestamp': timestamp.toIso8601String(),
        'ttl': ttl?.inSeconds,
      };

  String toJsonString() => jsonEncode(toJson());

  static CacheEntry? fromJsonString(String jsonString) {
    try {
      final json = jsonDecode(jsonString) as Map<String, dynamic>;
      return CacheEntry(
        key: json['key'] as String,
        data: json['data'],
        timestamp: DateTime.parse(json['timestamp'] as String),
        ttl: json['ttl'] != null ? Duration(seconds: json['ttl'] as int) : null,
      );
    } catch (e) {
      return null;
    }
  }
}

/// CacheService for managing API response caching with Hive
class CacheService {
  static const String _cacheBoxName = 'api_cache';
  static const Duration _defaultTTL =
      Duration(hours: 6); // 6 hour default cache

  late Box<dynamic> _cacheBox;
  final Logger _logger = Logger();
  bool _isInitialized = false;
  bool _isInitializing = false;

  /// Initialize the cache service (only call once)
  Future<void> initialize() async {
    // Prevent multiple concurrent initializations
    if (_isInitialized) return;
    if (_isInitializing) {
      // Wait for ongoing initialization
      int retries = 0;
      while (_isInitializing && retries < 50) {
        await Future.delayed(const Duration(milliseconds: 100));
        retries++;
      }
      return;
    }

    _isInitializing = true;

    try {
      // Check if box is already open
      if (Hive.isBoxOpen(_cacheBoxName)) {
        _cacheBox = Hive.box(_cacheBoxName);
      } else {
        _cacheBox = await Hive.openBox(_cacheBoxName);
      }
      _isInitialized = true;
      _logger.i('CacheService initialized successfully');
    } catch (e) {
      _logger.e('Error initializing CacheService: $e');
      _isInitializing = false;
      rethrow;
    }

    _isInitializing = false;
  }

  /// Save data to cache with optional TTL
  Future<void> set(
    String key,
    dynamic data, {
    Duration? ttl,
  }) async {
    // Only cache if initialized
    if (!_isInitialized) {
      // Try to initialize if not already
      try {
        await initialize();
      } catch (e) {
        _logger.w('Cache not available, skipping set operation for key: $key');
        return;
      }
    }

    try {
      final entry = CacheEntry(
        key: key,
        data: data,
        timestamp: DateTime.now(),
        ttl: ttl ?? _defaultTTL,
      );

      // Store as JSON string to avoid Hive type registration issues
      await _cacheBox.put(key, entry.toJsonString());
      _logger.d(
          'Cached: $key (TTL: ${ttl?.inMinutes ?? _defaultTTL.inMinutes} minutes)');
    } catch (e) {
      _logger.w('Error saving to cache for key $key: $e');
    }
  }

  /// Retrieve data from cache if not expired
  dynamic get(String key) {
    if (!_isInitialized) {
      _logger.d('Cache not initialized, skipping retrieval for: $key');
      return null;
    }

    try {
      final rawValue = _cacheBox.get(key);

      if (rawValue == null) {
        _logger.d('Cache miss: $key');
        return null;
      }

      // Deserialize from JSON string
      CacheEntry? entry;
      if (rawValue is String) {
        entry = CacheEntry.fromJsonString(rawValue);
      } else if (rawValue is CacheEntry) {
        entry = rawValue;
      }

      if (entry == null) {
        _logger.w('Cache deserialize failed: $key');
        return null;
      }

      if (entry.isExpired) {
        _logger.d('Cache expired: $key');
        try {
          _cacheBox.delete(key);
        } catch (e) {
          _logger.w('Error deleting expired entry: $e');
        }
        return null;
      }

      _logger.d('Cache hit: $key');
      return entry.data;
    } catch (e) {
      _logger.w('Error retrieving from cache for key $key: $e');
      return null;
    }
  }

  /// Check if key exists and is not expired
  bool exists(String key) {
    return get(key) != null;
  }

  /// Remove specific cache entry
  Future<void> remove(String key) async {
    if (!_isInitialized) return;

    try {
      await _cacheBox.delete(key);
      _logger.d('Removed cache: $key');
    } catch (e) {
      _logger.w('Error removing cache for key $key: $e');
    }
  }

  /// Clear all cache
  Future<void> clearAll() async {
    if (!_isInitialized) return;

    try {
      await _cacheBox.clear();
      _logger.i('All cache cleared');
    } catch (e) {
      _logger.w('Error clearing cache: $e');
    }
  }

  /// Clear expired entries
  Future<void> clearExpired() async {
    if (!_isInitialized) return;

    try {
      final keysToDelete = <String>[];

      for (final key in _cacheBox.keys) {
        final rawValue = _cacheBox.get(key);

        CacheEntry? entry;
        if (rawValue is String) {
          entry = CacheEntry.fromJsonString(rawValue);
        } else if (rawValue is CacheEntry) {
          entry = rawValue;
        }

        if (entry != null && entry.isExpired) {
          keysToDelete.add(key as String);
        }
      }

      for (final key in keysToDelete) {
        await _cacheBox.delete(key);
      }

      _logger.i('Cleared ${keysToDelete.length} expired entries');
    } catch (e) {
      _logger.w('Error clearing expired entries: $e');
    }
  }

  /// Get cache size info
  Map<String, dynamic> getCacheInfo() {
    if (!_isInitialized) return {'error': 'Not initialized'};

    try {
      int expires = 0;
      int valid = 0;

      for (final rawValue in _cacheBox.values) {
        CacheEntry? entry;

        if (rawValue is String) {
          entry = CacheEntry.fromJsonString(rawValue);
        } else if (rawValue is CacheEntry) {
          entry = rawValue;
        }

        if (entry != null) {
          entry.isExpired ? expires++ : valid++;
        } else {
          valid++;
        }
      }

      return {
        'total': _cacheBox.length,
        'valid': valid,
        'expired': expires,
      };
    } catch (e) {
      return {'error': e.toString()};
    }
  }
}
