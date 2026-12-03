import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/auth_service.dart';
import '../shared/nephora_ui.dart';

class EditProfilPage extends StatefulWidget {
  final Map<String, String> initialProfile;

  const EditProfilPage({
    super.key,
    required this.initialProfile,
  });

  @override
  State<EditProfilPage> createState() => _EditProfilPageState();
}

class _EditProfilPageState extends State<EditProfilPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _birthDateController;
  late final TextEditingController _phoneController;
  late final TextEditingController _addressController;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.initialProfile['name'] ?? AuthService.defaultName,
    );
    _birthDateController = TextEditingController(
      text: widget.initialProfile['birthDate'] ?? AuthService.defaultBirthDate,
    );
    _phoneController = TextEditingController(
      text: widget.initialProfile['phone'] ?? AuthService.defaultPhone,
    );
    _addressController = TextEditingController(
      text: widget.initialProfile['address'] ?? AuthService.defaultAddress,
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _birthDateController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (_isSaving) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    await AuthService.updateUserProfile(
      name: _nameController.text,
      birthDate: _birthDateController.text,
      address: _addressController.text,
      phone: _phoneController.text,
    );
    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final noRm = widget.initialProfile['noRm'] ?? AuthService.defaultNoRm;

    return Scaffold(
      backgroundColor: NephoraColors.background,
      body: NephoraPageBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const NephoraHeaderBar(
                    title: 'Edit Profil',
                    showBackButton: true,
                  ),
                  const SizedBox(height: 18),
                  Center(
                    child: Column(
                      children: [
                        Container(
                          width: 78,
                          height: 78,
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            border: Border.all(color: NephoraColors.border),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x0F0D1B34),
                                blurRadius: 12,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                          child: ClipOval(
                            child: Image.asset(
                              'assets/images/profile_liam.png',
                              fit: BoxFit.cover,
                              alignment: const Alignment(0, -0.35),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        NephoraPillBadge(
                          label: 'No. RM: $noRm',
                          icon: Icons.badge_outlined,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  NephoraCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _ProfileFormField(
                          label: 'Nama Lengkap',
                          hintText: 'Masukkan nama lengkap',
                          controller: _nameController,
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Nama wajib diisi'
                              : null,
                        ),
                        const SizedBox(height: 14),
                        _ProfileFormField(
                          label: 'Tanggal Lahir',
                          hintText: 'Contoh: 1 Juli 2020',
                          controller: _birthDateController,
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Tanggal lahir wajib diisi'
                              : null,
                        ),
                        const SizedBox(height: 14),
                        _ProfileFormField(
                          label: 'Nomor Telepon',
                          hintText: 'Masukkan nomor telepon aktif',
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          validator: AuthService.validatePhone,
                        ),
                        const SizedBox(height: 14),
                        _ProfileFormField(
                          label: 'Alamat',
                          hintText: 'Masukkan alamat lengkap',
                          controller: _addressController,
                          maxLines: 2,
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Alamat wajib diisi'
                              : null,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  SizedBox(
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _isSaving ? null : _saveProfile,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: NephoraColors.primary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: const StadiumBorder(),
                      ),
                      child: _isSaving
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              'Simpan Perubahan',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileFormField extends StatelessWidget {
  final String label;
  final String hintText;
  final TextEditingController controller;
  final TextInputType keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final int maxLines;
  final String? Function(String?)? validator;

  const _ProfileFormField({
    required this.label,
    required this.hintText,
    required this.controller,
    this.keyboardType = TextInputType.text,
    this.inputFormatters,
    this.maxLines = 1,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: NephoraColors.navy,
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          maxLines: maxLines,
          validator: validator,
          style: const TextStyle(
            fontSize: 14,
            color: NephoraColors.textPrimary,
          ),
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: const TextStyle(
              fontSize: 13.5,
              color: Color(0xFF94A3B8),
            ),
            filled: true,
            fillColor: const Color(0xFFF3F6FA),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 13,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: NephoraColors.primary,
                width: 1.4,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
