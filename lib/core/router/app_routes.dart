class AppRoutes {
  static const String home = '/';
  static const String shop = '/shop';
  static const String productDetail = '/product/:id';
  static const String garages = '/garages';
  static const String track = '/track';
  static const String account = '/account';
  static const String cart = '/cart';
  static const String auth = '/auth';
  static const String authLogin = '/auth/login';
  static const String authRegister = '/auth/register';
  static const String garageFitment = '/garage-fitment';

  // Helper method to format product detail path
  static String productDetailPath(String id) => '/product/$id';

  static String trackOrderPath(String orderNumber) =>
      '$track?orderNumber=${Uri.encodeQueryComponent(orderNumber)}';

  // Helper method to format login path with redirect target
  static String loginWithRedirect(String redirect) =>
      '$authLogin?redirect=${Uri.encodeComponent(redirect)}';
}
