import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app_router.dart';
import 'config/nube_config.dart';
import 'data/db_helper.dart';
import 'data/lugar_repository.dart';
import 'data/preferencias_repository.dart';
import 'data/seed_loader.dart';
import 'data/visita_repository.dart';
import 'services/camara_service.dart';
import 'services/clima_service.dart';
import 'services/cuenta_service.dart';
import 'services/rutas_externas_service.dart';
import 'services/ubicacion_service.dart';
import 'state/ajustes_provider.dart';
import 'state/clima_provider.dart';
import 'state/cuenta_provider.dart';
import 'state/lugares_provider.dart';
import 'state/navegacion_provider.dart';
import 'state/pasaporte_provider.dart';
import 'state/ubicacion_provider.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('es');
  final db = DbHelper();

  // La nube es opcional: sin --dart-define la app funciona como la v1.0.
  ServicioCuenta? servicioCuenta;
  if (NubeConfig.configurada) {
    try {
      await Supabase.initialize(
        url: NubeConfig.url,
        publishableKey: NubeConfig.clavePublica,
      );
      servicioCuenta = SupabaseCuentaService(Supabase.instance.client);
    } catch (e) {
      debugPrint('Supabase no disponible: $e');
    }
  }

  runApp(
    MultiProvider(
      providers: [
        Provider(create: (_) => CamaraService()),
        Provider(create: (_) => RutasExternasService()),
        ChangeNotifierProvider(create: (_) => CuentaProvider(servicioCuenta)),
        ChangeNotifierProvider(create: (_) => NavegacionProvider()),
        ChangeNotifierProvider(
          create: (_) =>
              AjustesProvider(PreferenciasRepository(db))..cargar(),
        ),
        ChangeNotifierProvider(
          create: (_) =>
              LugaresProvider(LugarRepository(db), SeedLoader(db))..cargar(),
        ),
        ChangeNotifierProvider(
          create: (_) => PasaporteProvider(VisitaRepository(db))..cargar(),
        ),
        ChangeNotifierProvider(create: (_) => ClimaProvider(ClimaService())),
        ChangeNotifierProxyProvider2<AjustesProvider, LugaresProvider,
            UbicacionProvider>(
          create: (_) => UbicacionProvider(UbicacionService()),
          update: (_, ajustes, lugares, ubicacion) => ubicacion!
            ..configurarDemo(
              activo: ajustes.modoDemo,
              lugar: lugares.porId(ajustes.demoLugarId),
            ),
        ),
      ],
      child: const EsmeraldasExplorerApp(),
    ),
  );
}

class EsmeraldasExplorerApp extends StatelessWidget {
  const EsmeraldasExplorerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Esmeraldas Explorer',
      debugShowCheckedModeBanner: false,
      theme: TemaApp.claro(),
      darkTheme: TemaApp.oscuro(),
      locale: const Locale('es'),
      supportedLocales: const [Locale('es')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      initialRoute: Rutas.inicio,
      onGenerateRoute: Rutas.generar,
    );
  }
}
