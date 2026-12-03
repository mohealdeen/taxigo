import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:taxigo_ui/taxigo_ui.dart';

const gold = Color(0xFFFFCA24), ink = Color(0xFF171816);
bool night(BuildContext c) => Theme.of(c).brightness == Brightness.dark;
Color paper(BuildContext c) => Theme.of(c).colorScheme.surface;
Color textColor(BuildContext c) => Theme.of(c).colorScheme.onSurface;
Color soft(BuildContext c) =>
    night(c) ? const Color(0xff2b2c29) : const Color(0xfff3f3ee);
Color muted(BuildContext c) =>
    night(c) ? const Color(0xffbbbbb3) : const Color(0xff60615b);
Color line(BuildContext c) =>
    night(c) ? const Color(0xff40413c) : const Color(0xffe2e2da);
ThemeData riderTheme(Brightness b) {
  final dark = b == Brightness.dark;
  final base = taxiTheme(b);
  final surface = dark ? const Color(0xff1d1e1b) : Colors.white;
  final text = dark ? const Color(0xfff4f4ed) : ink;
  return base.copyWith(
    scaffoldBackgroundColor: surface,
    colorScheme: base.colorScheme.copyWith(
      surface: surface,
      onSurface: text,
      primary: dark ? gold : ink,
      secondaryContainer: dark
          ? const Color(0xff36362f)
          : const Color(0xfff0f0ea),
      onSecondaryContainer: text,
      onPrimary: dark ? ink : Colors.white,
      outlineVariant: dark ? const Color(0xff41423d) : const Color(0xffe2e2da),
      surfaceContainerLow: dark
          ? const Color(0xff292a26)
          : const Color(0xfff5f5ee),
    ),
    textTheme: base.textTheme.apply(bodyColor: text, displayColor: text),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: gold,
        foregroundColor: ink,
        minimumSize: const Size(48, 50),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
        textStyle: base.textTheme.labelLarge!.copyWith(
          fontWeight: FontWeight.w800,
          fontSize: 15,
        ),
      ),
    ),
  );
}

Widget title(String value, {double size = 23}) => Text(
  value,
  style: TextStyle(
    fontSize: size,
    fontWeight: FontWeight.w800,
    height: 1.26,
    letterSpacing: -.65,
  ),
);
Widget sub(BuildContext c, String value, {double size = 13}) => Text(
  value,
  style: TextStyle(color: muted(c), fontSize: size, height: 1.35),
);

class Section extends StatelessWidget {
  const Section(this.label, {super.key});
  final String label;
  @override
  Widget build(BuildContext c) => Padding(
    padding: const EdgeInsets.only(top: 15, bottom: 5),
    child: Text(
      label,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        color: muted(c),
      ),
    ),
  );
}

class ActionRow extends StatelessWidget {
  const ActionRow(
    this.icon,
    this.label,
    this.onTap, {
    super.key,
    this.detail,
    this.trailing,
  });
  final IconData icon;
  final String label;
  final String? detail;
  final VoidCallback? onTap;
  final Widget? trailing;
  @override
  Widget build(BuildContext c) => ListTile(
    contentPadding: EdgeInsets.zero,
    minTileHeight: 52,
    leading: Container(
      width: 39,
      height: 39,
      decoration: BoxDecoration(
        color: soft(c),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, size: 20),
    ),
    title: Text(
      label,
      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
    ),
    subtitle: detail == null ? null : sub(c, detail!),
    trailing:
        trailing ??
        (onTap == null ? null : const Icon(Icons.chevron_right, size: 19)),
    onTap: onTap,
  );
}

class DemoTag extends StatelessWidget {
  const DemoTag({super.key});
  @override
  Widget build(BuildContext c) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: ink,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.science_outlined, color: gold, size: 14),
        const SizedBox(width: 5),
        Text(
          c.tr('Simulation', 'محاكاة'),
          style: const TextStyle(
            fontSize: 11,
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );
}

class RiderFrame extends StatelessWidget {
  const RiderFrame(
    this.body, {
    super.key,
    this.index = 0,
    this.back,
    this.nav = true,
    this.heading,
  });
  final Widget body;
  final int index;
  final VoidCallback? back;
  final bool nav;
  final String? heading;
  @override
  Widget build(BuildContext c) => Scaffold(
    appBar: AppBar(
      toolbarHeight: 56,
      backgroundColor: paper(c),
      surfaceTintColor: Colors.transparent,
      automaticallyImplyLeading: false,
      leading: back == null ? null : BackButton(onPressed: back),
      titleSpacing: back == null ? 18 : 0,
      title: heading == null
          ? const FittedBox(fit: BoxFit.scaleDown, child: TaxiLogo())
          : Text(
              heading!,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
      actions: [
        if (heading == null)
          TextButton(
            onPressed: () => c.go('/settings/language'),
            child: Text(c.tr('العربية', 'English')),
          ),
        if (heading == null)
          const Padding(
            padding: EdgeInsetsDirectional.only(end: 10),
            child: AppearanceButton(),
          ),
      ],
      shape: Border(bottom: BorderSide(color: line(c))),
    ),
    body: SafeArea(top: false, bottom: !nav, child: body),
    bottomNavigationBar: nav
        ? NavigationBar(
            selectedIndex: index,
            height: 61,
            indicatorColor: gold,
            backgroundColor: paper(c),
            surfaceTintColor: Colors.transparent,
            onDestinationSelected: (i) => c.go(['/', '/trips', '/account'][i]),
            destinations: [
              for (final (ico, txt) in [
                (Icons.local_taxi_outlined, c.tr('Ride', 'رحلة')),
                (Icons.receipt_long_outlined, c.tr('Trips', 'رحلاتي')),
                (Icons.person_outline, c.tr('Account', 'الحساب')),
              ])
                NavigationDestination(
                  icon: Icon(ico, size: 22),
                  selectedIcon: Icon(ico, color: ink, size: 22),
                  label: txt,
                ),
            ],
          )
        : null,
  );
}

class ReadingPane extends StatelessWidget {
  const ReadingPane(this.children, {super.key});
  final List<Widget> children;
  @override
  Widget build(BuildContext c) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 580),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 30),
        children: children,
      ),
    ),
  );
}

class MapSplit extends StatelessWidget {
  const MapSplit({
    super.key,
    required this.map,
    required this.panel,
    this.fraction = .48,
    this.maxHeight = 370,
  });
  final Widget map, panel;
  final double fraction, maxHeight;
  @override
  Widget build(BuildContext c) => LayoutBuilder(
    builder: (c, b) {
      final pane = Material(color: paper(c), child: panel);
      if (b.maxWidth >= 820) {
        return Row(
          children: [
            SizedBox(width: b.maxWidth >= 1200 ? 400 : 350, child: pane),
            VerticalDivider(width: 1, color: line(c)),
            Expanded(child: map),
          ],
        );
      }
      final h = (b.maxHeight * fraction).clamp(0.0, maxHeight);
      return Column(
        children: [
          Expanded(child: map),
          SizedBox(height: h, child: pane),
        ],
      );
    },
  );
}

void notice(BuildContext c, String message) {
  ScaffoldMessenger.of(c)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 3)),
    );
}
