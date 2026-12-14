import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'models/intervencao.dart';
import 'screens/registo_intervencao.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Intl.defaultLocale = 'pt_PT';
  await initializeDateFormatting('pt_PT');
  runApp(PrototipoApp(intervencao: Intervencao.exemplo()));
}

class PrototipoApp extends StatelessWidget {
  const PrototipoApp({super.key, required this.intervencao});

  final Intervencao intervencao;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Assistências Técnicas — Dias de Sousa',
      debugShowCheckedModeBanner: false,
      theme: criarTema(),
      locale: const Locale('pt', 'PT'),
      supportedLocales: const [Locale('pt', 'PT')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: RegistoIntervencaoScreen(intervencao: intervencao),
    );
  }
}
