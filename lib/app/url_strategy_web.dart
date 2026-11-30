import 'package:flutter_web_plugins/url_strategy.dart';

/// Memakai alamat tanpa `#`: `/login` alih-alih `/#/login`.
void pakaiUrlBersih() => usePathUrlStrategy();
