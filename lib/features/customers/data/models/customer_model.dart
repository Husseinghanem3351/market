import 'package:market/features/customers/domain/entities/customer_entity.dart';

class CustomerModel extends CustomerEntity {
  CustomerModel({
    required super.name,
    super.deptAmount,
    super.id, required super.isAdmin,
  });

  factory CustomerModel.fromJson(Map<String, dynamic> json) {
    return CustomerModel(
      isAdmin: json['isAdmin']=='true',
      name: json['name'],
      id: json['id'],
      deptAmount: json['deptAmount']??0,
    );
  }

  Map<String,dynamic> toJson(){
    return {
      'isAdmin': '$isAdmin',
      'name':name,
      'deptAmount':deptAmount??0,
    };
  }
}
