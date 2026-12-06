import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'auth.dart';

// MainActivity.kt answers this: it opens a link in the phone's browser.
const _browser = MethodChannel('bumilogi/browser');

// A page of the website, e.g. '/privasi', from the server the app talks to.
void openWebPage(BuildContext context, String path) {
  final baseUrl = context.read<AuthState>().api.baseUrl;
  _browser.invokeMethod<bool>('open', '$baseUrl$path');
}
