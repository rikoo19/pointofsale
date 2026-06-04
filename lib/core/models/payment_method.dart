enum PaymentMethod {
  cash('Cash', 'cash'),
  qris('QRIS', 'qris'),
  shopeeFood('ShopeeFood', 'shopeefood'),
  goFood('GoFood', 'gofood'),
  grabFood('GrabFood', 'grabfood');

  final String displayName;
  final String value;

  const PaymentMethod(this.displayName, this.value);

  static PaymentMethod fromValue(String value) {
    return PaymentMethod.values.firstWhere(
      (method) => method.value == value,
      orElse: () => PaymentMethod.cash,
    );
  }
}
