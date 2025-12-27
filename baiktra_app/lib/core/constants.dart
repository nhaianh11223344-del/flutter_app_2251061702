class AppConstants {
  static const categories = <String>[
    'Electronics',
    'Clothing',
    'Food',
    'Books',
    'Toys',
  ];

  static const orderStatuses = <String>[
    'pending',
    'confirmed',
    'processing',
    'shipped',
    'delivered',
    'cancelled',
  ];

  static const paymentMethods = <String>[
    'cash',
    'card',
    'wallet',
  ];

  static const paymentStatuses = <String>[
    'paid',
    'failed',
  ];

  static const double defaultShippingFee = 30000;
}
