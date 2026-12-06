class OrderModel {
  final int id;
  final int guitarId;
  final String guitarName;
  final String? guitarImage;
  final String? userName;
  final String? userEmail;
  final int quantity;
  final double totalPrice;
  final String paymentMethod;
  final String status;
  final String address;
  final String createdAt;

  OrderModel({
    required this.id,
    required this.guitarId,
    required this.guitarName,
    this.guitarImage,
    this.userName,
    this.userEmail,
    required this.quantity,
    required this.totalPrice,
    required this.paymentMethod,
    required this.status,
    required this.address,
    required this.createdAt,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['id'] ?? 0,
      guitarId: json['guitar_id'] ?? 0,
      guitarName: json['guitar_name'] ?? 'Gitar',
      guitarImage: json['guitar_image'],
      userName: json['user_name'],
      userEmail: json['user_email'],
      quantity: int.tryParse(json['quantity'].toString()) ?? 1,
      totalPrice: double.tryParse(json['total_price'].toString()) ?? 0,
      paymentMethod: json['payment_method'] ?? 'COD',
      status: json['status'] ?? 'Menunggu Konfirmasi',
      address: json['shipping_address'] ?? json['address'] ?? '-',
      createdAt: json['created_at'] ?? '',
    );
  }
}