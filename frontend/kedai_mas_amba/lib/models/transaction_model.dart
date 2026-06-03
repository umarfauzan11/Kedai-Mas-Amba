class TransactionModel {
  final int id;
  final String? userName;
  final String? customerName;
  final double totalAmount;
  final double paymentAmount;
  final double changeAmount;
  final String? transactionDate;

  TransactionModel({
    required this.id,
    this.userName,
    this.customerName,
    required this.totalAmount,
    required this.paymentAmount,
    required this.changeAmount,
    this.transactionDate,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id'],
      userName: json['user_name'],
      customerName: json['customer_name'],  
      totalAmount: double.parse(json['total_amount'].toString()),
      paymentAmount: double.parse(json['payment_amount'].toString()),
      changeAmount: double.parse(json['change_amount'].toString()),
      transactionDate: json['transaction_date'],
    );
  }
}
