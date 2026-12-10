import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'beranda_screen.dart';
import 'claim_form/claim_form_screen.dart';
import 'profil_screen.dart';
import 'riwayat_screen.dart';

/// Main screen with the 4-destination bottom bar (Beranda, Buat Claim, History, Profil).
/// "Buat Claim" opens the claim wizard instead of switching tabs.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => HomeShellState();
}

class HomeShellState extends State<HomeShell> {
  int _index = 0;

  void selectTab(int index) => setState(() => _index = index);

  void openClaimForm() =>
      Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => const ClaimFormScreen()));

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      bottom: false,
      child: IndexedStack(
        index: _index,
        children: const [BerandaScreen(), RiwayatScreen(), ProfilScreen()],
      ),
    ),
    bottomNavigationBar: Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      padding: const EdgeInsets.fromLTRB(6, 6, 6, 2),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            _NavItem(
              icon: Icons.home_outlined,
              label: 'Beranda',
              selected: _index == 0,
              onTap: () => selectTab(0),
            ),
            _NavItem(
              icon: Icons.add,
              label: 'Buat Claim',
              selected: false,
              onTap: openClaimForm,
            ),
            _NavItem(
              icon: Icons.history,
              label: 'History',
              selected: _index == 1,
              onTap: () => selectTab(1),
            ),
            _NavItem(
              icon: Icons.person_outline,
              label: 'Profil',
              selected: _index == 2,
              onTap: () => selectTab(2),
            ),
          ],
        ),
      ),
    ),
  );
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Expanded(
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
              decoration: BoxDecoration(
                color: selected ? AppColors.soft : Colors.transparent,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                icon,
                size: 20,
                color: selected ? AppColors.accent : AppColors.textMuted,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? AppColors.accent : AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
