class PaymentModel {
  final int? id;
  final dynamic monthId;
  final dynamic yearId;
  final String? amount;

  final String? monthName; // from months.name
  final String? yearName; // from years.year

  PaymentModel({
    this.id,
    this.monthId,
    this.yearId,
    this.amount,
    this.monthName,
    this.yearName,
  });

  factory PaymentModel.fromJson(Map<String, dynamic> json) {
    return PaymentModel(
      monthId: json['month_id'],
      yearId: json['year_id'],
      amount: json['amount']?.toString(),
      monthName: json['months']?['name']?.toString(),
      yearName: json['years']?['year']?.toString(),
    );
  }
}
