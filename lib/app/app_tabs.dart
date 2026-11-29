import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum AppTab { overview, biomarkers, reports, profile }

class AppTabController extends Notifier<AppTab> {
  @override
  AppTab build() => AppTab.overview;

  void select(AppTab tab) => state = tab;
}

final appTabProvider = NotifierProvider<AppTabController, AppTab>(
  AppTabController.new,
);

void showUserProfile(BuildContext context, WidgetRef ref) {
  ref.read(appTabProvider.notifier).select(AppTab.profile);
  Navigator.of(context).popUntil((route) => route.isFirst);
}
