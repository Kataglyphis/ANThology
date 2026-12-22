import 'package:anthology/Pages/stateful_branch_info_provider.dart';

class SimplePageConfig extends StatefulBranchInfoProvider {
  final String _route;
  @override
  final String? railRoute;
  const SimplePageConfig(this._route, {this.railRoute});
  @override
  String getRoutingName() => _route;
}
