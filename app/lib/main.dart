import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:window_manager/window_manager.dart';
import 'screens/home_screen.dart';
import 'widgets/custom_title_bar.dart';
import 'services/video_converter_service.dart';
import 'services/video_downloader_service.dart';
import 'services/pdf_converter_service.dart';
import 'services/file_compressor_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Configure window
  await windowManager.ensureInitialized();
  
  WindowOptions windowOptions = const WindowOptions(
    size: Size(1400, 930),
    minimumSize: Size(1000, 800),
    center: true,
    backgroundColor: Colors.transparent,
    skipTaskbar: false,
    titleBarStyle: TitleBarStyle.hidden,
  );
  
  windowManager.waitUntilReadyToShow(windowOptions, () async {
    await windowManager.show();
    await windowManager.focus();
  });
  
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => VideoConverterService()),
        ChangeNotifierProvider(create: (_) => VideoDownloaderService()),
        ChangeNotifierProvider(create: (_) => PdfConverterService()),
        ChangeNotifierProvider(create: (_) => FileCompressorService()),
      ],
      child: const ConverterApp(),
    ),
  );
}

class ConverterApp extends StatelessWidget {
  const ConverterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Converter Tools',
      debugShowCheckedModeBanner: false,
      builder: (context, child) {
        return ColoredBox(
          color: const Color(0xFF0A0A0A),
          child: Column(
            children: [
              const CustomTitleBar(),
              Expanded(child: child ?? const SizedBox.shrink()),
            ],
          ),
        );
      },
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFF0A0A0A),
        canvasColor: const Color(0xFF0A0A0A),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0066FF),
          brightness: Brightness.light,
        ),
        pageTransitionsTheme: const PageTransitionsTheme(
          builders: <TargetPlatform, PageTransitionsBuilder>{
            TargetPlatform.android: FadeScalePageTransitionsBuilder(),
            TargetPlatform.iOS: FadeScalePageTransitionsBuilder(),
            TargetPlatform.linux: FadeScalePageTransitionsBuilder(),
            TargetPlatform.macOS: FadeScalePageTransitionsBuilder(),
            TargetPlatform.windows: FadeScalePageTransitionsBuilder(),
            TargetPlatform.fuchsia: FadeScalePageTransitionsBuilder(),
          },
        ),
        textTheme: GoogleFonts.robotoTextTheme(
          Theme.of(context).textTheme,
        ),
        cardTheme: CardThemeData(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: Color(0xFFE5E7EB)),
          ),
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: const Color(0xFF1F2937),
          elevation: 0,
          centerTitle: false,
          titleTextStyle: GoogleFonts.roboto(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF1F2937),
          ),
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFF0A0A0A),
        canvasColor: const Color(0xFF0A0A0A),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0066FF),
          brightness: Brightness.dark,
        ),
        pageTransitionsTheme: const PageTransitionsTheme(
          builders: <TargetPlatform, PageTransitionsBuilder>{
            TargetPlatform.android: FadeScalePageTransitionsBuilder(),
            TargetPlatform.iOS: FadeScalePageTransitionsBuilder(),
            TargetPlatform.linux: FadeScalePageTransitionsBuilder(),
            TargetPlatform.macOS: FadeScalePageTransitionsBuilder(),
            TargetPlatform.windows: FadeScalePageTransitionsBuilder(),
            TargetPlatform.fuchsia: FadeScalePageTransitionsBuilder(),
          },
        ),
        textTheme: GoogleFonts.robotoTextTheme(
          ThemeData.dark().textTheme,
        ),
      ),
      themeMode: ThemeMode.dark,
      home: const HomeScreen(),
    );
  }
}

class FadeScalePageTransitionsBuilder extends PageTransitionsBuilder {
  const FadeScalePageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (route.isFirst) {
      return child;
    }

    const curve = Curves.easeOutCubic;
    final fade = CurvedAnimation(parent: animation, curve: curve);
    final scale = Tween<double>(begin: 0.98, end: 1.0).animate(fade);

    return FadeTransition(
      opacity: fade,
      child: ScaleTransition(
        scale: scale,
        child: child,
      ),
    );
  }
}
