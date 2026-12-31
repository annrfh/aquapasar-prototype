import 'package:material_ui/material_ui.dart';

class AquaPasarApp extends StatelessWidget {
  const AquaPasarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'AquaPasar',
      debugShowCheckedModeBanner: false,
      home: Scaffold(body: Center(child: Text('AquaPasar'))),
    );
  }
}
