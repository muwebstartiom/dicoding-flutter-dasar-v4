enum NavigationRoute {
  mainRoute("/main"),
  detailRoute("/detail"),
  searchRoute("/search"),
  splashRoute("");

  const NavigationRoute(this.name);
  final String name;
}
