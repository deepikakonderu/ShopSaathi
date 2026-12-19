import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../localization/app_strings.dart';
import '../models/app_models.dart';
import '../services/api_services.dart';

class ProfileLoginPage extends StatefulWidget {
  final ShopProfile? existingProfile;
  final ValueChanged<ShopProfile> onProfileSaved;

  const ProfileLoginPage({
    super.key,
    this.existingProfile,
    required this.onProfileSaved,
  });

  @override
  State<ProfileLoginPage> createState() => _ProfileLoginPageState();
}

class _ProfileLoginPageState extends State<ProfileLoginPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _ownerCtrl;
  late TextEditingController _shopCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _emailCtrl;
  late TextEditingController _addressCtrl;
  late TextEditingController _upiCtrl;
  late TextEditingController _gstCtrl;

  String _selectedCategory = 'Kirana / General Store';
  String _selectedLangCode = 'en-IN';

  final List<String> _categories = [
    'Kirana / General Store',
    'Medical / Pharmacy',
    'Fruits & Vegetables',
    'Dairy & Bakery',
    'Hardware & Electrical',
    'Clothing & Garments',
  ];

  @override
  void initState() {
    super.initState();
    final p = widget.existingProfile;
    _ownerCtrl = TextEditingController(text: p?.ownerName ?? '');
    _shopCtrl = TextEditingController(text: p?.shopName ?? '');
    _phoneCtrl = TextEditingController(text: p?.phone ?? '');
    _emailCtrl = TextEditingController(text: p?.email ?? '');
    _addressCtrl = TextEditingController(text: p?.shopAddress ?? '');
    _upiCtrl = TextEditingController(text: p?.upiId ?? '');
    _gstCtrl = TextEditingController(text: p?.gstNumber ?? '');
    if (p != null) {
      _selectedCategory = p.shopCategory;
      _selectedLangCode = p.languageCode;
    }
  }

  @override
  void dispose() {
    _ownerCtrl.dispose();
    _shopCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _addressCtrl.dispose();
    _upiCtrl.dispose();
    _gstCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final profile = ShopProfile(
      ownerName: _ownerCtrl.text.trim(),
      shopName: _shopCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      shopAddress: _addressCtrl.text.trim(),
      shopCategory: _selectedCategory,
      languageCode: _selectedLangCode,
      upiId: _upiCtrl.text.trim(),
      gstNumber: _gstCtrl.text.trim(),
    );

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('shop_profile', profile.encode());
    await N8nWebhookService.sendEvent('profile-sync', profile.toJson());
    widget.onProfileSaved(profile);
  }

  String _tr(String key) => AppStrings.t(_selectedLangCode, key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Banner
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF0F766E), Color(0xFF14B8A6)],
                    ),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.storefront_rounded, color: Colors.white, size: 42),
                      const SizedBox(height: 12),
                      Text(
                        _tr('login_title'),
                        style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _tr('login_subtitle'),
                        style: const TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Preferred Language Selector (Live Preview)
                Text(
                  _tr('preferred_language'),
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: kSupportedLanguages.map((lang) {
                    final selected = lang.code == _selectedLangCode;
                    return ChoiceChip(
                      label: Text('${lang.nativeName} • ${lang.name}'),
                      selected: selected,
                      selectedColor: const Color(0xFFCCFBF1),
                      onSelected: (_) => setState(() => _selectedLangCode = lang.code),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),

                // Profile Form Card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        TextFormField(
                          controller: _ownerCtrl,
                          decoration: InputDecoration(
                            labelText: _tr('owner_name'),
                            prefixIcon: const Icon(Icons.person_outline),
                            border: const OutlineInputBorder(),
                          ),
                          validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _shopCtrl,
                          decoration: InputDecoration(
                            labelText: _tr('shop_name'),
                            prefixIcon: const Icon(Icons.store_outlined),
                            border: const OutlineInputBorder(),
                          ),
                          validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _phoneCtrl,
                          keyboardType: TextInputType.phone,
                          decoration: InputDecoration(
                            labelText: _tr('phone'),
                            prefixIcon: const Icon(Icons.phone_outlined),
                            border: const OutlineInputBorder(),
                          ),
                          validator: (v) => (v == null || v.trim().length < 10) ? 'Enter valid number' : null,
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          value: _selectedCategory,
                          decoration: InputDecoration(
                            labelText: _tr('shop_category'),
                            prefixIcon: const Icon(Icons.category_outlined),
                            border: const OutlineInputBorder(),
                          ),
                          items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                          onChanged: (v) => setState(() => _selectedCategory = v!),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _addressCtrl,
                          decoration: InputDecoration(
                            labelText: _tr('shop_address'),
                            prefixIcon: const Icon(Icons.location_on_outlined),
                            border: const OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _emailCtrl,
                          keyboardType: TextInputType.emailAddress,
                          decoration: InputDecoration(
                            labelText: _tr('email'),
                            prefixIcon: const Icon(Icons.email_outlined),
                            border: const OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _upiCtrl,
                          decoration: InputDecoration(
                            labelText: _tr('upi_id'),
                            prefixIcon: const Icon(Icons.qr_code_2_outlined),
                            border: const OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _gstCtrl,
                          decoration: InputDecoration(
                            labelText: _tr('gst_number'),
                            prefixIcon: const Icon(Icons.receipt_long_outlined),
                            border: const OutlineInputBorder(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton.icon(
                    onPressed: _submit,
                    icon: const Icon(Icons.arrow_forward_rounded),
                    label: Text(_tr('save_continue'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
