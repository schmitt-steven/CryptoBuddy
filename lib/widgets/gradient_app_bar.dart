import 'package:material_ui/material_ui.dart';

class GradientAppBar extends StatelessWidget {
  final String header;
  const GradientAppBar({super.key, required this.header});

  @override
  Widget build(BuildContext context) {
    ThemeData theme = Theme.of(context);
    return Container(
        decoration: BoxDecoration(
            gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            theme.highlightColor.withValues(alpha: .2),
            theme.highlightColor.withValues(alpha: .0001),
          ],
        )),
        child: AppBar(
          centerTitle: true,
          title: Text(
            header,
            style: TextStyle(color: theme.primaryColor),
          ),
          backgroundColor: Colors.white.withValues(alpha: 0.001),
          surfaceTintColor: Colors.transparent,
        ));
  }
}
