import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:smart_home/ui/app_primitives.dart';
import 'package:smart_home/ui/app_tokens.dart';

class DocumentationView extends StatefulWidget {
  final String currentPage;
  const DocumentationView({super.key, this.currentPage = "/"});

  @override
  State<DocumentationView> createState() => _DocumentationViewState();
}

class _DocumentationViewState extends State<DocumentationView> {
  String selectedLanguage = "de";
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Documentation ${widget.currentPage}"),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppTokens.spaceMd),
            child: PopupMenuButton<String>(
              initialValue: selectedLanguage,
              tooltip: "Language",
              onSelected: (value) {
                setState(() {
                  selectedLanguage = value;
                });
              },
              itemBuilder: (context) => const [
                PopupMenuItem(value: "de", child: Text("Deutsch 🇩🇪")),
                PopupMenuItem(value: "en", child: Text("English 🇬🇧")),
              ],
              child: StatusPill(
                icon: Icons.language_rounded,
                label: selectedLanguage == "de" ? "DE" : "EN",
              ),
            ),
          ),
        ],
      ),
      body: _DocBody(
        language: selectedLanguage,
        currentPage: widget.currentPage,
      ),
    );
  }
}

class _DocBody extends StatelessWidget {
  final String language;
  final String currentPage;
  const _DocBody({required this.language, required this.currentPage});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String>(
      future: _getData(context),
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          return Markdown(
            padding: AppTokens.cardPadding,
            data: snapshot.data!,
            imageDirectory: "assets/documenation/docs/$language/",
            onTapLink: (text, href, title) {
              if (href != null) {
                _click(context, href);
              }
            },
          );
        }
        return const Center(child: CircularProgressIndicator());
      },
    );
  }

  Future<String> _getData(BuildContext context) {
    return DefaultAssetBundle.of(
      context,
    ).loadString('assets/documenation/docs/$language/$currentPage');
  }

  void _click(BuildContext context, String href) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DocumentationView(currentPage: href),
      ),
    );
  }
}
