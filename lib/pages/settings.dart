import 'package:flutter/material.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool valueSwitch = true;
  final PageController _pageController = PageController();

  double getTailleModal(BuildContext context) {
    final tailleModal =
        MediaQuery.of(context).size.height -
        (MediaQuery.of(context).size.height / 8);
    return tailleModal;
  }

  void _nextPage() {
    if (_pageController.page!.toInt() < 6) {
      _pageController.nextPage(
        duration: Duration(milliseconds: 300),
        curve: Curves.ease,
      );
    }
  }

  void _buildModal() {
    showModalBottomSheet(
      constraints: BoxConstraints(minHeight: getTailleModal(context)),
      showDragHandle: true,
      context: context,
      builder: (context) => SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              Text(
                "Widget de bloc-notes",
                style: TextStyle(fontSize: 16, fontFamily: "Times New Roman"),
              ),
              Expanded(
                child: PageView(
                  controller: _pageController,
                  children: [
                    Container(
                      padding: EdgeInsets.all(20),
                      child: Column(
                        children: [
                          Text("Shorthand"),
                          Padding(
                            padding: EdgeInsets.only(top: 10),
                            child: Text(
                              "Voice Note",
                              style: TextStyle(
                                color: Colors.grey.shade300,
                                fontSize: 16,
                              ),
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.only(top: 10),
                            child: Container(
                              padding: EdgeInsets.all(50),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade300,
                                borderRadius: BorderRadius.all(
                                  Radius.circular(20),
                                ),
                              ),
                              child: Container(
                                padding: EdgeInsets.all(50),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.all(
                                    Radius.circular(20),
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    Icon(Icons.mic_off_rounded),
                                    Text(
                                      "Voice note",
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Container(
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: Colors.green.shade600,
                                      ),
                                      padding: EdgeInsets.all(5),
                                      child: Icon(
                                        Icons.mic,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.all(20),
                      child: Column(
                        children: [
                          Text("Shorthand"),
                          Padding(
                            padding: EdgeInsets.only(top: 10),
                            child: Text(
                              "Voice Note",
                              style: TextStyle(
                                color: Colors.grey.shade300,
                                fontSize: 16,
                              ),
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.only(top: 10),
                            child: Container(
                              padding: EdgeInsets.all(50),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade300,
                                borderRadius: BorderRadius.all(
                                  Radius.circular(20),
                                ),
                              ),
                              child: Container(
                                padding: EdgeInsets.all(50),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.all(
                                    Radius.circular(20),
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    Icon(Icons.mic_off_rounded),
                                    Text(
                                      "Voice note",
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Container(
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: Colors.green.shade600,
                                      ),
                                      padding: EdgeInsets.all(5),
                                      child: Icon(
                                        Icons.mic,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.all(20),
                      child: Column(
                        children: [
                          Text("Shorthand"),
                          Padding(
                            padding: EdgeInsets.only(top: 10),
                            child: Text(
                              "Voice Note",
                              style: TextStyle(
                                color: Colors.grey.shade300,
                                fontSize: 16,
                              ),
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.only(top: 10),
                            child: Container(
                              padding: EdgeInsets.all(50),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade300,
                                borderRadius: BorderRadius.all(
                                  Radius.circular(20),
                                ),
                              ),
                              child: Container(
                                padding: EdgeInsets.all(50),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.all(
                                    Radius.circular(20),
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    Icon(Icons.mic_off_rounded),
                                    Text(
                                      "Voice note",
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Container(
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: Colors.green.shade600,
                                      ),
                                      padding: EdgeInsets.all(5),
                                      child: Icon(
                                        Icons.mic,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.all(20),
                      child: Column(
                        children: [
                          Text("Shorthand"),
                          Padding(
                            padding: EdgeInsets.only(top: 10),
                            child: Text(
                              "Voice Note",
                              style: TextStyle(
                                color: Colors.grey.shade300,
                                fontSize: 16,
                              ),
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.only(top: 10),
                            child: Container(
                              padding: EdgeInsets.all(50),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade300,
                                borderRadius: BorderRadius.all(
                                  Radius.circular(20),
                                ),
                              ),
                              child: Container(
                                padding: EdgeInsets.all(50),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.all(
                                    Radius.circular(20),
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    Icon(Icons.mic_off_rounded),
                                    Text(
                                      "Voice note",
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Container(
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: Colors.green.shade600,
                                      ),
                                      padding: EdgeInsets.all(5),
                                      child: Icon(
                                        Icons.mic,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.all(20),
                      child: Column(
                        children: [
                          Text("Shorthand"),
                          Padding(
                            padding: EdgeInsets.only(top: 10),
                            child: Text(
                              "Voice Note",
                              style: TextStyle(
                                color: Colors.grey.shade300,
                                fontSize: 16,
                              ),
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.only(top: 10),
                            child: Container(
                              padding: EdgeInsets.all(50),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade300,
                                borderRadius: BorderRadius.all(
                                  Radius.circular(20),
                                ),
                              ),
                              child: Container(
                                padding: EdgeInsets.all(50),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.all(
                                    Radius.circular(20),
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    Icon(Icons.mic_off_rounded),
                                    Text(
                                      "Voice note",
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Container(
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: Colors.green.shade600,
                                      ),
                                      padding: EdgeInsets.all(5),
                                      child: Icon(
                                        Icons.mic,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.all(20),
                      child: Column(
                        children: [
                          Text("Shorthand"),
                          Padding(
                            padding: EdgeInsets.only(top: 10),
                            child: Text(
                              "Voice Note",
                              style: TextStyle(
                                color: Colors.grey.shade300,
                                fontSize: 16,
                              ),
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.only(top: 10),
                            child: Container(
                              padding: EdgeInsets.all(50),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade300,
                                borderRadius: BorderRadius.all(
                                  Radius.circular(20),
                                ),
                              ),
                              child: Container(
                                padding: EdgeInsets.all(50),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.all(
                                    Radius.circular(20),
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    Icon(Icons.mic_off_rounded),
                                    Text(
                                      "Voice note",
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Container(
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: Colors.green.shade600,
                                      ),
                                      padding: EdgeInsets.all(5),
                                      child: Icon(
                                        Icons.mic,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: SmoothPageIndicator(
                  controller: _pageController,
                  count: 6,
                  effect: WormEffect(
                    dotWidth: 10,
                    dotHeight: 10,
                    dotColor: Colors.blue.shade200,
                    activeDotColor: Colors.blue,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color.fromARGB(255, 245, 238, 238), // Fond blanc propre
      appBar: AppBar(
        title: Text("Paramètres", style: TextStyle(fontFamily: "monospace")),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            children: [
              Card(
                child: ListTile(
                  title: Text(
                    "Remarque Filigrane",
                    style: TextStyle(fontFamily: "monospace"),
                  ),
                  trailing: Switch(
                    value: valueSwitch,
                    activeColor: Colors.blueAccent,
                    onChanged: (value) {
                      setState(() {
                        valueSwitch = value;
                      });
                    },
                  ),
                ),
              ),
              InkWell(
                onTap: _buildModal,
                child: Padding(
                  padding: EdgeInsets.only(top: 10),
                  child: Card(
                    child: ListTile(
                      title: Text(
                        "Widget de bloc-notes",
                        style: TextStyle(fontFamily: "monospace"),
                      ),
                      trailing: Icon(
                        Icons.arrow_forward_ios,
                        size: 15,
                        color: Colors.grey.shade300,
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.only(top: 10),
                child: Column(
                  children: [
                    InkWell(
                      child: ListTile(
                        title: Text("Rejoignez le groupe de fans officiel"),
                        trailing: Icon(
                          Icons.arrow_forward_ios,
                          color: Colors.grey.shade300,
                          size: 15,
                        ),
                      ),
                    ),
                    InkWell(
                      child: ListTile(
                        title: Text("Emergency Recovery"),
                        trailing: Icon(
                          Icons.arrow_forward_ios,
                          color: Colors.grey.shade300,
                          size: 15,
                        ),
                      ),
                    ),
                    InkWell(
                      child: ListTile(
                        title: Text("Commentaire d'utilisateur"),
                        trailing: Icon(
                          Icons.arrow_forward_ios,
                          color: Colors.grey.shade300,
                          size: 15,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
