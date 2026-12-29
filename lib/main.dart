import 'package:analysis_server_plugin/plugin.dart';
import 'package:analysis_server_plugin/registry.dart';

import 'src/rules/avoid_hardcoded_asset_path.dart';
import 'src/rules/avoid_hardcoded_color_style.dart';
import 'src/rules/avoid_navigator_use.dart';
import 'src/rules/avoid_widget_helper_methods.dart';
import 'src/rules/prefer_cached_network_image.dart';
import 'src/rules/unused_consumer_widget.dart';

final plugin = HiratsukaLintsPlugin();

class HiratsukaLintsPlugin extends Plugin {
  @override
  String get name => 'hiratsuka_lints';

  @override
  void register(PluginRegistry registry) {
    registry
      ..registerWarningRule(AvoidHardcodedColorStyle())
      ..registerWarningRule(UnusedConsumerWidget())
      ..registerWarningRule(AvoidWidgetHelperMethods())
      ..registerWarningRule(AvoidHardcodedAssetPath())
      ..registerWarningRule(AvoidNavigatorUse())
      ..registerWarningRule(PreferCachedNetworkImage());
  }
}
