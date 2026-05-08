class ApiConstants {
  static const String baseUrl = 'http://localhost:32773';
  static const String apiVersion = 'V1';
  static const String apiBase = '$baseUrl/rest/$apiVersion';
  // Magento media URL - use pub/media which is standard for Magento
  static const String mediaUrl = '$baseUrl/pub/media';
  static const String pubMediaUrl = '$baseUrl/pub/media';

  // Placeholder image service for development
  static const String placeholderImageUrl = 'https://picsum.photos/seed';

  // Customer authentication endpoints
  static const String login = '$apiBase/integration/customer/token';
  static const String register = '$apiBase/customers';
  static const String customerInfo = '$apiBase/customers/me';

  static const String products = '$apiBase/products';
  static const String categories = '$apiBase/categories';
  static const String productDetails = '$apiBase/products';

  static const String createCart = '$apiBase/carts/mine';
  static const String cartItems = '$apiBase/carts/mine/items';
  static const String getCart = '$apiBase/carts/mine';
  static const String shippingInfo = '$apiBase/carts/mine/shipping-information';
  static const String placeOrder = '$apiBase/carts/mine/order';

  static const String orders = '$apiBase/orders';
  static const String searchOrders = '$apiBase/orders';

  static const int defaultPageSize = 20;
  static const int connectTimeout = 30000;
  static const int receiveTimeout = 30000;
}
