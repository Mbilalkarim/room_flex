enum Flavor { prod, dev }

enum PlanType {
  pro('pro'),
  essential('essential');
  const PlanType(this.value);
  final String value;
}

class AppConfig {
  final String appName;
  final Flavor flavor;

  AppConfig({
    required this.appName,
    required this.flavor,
  });
}
