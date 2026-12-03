import 'package:flutter/material.dart';
import '../authentication/login_page.dart';
import '../services/auth_service.dart';
import '../shared/hd_monitoring_data.dart';
import '../shared/nephora_ui.dart';
import 'edit_profil_page.dart';
import 'ubah_password_page.dart';

class SetelanPage extends StatefulWidget {
  final bool showBackButton;
  final VoidCallback? onProfileUpdated;

  const SetelanPage({
    super.key,
    this.showBackButton = false,
    this.onProfileUpdated,
  });

  @override
  State<SetelanPage> createState() => _SetelanPageState();
}

class _SetelanPageState extends State<SetelanPage> {
  Map<String, String> _profile = const {
    'noRm': AuthService.defaultNoRm,
    'name': AuthService.defaultName,
    'birthDate': AuthService.defaultBirthDate,
    'address': AuthService.defaultAddress,
    'phone': AuthService.defaultPhone,
  };
  HdSettingsPreferences _settings = const HdSettingsPreferences();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final profile = await AuthService.getUserProfile();
    final settings = await HdMonitoringStore.loadSettings();
    if (!mounted) return;
    setState(() {
      _profile = profile;
      _settings = settings;
    });
  }

  Future<void> _updateSettings(HdSettingsPreferences updated) async {
    setState(() => _settings = updated);
    await HdMonitoringStore.saveSettings(updated);
  }

  Future<void> _openEditProfilePage() async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => EditProfilPage(initialProfile: _profile),
      ),
    );

    if (saved == true) {
      await _loadData();
      widget.onProfileUpdated?.call();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profil pasien berhasil diperbarui.'),
          backgroundColor: NephoraColors.primary,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _openChangePasswordPage() async {
    final updated = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => const UbahPasswordPage(),
      ),
    );

    if (updated == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Kata sandi berhasil diperbarui.'),
          backgroundColor: NephoraColors.primary,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _showInfoDialog({
    required String title,
    required String body,
  }) {
    showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            title,
            style: const TextStyle(
              fontSize: 16.5,
              fontWeight: FontWeight.w600,
              color: NephoraColors.navy,
            ),
          ),
          content: Text(
            body,
            style: const TextStyle(
              fontSize: 13.5,
              height: 1.55,
              color: NephoraColors.textMuted,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Tutup',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: NephoraColors.primary,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _confirmLogout() async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            'Keluar dari Akun?',
            style: TextStyle(
              fontSize: 16.5,
              fontWeight: FontWeight.w600,
              color: NephoraColors.navy,
            ),
          ),
          content: const Text(
            'Anda perlu masuk kembali menggunakan Nomor Rekam Medis dan kata sandi untuk mengakses data terapi.',
            style: TextStyle(
              fontSize: 13.5,
              height: 1.5,
              color: NephoraColors.textMuted,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text(
                'Batal',
                style: TextStyle(color: NephoraColors.textMuted),
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: NephoraColors.danger,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: const StadiumBorder(),
              ),
              child: const Text('Keluar'),
            ),
          ],
        );
      },
    );

    if (shouldLogout != true) return;
    await AuthService.logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginPage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final canPop = widget.showBackButton || Navigator.canPop(context);
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final bottomPadding = canPop ? (bottomInset + 28) : (bottomInset + 124);

    return Scaffold(
      backgroundColor: NephoraColors.background,
      body: NephoraPageBackground(
        child: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(20, 12, 20, bottomPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                NephoraHeaderBar(
                  title: 'Profil & Pengaturan',
                  showBackButton: canPop,
                ),
                const SizedBox(height: 16),
                _buildProfileHeroCard(),
                const SizedBox(height: 20),
                const Text(
                  'Informasi Pasien',
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.2,
                    color: NephoraColors.navy,
                  ),
                ),
                const SizedBox(height: 10),
                _buildPatientInfoCard(),
                const SizedBox(height: 20),
                const Text(
                  'Pengingat & Terapi',
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.2,
                    color: NephoraColors.navy,
                  ),
                ),
                const SizedBox(height: 10),
                _buildReminderCard(),
                const SizedBox(height: 20),
                const Text(
                  'Keamanan & Aplikasi',
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.2,
                    color: NephoraColors.navy,
                  ),
                ),
                const SizedBox(height: 10),
                _buildSecurityCard(),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: OutlinedButton.icon(
                    onPressed: _confirmLogout,
                    icon: const Icon(Icons.logout_rounded, size: 19),
                    label: const Text(
                      'Keluar Akun',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: NephoraColors.danger,
                      backgroundColor: Colors.white,
                      side: const BorderSide(color: Color(0xFFF5C2BE)),
                      shape: const StadiumBorder(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileHeroCard() {
    final name = _profile['name'] ?? AuthService.defaultName;
    final noRm = _profile['noRm'] ?? AuthService.defaultNoRm;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            NephoraColors.primary,
            NephoraColors.primaryDeep,
          ],
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(
            color: Color(0x2B0077FF),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            padding: const EdgeInsets.all(2.5),
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: ClipOval(
              child: Image.asset(
                'assets/images/profile_liam.png',
                fit: BoxFit.cover,
                alignment: const Alignment(0, -0.35),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Transform.translate(
              offset: const Offset(0, 7),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'No. Rekam Medis: $noRm',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: Colors.white.withValues(alpha: 0.9),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.workspace_premium_rounded,
                          size: 13,
                          color: Colors.white,
                        ),
                        SizedBox(width: 5),
                        Text(
                          'Level 3 • Pejuang Kesehatan',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          Tooltip(
            message: 'Edit Profil',
            child: Material(
              color: Colors.white.withValues(alpha: 0.2),
              shape: const CircleBorder(),
              child: InkWell(
                onTap: _openEditProfilePage,
                customBorder: const CircleBorder(),
                child: const SizedBox(
                  width: 38,
                  height: 38,
                  child: Icon(
                    Icons.edit_outlined,
                    size: 18,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPatientInfoCard() {
    return NephoraCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Column(
        children: [
          _InfoRowTile(
            icon: Icons.cake_outlined,
            label: 'Tanggal Lahir',
            value: _profile['birthDate'] ?? AuthService.defaultBirthDate,
          ),
          const Divider(height: 1, color: NephoraColors.border),
          _InfoRowTile(
            icon: Icons.phone_outlined,
            label: 'Nomor Telepon',
            value: _profile['phone'] ?? AuthService.defaultPhone,
          ),
          const Divider(height: 1, color: NephoraColors.border),
          _InfoRowTile(
            icon: Icons.location_on_outlined,
            label: 'Alamat',
            value: _profile['address'] ?? AuthService.defaultAddress,
          ),
          const Divider(height: 1, color: NephoraColors.border),
          const _InfoRowTile(
            icon: Icons.local_hospital_outlined,
            label: 'Faskes Rujukan HD',
            value: 'RS Advent Bandar Lampung',
          ),
        ],
      ),
    );
  }

  Widget _buildReminderCard() {
    return NephoraCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Column(
        children: [
          _SwitchRowTile(
            icon: Icons.calendar_today_rounded,
            title: 'Pengingat Jadwal HD',
            subtitle: 'Notifikasi 1 hari & 2 jam sebelum sesi HD',
            value: _settings.reminderJadwalHd,
            onChanged: (val) => _updateSettings(
              HdSettingsPreferences(
                reminderJadwalHd: val,
                reminderCairan: _settings.reminderCairan,
                notifikasiMisi: _settings.notifikasiMisi,
              ),
            ),
          ),
          const Divider(height: 1, color: NephoraColors.border),
          _SwitchRowTile(
            icon: Icons.water_drop_outlined,
            title: 'Pengingat Target Cairan',
            subtitle: 'Bantu pantau batas minum harian pasien',
            value: _settings.reminderCairan,
            onChanged: (val) => _updateSettings(
              HdSettingsPreferences(
                reminderJadwalHd: _settings.reminderJadwalHd,
                reminderCairan: val,
                notifikasiMisi: _settings.notifikasiMisi,
              ),
            ),
          ),
          const Divider(height: 1, color: NephoraColors.border),
          _SwitchRowTile(
            icon: Icons.emoji_events_outlined,
            title: 'Notifikasi Misi Harian',
            subtitle: 'Pengingat Poin Peduli & lencana pencapaian',
            value: _settings.notifikasiMisi,
            onChanged: (val) => _updateSettings(
              HdSettingsPreferences(
                reminderJadwalHd: _settings.reminderJadwalHd,
                reminderCairan: _settings.reminderCairan,
                notifikasiMisi: val,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSecurityCard() {
    return NephoraCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Column(
        children: [
          _ActionRowTile(
            icon: Icons.edit_outlined,
            title: 'Edit Profil Pasien',
            subtitle: 'Ubah nama, tanggal lahir, nomor telepon, dan alamat',
            onTap: _openEditProfilePage,
          ),
          const Divider(height: 1, color: NephoraColors.border),
          _ActionRowTile(
            icon: Icons.lock_outline_rounded,
            title: 'Ubah Kata Sandi',
            subtitle: 'Perbarui keamanan akses akun pasien',
            onTap: _openChangePasswordPage,
          ),
          const Divider(height: 1, color: NephoraColors.border),
          _ActionRowTile(
            icon: Icons.verified_user_outlined,
            title: 'Privasi & Keamanan Data',
            subtitle: 'Perlindungan catatan medis pasien',
            onTap: () => _showInfoDialog(
              title: 'Privasi Data Medis',
              body:
                  'Seluruh data identitas dan riwayat pemantauan hemodialisis disimpan secara aman pada perangkat dan hanya digunakan untuk membantu pemantauan terapi pasien.',
            ),
          ),
          const Divider(height: 1, color: NephoraColors.border),
          _ActionRowTile(
            icon: Icons.info_outline_rounded,
            title: 'Tentang Nephora',
            subtitle: 'Versi 1.0.0 • Tim nyawIT GIRL',
            onTap: () => _showInfoDialog(
              title: 'Nephora v1.0.0',
              body:
                  'Nephora adalah aplikasi Gamified Healthcare untuk mendukung pemantauan terapi hemodialisis secara terstruktur.\n\nDikembangkan oleh Tim nyawIT GIRL — Universitas Lampung.',
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRowTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRowTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: NephoraColors.primarySoft,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: NephoraColors.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: NephoraColors.textMuted,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                    color: NephoraColors.navy,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SwitchRowTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SwitchRowTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: NephoraColors.primarySoft,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: NephoraColors.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                    color: NephoraColors.navy,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: NephoraColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: Colors.white,
            activeTrackColor: NephoraColors.primary,
          ),
        ],
      ),
    );
  }
}

class _ActionRowTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ActionRowTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: NephoraColors.primarySoft,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 18, color: NephoraColors.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                      color: NephoraColors.navy,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: NephoraColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: NephoraColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}
