import 'package:equatable/equatable.dart';

class ServiceModel extends Equatable {
  final String id;
  final String name;
  final int price;
  final int durationInMinutes;

  const ServiceModel({
    required this.id,
    required this.name,
    required this.price,
    required this.durationInMinutes,
  });

  @override
  List<Object?> get props => [id, name, price, durationInMinutes];

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'durationInMinutes': durationInMinutes,
    };
  }

  factory ServiceModel.fromMap(Map<String, dynamic> map) {
    return ServiceModel(
      id: map['id'] as String,
      name: map['name'] as String,
      price: map['price'] as int,
      durationInMinutes: map['durationInMinutes'] as int,
    );
  }
}