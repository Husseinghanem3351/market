class CustomerEntity {
   int? id;
  final String name;
   double? deptAmount;
    bool isAdmin;

  CustomerEntity({
    this.id,
    required this.name,
    this.deptAmount,
    required this.isAdmin,
  });
}
