import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';

class AquaPasarApp extends StatelessWidget {
  const AquaPasarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AquaPasar',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const Scaffold(body: Center(child: Text('AquaPasar'))),
    );
  }
}
