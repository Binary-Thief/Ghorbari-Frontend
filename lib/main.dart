import 'package:flutter/material.dart';
import 'package:ghorbari/core/storage/shared_pref.dart';
import 'package:ghorbari/ghorbari.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppSharedPref.init();
  runApp(const Ghorbari());
}
