import 'package:market/features/purchase/domain/entities/company_entity.dart';

class CompanyModel extends CompanyEntity {
  CompanyModel({
    super.id,
    required super.deptAmount,
    required super.name,
  });

  factory CompanyModel.fromJson(Map<String, dynamic> json) {
    return CompanyModel(
      id: json['id'],
      deptAmount: json['amount']??0,
      name: json['companyName'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'deptAmount': deptAmount,
      'name': name,
    };
  }
}
