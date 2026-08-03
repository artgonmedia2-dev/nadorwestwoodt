class ImageUtils {
  static String getFullUrl(String? raw) {
    if (raw == null || raw.isEmpty) return '';
    
    const baseUrl = 'https://nadorwestwood.com';
    
    // Already a full URL
    if (raw.startsWith('http')) return raw;
    
    // Laravel storage paths: "products/image.jpg" or "/storage/products/image.jpg"
    final cleaned = raw.replaceAll(RegExp(r'^/+'), '');
    
    if (cleaned.startsWith('storage/')) {
      return '$baseUrl/$cleaned';
    }
    
    return '$baseUrl/storage/$cleaned';
  }
}
