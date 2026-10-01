class CompanyEntity {
  int? id;
  double deptAmount;
  String name;
  CompanyEntity({
    required this.deptAmount,
    required this.name,
    this.id,
});
}