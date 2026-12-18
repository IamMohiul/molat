import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import 'data/library.dart';
import 'data/scope.dart';
import 'screens/shelf_screen.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Fonts ship inside the app; never reach out to the network for them.
  GoogleFonts.config.allowRuntimeFetching = false;
  final library = await Library.load();
  runApp(MolatApp(library: library));
}

class MolatApp extends StatelessWidget {
  const MolatApp({super.key, required this.library});
  final Library library;

  @override
  Widget build(BuildContext context) {
    return LibraryScope(
      library: library,
      child: MaterialApp(
        title: 'মলাট',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        home: const ShelfScreen(),
      ),
    );
  }
}
