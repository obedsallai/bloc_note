import 'package:bloc/models/dossier.dart';
import 'package:bloc/models/longpress.dart';
import 'package:bloc/pages/notes.dart';
import 'package:bloc/pages/settings.dart';
import 'package:bloc/pages/taches.dart';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:animate_do/animate_do.dart';
import 'package:hive_flutter/hive_flutter.dart';
import './models/tache.dart';
import './models/note.dart';
import './models/time_of_day_adapter.dart';

import 'package:flutter/services.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

void main() async {
  // initialiser Hive
  await Hive.initFlutter();
  //Enregiqtrer l'adaptateur généré  pour le modèle Tache
  Hive.registerAdapter(TacheAdapter());
  Hive.registerAdapter(NoteAdapter());
  Hive.registerAdapter(DossierAdapter());

  Hive.registerAdapter(TimeOfDayAdapter());
  // Ouvrir une boîte pour stocker les données
  await Hive.openBox<Tache>('taches');
  await Hive.openBox<Note>('notes');
  await Hive.openBox<Dossier>('dossiers');

  runApp(
    ChangeNotifierProvider(
      create: (context) => LongPressModel(),
      child: MyApp(),
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        FlutterQuillLocalizations
            .delegate, // Nécessaire pour les traductions de la barre d'outils
      ],
      supportedLocales: const [
        Locale('fr', ''), // Pour le français, ou 'en' pour l'anglais
        Locale('en', ''),
      ],
      title: 'Flutter Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        // This is the theme of your application.
        //
        // TRY THIS: Try running your application with "flutter run". You'll see
        // the application has a purple toolbar. Then, without quitting the app,
        // try changing the seedColor in the colorScheme below to Colors.green
        // and then invoke "hot reload" (save your changes or press the "hot
        // reload" button in a Flutter-supported IDE, or press "r" if you used
        // the command line to start the app).
        //
        // Notice that the counter didn't reset back to zero; the application
        // state is not lost during the reload. To reset the state, use hot
        // restart instead.
        //
        // This works for code too, not just values: Most code changes can be
        // tested with just a hot reload.
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),

      // supportedLocales: const [Locale('en', ''), Locale('es', '')],
      home: const MyHomePage(title: 'Flutter Demo Home Page'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  // This widget is the home page of your application. It is stateful, meaning
  // that it has a State object (defined below) that contains fields that affect
  // how it looks.

  // This class is the configuration for the state. It holds the values (in this
  // case the title) provided by the parent (in this case the App widget) and
  // used by the build method of the State. Fields in a Widget subclass are
  // always marked "final".

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  int selectedIndex = 0;
  final List<Widget> pagesList = [NotePage(), TachesPage()];

  void setIndex(int index) {
    // Empêche les erreurs de portée si l'index n'est pas valide
    if (index >= 0 && index < pagesList.length) {
      setState(() {
        selectedIndex = index;
      });
    }
  }

  void _toggleLongPress(BuildContext context) {
    final longPressModel = context.read<LongPressModel>();
    longPressModel.updateLongPress(!longPressModel.longPress);

    // Réinitialiser l'index pour éviter les erreurs de portée lorsque le long press est désactivé
    // if (!longPressModel.longPress) {
    //   setIndex(0);
    // }
  }

  @override
  Widget build(BuildContext context) {
    final longPressModel = context.watch<LongPressModel>();
    final isLongPressActive = longPressModel.longPress;

    return Scaffold(
      appBar: _buildAppBar(context, isLongPressActive),
      bottomNavigationBar: _buildBottomNavigationBar(isLongPressActive),
      body: Column(
        children: [
          // Padding(
          //   padding: const EdgeInsets.all(16.0),
          //   child: _buildFirstDrop(), // Intégration de la liste déroulante
          // ),
          Expanded(child: Center(child: pagesList.elementAt(selectedIndex))),
        ],
      ),
    );
  }

  AppBar _buildAppBar(BuildContext context, bool isLongPressActive) {
    final longPressModel = context.watch<LongPressModel>();

    return AppBar(
      backgroundColor: Color.fromARGB(255, 245, 238, 238), // Fond blanc propre
      leading: isLongPressActive
          ? IconButton(
              onPressed: () => _toggleLongPress(context),
              icon: Icon(
                Icons.cancel_sharp,
                size: 16,
                color: Colors.teal.shade300,
              ),
            )
          : null, // Pas de 'leading' quand le long press est inactif
      title: isLongPressActive
          ? Text(
              "${longPressModel.selectedTaskNumbers()} éléments sélectionnés",
            )
          : Text(""),
      actions: [
        if (isLongPressActive)
          Checkbox(
            value: longPressModel.allItemsSelected,
            onChanged: (value) {
              longPressModel.updateAllItemsSelected(
                longPressModel.allItemsSelected,
              );
            },
          )
        else
          _buildActionsMenu(),

        // else
        //   IconButton(
        //     onPressed: () {
        //       Navigator.push(
        //         context,
        //         MaterialPageRoute(builder: (context) => SettingsPage()),
        //       );
        //     },
        //     icon: Icon(Icons.settings),
        //   ),
      ],
    );
  }

  Widget _buildActionsMenu() {
    // Le menu affiché dépend de la page actuellement sélectionnée
    return FadeInDown(
      child: PopupMenuButton<String>(
        position: PopupMenuPosition.under,
        icon: selectedIndex == 0
            ? Icon(Icons.view_list_sharp)
            : Icon(Icons.menu_sharp),
        onSelected: (value) {
          // La logique de sélection reste ici
        },
        itemBuilder: (context) => selectedIndex == 0
            ? _buildNotesMenuItems()
            : _buildTasksMenuItems(),
      ),
    );
  }

  List<PopupMenuEntry<String>> _buildNotesMenuItems() {
    return [
      _buildPopupMenuItem(
        value: 'list_view',
        icon: CupertinoIcons.list_bullet,
        text: "Vue en liste",
      ),
      _buildPopupMenuItem(
        value: 'card_view',
        icon: CupertinoIcons.info_circle,
        text: "Vue en carte",
      ),
      _buildPopupMenuItem(
        value: 'grid_view',
        icon: CupertinoIcons.shield,
        text: "Vue en grille",
      ),
    ];
  }

  List<PopupMenuEntry<String>> _buildTasksMenuItems() {
    return [
      _buildPopupMenuItem(
        value: 'sort_by_recent',
        icon: CupertinoIcons.lock_circle_fill,
        text: "Trier par les plus récents",
      ),
      _buildPopupMenuItem(
        value: 'sort_by_alert',
        icon: CupertinoIcons.info_circle,
        text: "Trier par heure d'alerte",
      ),
    ];
  }

  PopupMenuItem<String> _buildPopupMenuItem({
    required String value,
    required IconData icon,
    required String text,
  }) {
    return PopupMenuItem(
      value: value,
      child: Row(
        children: [
          Icon(icon, color: Colors.teal.shade800),
          SizedBox(width: 10),
          Text(text),
        ],
      ),
    );
  }

  Widget _buildBottomNavigationBar(bool isLongPressActive) {
    final longPressModel = context.watch<LongPressModel>();
    if (isLongPressActive) {
      // Barre de navigation pour les actions contextuelles (long press)
      return BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.red,
        unselectedItemColor: Colors.grey,
        items: [
          BottomNavigationBarItem(
            icon: IconButton(
              onPressed: () {
                longPressModel.deleteSelectedTasks(
                  longPressModel.selectedItems,
                );
                longPressModel.updateLongPress(false);
              },
              icon: Icon(CupertinoIcons.trash),
            ),
            label: 'Supprimer',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.archive_outlined),
            label: 'Archiver',
          ),
        ],
        onTap: (index) {
          // Logique pour supprimer ou archiver
        },
      );
    }

    // Barre de navigation principale
    return BottomNavigationBar(
      backgroundColor: Color.fromARGB(255, 245, 238, 238), // Fond blanc propre
      type: BottomNavigationBarType.fixed,
      selectedItemColor: Colors.blueAccent,
      currentIndex: selectedIndex,
      onTap: setIndex,
      items: const [
        BottomNavigationBarItem(
          icon: Icon(CupertinoIcons.pencil_outline),
          label: "Notes",
        ),
        BottomNavigationBarItem(icon: Icon(Icons.task_alt), label: "Tâches"),
      ],
    );
  }
}
