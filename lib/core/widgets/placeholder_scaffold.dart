import 'package:material_ui/material_ui.dart';
import 'package:fundsy/core/widgets/placeholder_view.dart';

/// Full-screen route (outside the tab shell) whose content isn't built yet.
class PlaceholderScaffold extends StatelessWidget {
  const PlaceholderScaffold({super.key, required this.title, required this.icon, this.message});

  final String title;
  final IconData icon;
  final String? message;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: PlaceholderView(icon: icon, title: title, message: message),
    );
  }
}
