/// Route paths. Screens navigate with these, never with literal strings.
abstract final class Routes {
  static const home = '/home';
  static const history = '/history';
  static const historySearch = '/history?search=1';
  static String historyForTag(int tagId) => '/history?tag=$tagId';
  static String historyForMerchant(String key) =>
      '/history?merchant=${Uri.encodeQueryComponent(key)}';
  static const insights = '/insights';
  static const settings = '/settings';

  static const scan = '/scan';
  static const scanGallery = '/scan?gallery=1';
  static const pay = '/pay';
  static String paid(int id) => '/paid/$id';
  static const record = '/record';
  static String payment(int id) => '/payment/$id';
  static String paymentEdit(int id) => '/payment/$id/edit';
  static const pending = '/pending';
  static const budgets = '/budgets';
  static const splitNew = '/split';
  static String splitPayment(int paymentId) => '/split?payment=$paymentId';
  static String splitBill(int billId) => '/splits/$billId';
  static const backup = '/backup';
  static const privacy = '/privacy';
  static const welcome = '/welcome';
}
