class Cache {
  final Map<String, dynamic> cache = {};

  int cacheHit = 0;
  int cacheMiss = 0;

  dynamic get(String key) {
    final value = cache[key];

    if (value != null) {
      cacheHit++;
    } else {
      cacheMiss++;
    }
    return value;
  }

  void set(String key, dynamic value) {
    cache[key] = value;
  }

  void clear() {
    cache.clear();
  }
}
