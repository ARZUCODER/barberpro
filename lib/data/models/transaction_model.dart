// lib/data/models/transaction_model.dart

enum TransactionType { topup, purchase, payout, refund }

enum TransactionStatus { pending, success, failed }

class TransactionModel {
  final String id;
  final String userId;
  final int amount; // Tiyn'da
  final TransactionType type;
  final TransactionStatus status;
  final DateTime createdAt;
  final String? description;

  TransactionModel({
    required this.id,
    required this.userId,
    required this.amount,
    required this.type,
    required this.status,
    required this.createdAt,
    this.description,
  });
}