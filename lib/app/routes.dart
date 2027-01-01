abstract final class AppRoutes {
  static const welcome = '/welcome';
  static const login = '/login';
  static const registerDetails = '/register/:role/details';
  static const registerPassword = '/register/:role/password';

  static const growerHome = '/grower/home';
  static const growerSell = '/grower/sell';
  static const growerOrders = '/grower/orders';
  static const growerSellReview = '/grower/sell/review';
  static const growerSellPublished = '/grower/sell/published/:productId';
  static const growerStall = '/grower/stall';
  static const growerStock = '/grower/stock/:productId';
  static const growerOrderDetail = '/grower/orders/:orderId';

  static const buyerMarket = '/buyer/market';
  static const buyerOrders = '/buyer/orders';
  static const buyerProduct = '/buyer/product/:productId';
  static const buyerCheckout = '/buyer/checkout';
  static const buyerSent = '/buyer/sent/:orderId';

  static const unknown = '/404';
}
