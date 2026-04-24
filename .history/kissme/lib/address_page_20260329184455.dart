import 'package:flutter/material.dart';
import '../services/address_service.dart';

// ─── Design Tokens ────────────────────────────────────────────────────────────
class AppColors {
  static const background   = Color(0xFFFDF5F5);
  static const surface      = Color(0xFFFFFFFF);
  static const cardSurface  = Color(0xFFFFF0F0);
  static const primary      = Color(0xFFE8637A);
  static const primaryLight = Color(0xFFF5A3B0);
  static const primaryPale  = Color(0xFFFCE8EC);
  static const accent       = Color(0xFFFF8FA3);
  static const textDark     = Color(0xFF2D1B1E);
  static const textMid      = Color(0xFF7A5560);
  static const textLight    = Color(0xFFB89AA0);
  static const green        = Color(0xFF5DB996);
  static const greenPale    = Color(0xFFE8F8F2);
}

// ─── AddressPage ──────────────────────────────────────────────────────────────
class AddressPage extends StatefulWidget {
  final String token;
  const AddressPage({super.key, required this.token});

  @override
  State<AddressPage> createState() => _AddressPageState();
}

class _AddressPageState extends State<AddressPage> {
  List addresses = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadAddresses();
  }

  Future<void> _loadAddresses() async {
    try {
      final data = await AddressService.getAddresses(widget.token);
      setState(() {
        addresses = data;
        loading   = false;
      });
    } catch (_) {
      setState(() => loading = false);
    }
  }

  void _showSnack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: isError ? AppColors.primary : AppColors.green,
        behavior: SnackBarBehavior.floating,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        content: Text(msg, style: const TextStyle(color: Colors.white)),
      ),
    );
  }

  Future<void> _deleteAddress(int id) async {
    await AddressService.deleteAddress(widget.token, id);
    await _loadAddresses();
    _showSnack("Address removed");
  }

  // ── Build ─────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [

            // ── Top bar ──────────────────────────────────────────────────
            Container(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                borderRadius:
                    BorderRadius.vertical(bottom: Radius.circular(28)),
                boxShadow: [
                  BoxShadow(
                    color: Color(0x12000000),
                    blurRadius: 16,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 40, height: 40,
                      decoration: const BoxDecoration(
                        color: AppColors.primaryPale,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.arrow_back_ios_new_rounded,
                          size: 16, color: AppColors.primary),
                    ),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "My Addresses",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textDark,
                            letterSpacing: 0.3,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          "Manage your delivery locations",
                          style: TextStyle(
                              fontSize: 11, color: AppColors.textLight),
                        ),
                      ],
                    ),
                  ),
                  // Add button
                  GestureDetector(
                    onTap: () => _showAddressSheet(),
                    child: Container(
                      width: 40, height: 40,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [AppColors.primary, AppColors.accent],
                        ),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Color(0x30E8637A),
                            blurRadius: 10,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const Icon(Icons.add_rounded,
                          color: Colors.white, size: 22),
                    ),
                  ),
                ],
              ),
            ),

            // ── Body ─────────────────────────────────────────────────────
            Expanded(
              child: loading
                  ? const Center(
                      child: CircularProgressIndicator(
                          color: AppColors.primary, strokeWidth: 2),
                    )
                  : addresses.isEmpty
                      ? _emptyState()
                      : RefreshIndicator(
                          color: AppColors.primary,
                          onRefresh: _loadAddresses,
                          child: ListView.builder(
                            padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
                            itemCount: addresses.length,
                            itemBuilder: (_, i) =>
                                _addressCard(addresses[i]),
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Empty state ───────────────────────────────────────────────────────────
  Widget _emptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 90, height: 90,
            decoration: const BoxDecoration(
              color: AppColors.primaryPale,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.location_off_rounded,
                color: AppColors.primary, size: 40),
          ),
          const SizedBox(height: 18),
          const Text(
            "No addresses yet",
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            "Add a delivery location to get started",
            style: TextStyle(fontSize: 13, color: AppColors.textLight),
          ),
          const SizedBox(height: 24),
          GestureDetector(
            onTap: () => _showAddressSheet(),
            child: Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 28, vertical: 12),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primary, AppColors.accent],
                ),
                borderRadius: BorderRadius.circular(14),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x30E8637A),
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: const Text(
                "Add Address",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Address card ──────────────────────────────────────────────────────────
  Widget _addressCard(Map address) {
    final bool isDefault = address["is_default"] == true;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: isDefault
            ? Border.all(color: AppColors.primary, width: 1.8)
            : null,
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F000000),
            blurRadius: 14,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          // ── Card header ────────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.fromLTRB(16, 14, 12, 12),
            decoration: BoxDecoration(
              color: isDefault ? AppColors.primaryPale : AppColors.background,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Row(
              children: [
                Container(
                  width: 36, height: 36,
                  decoration: BoxDecoration(
                    color: isDefault
                        ? AppColors.primary
                        : AppColors.primaryPale,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.home_rounded,
                    color: isDefault ? Colors.white : AppColors.primary,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    address["name"] ?? "",
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                      color: AppColors.textDark,
                    ),
                  ),
                ),
                if (isDefault)
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Text(
                      "Default",
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                const SizedBox(width: 6),
                // Options menu
                PopupMenuButton(
                  icon: Container(
                    width: 30, height: 30,
                    decoration: const BoxDecoration(
                      color: AppColors.primaryPale,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.more_vert_rounded,
                        size: 16, color: AppColors.primary),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  color: AppColors.surface,
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      onTap: () => Future.delayed(
                        const Duration(milliseconds: 100),
                        () => _showAddressSheet(address),
                      ),
                      child: Row(
                        children: const [
                          Icon(Icons.edit_rounded,
                              size: 16, color: AppColors.primary),
                          SizedBox(width: 10),
                          Text("Edit",
                              style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textDark)),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      onTap: () => _deleteAddress(address["id"]),
                      child: Row(
                        children: const [
                          Icon(Icons.delete_outline_rounded,
                              size: 16, color: Color(0xFFE05C5C)),
                          SizedBox(width: 10),
                          Text("Delete",
                              style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFFE05C5C))),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // ── Card body ──────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              children: [
                _infoRow(Icons.person_rounded,
                    address["recipient_name"] ?? ""),
                const SizedBox(height: 8),
                _infoRow(
                    Icons.phone_rounded, address["phone"] ?? ""),
                const SizedBox(height: 10),
                Container(height: 1, color: const Color(0xFFF0E0E4)),
                const SizedBox(height: 10),
                _infoRow(
                  Icons.location_on_rounded,
                  "${address["street"]}, ${address["city"]}, ${address["state"]}, ${address["country"]}",
                  multiline: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String text, {bool multiline = false}) {
    return Row(
      crossAxisAlignment:
          multiline ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        Container(
          width: 28, height: 28,
          decoration: const BoxDecoration(
            color: AppColors.primaryPale,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 13, color: AppColors.primary),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textMid,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }

  // ── Add / edit bottom sheet ───────────────────────────────────────────────
  void _showAddressSheet([Map? address]) {
    final name      = TextEditingController(text: address?["name"] ?? "");
    final recipient = TextEditingController(text: address?["recipient_name"] ?? "");
    final phone     = TextEditingController(text: address?["phone"] ?? "");
    final street    = TextEditingController(text: address?["street"] ?? "");
    final city      = TextEditingController(text: address?["city"] ?? "");
    final state     = TextEditingController(text: address?["state"] ?? "");
    final country   = TextEditingController(text: address?["country"] ?? "");

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 30),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // Drag handle
              Center(
                child: Container(
                  width: 40, height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8D0D4),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),

              const SizedBox(height: 18),

              // Title
              Row(
                children: [
                  Container(
                    width: 40, height: 40,
                    decoration: const BoxDecoration(
                      color: AppColors.primaryPale,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.location_on_rounded,
                        color: AppColors.primary, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    address == null ? "Add New Address" : "Edit Address",
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textDark,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Fields
              _sheetField("Label (e.g. Home)", name,
                  icon: Icons.bookmark_rounded),
              _sheetField("Recipient Name", recipient,
                  icon: Icons.person_rounded),
              _sheetField("Phone Number", phone,
                  icon: Icons.phone_rounded,
                  keyboardType: TextInputType.phone),
              _sheetField("Street", street,
                  icon: Icons.location_on_rounded),
              Row(
                children: [
                  Expanded(
                      child: _sheetField("City", city,
                          icon: Icons.location_city_rounded)),
                  const SizedBox(width: 10),
                  Expanded(
                      child: _sheetField("State", state,
                          icon: Icons.map_rounded)),
                ],
              ),
              _sheetField("Country", country,
                  icon: Icons.flag_rounded),

              const SizedBox(height: 6),

              // Buttons
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        height: 50,
                        decoration: BoxDecoration(
                          color: AppColors.primaryPale,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Center(
                          child: Text(
                            "Cancel",
                            style: TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GestureDetector(
                      onTap: () async {
                        final data = {
                          "name": name.text,
                          "recipient_name": recipient.text,
                          "phone": phone.text,
                          "street": street.text,
                          "city": city.text,
                          "state": state.text,
                          "country": country.text,
                        };
                        if (address == null) {
                          await AddressService.addAddress(
                              widget.token, data);
                        } else {
                          await AddressService.updateAddress(
                              widget.token, address["id"], data);
                        }
                        Navigator.pop(context);
                        await _loadAddresses();
                        _showSnack(address == null
                            ? "Address added 📍"
                            : "Address updated ✓");
                      },
                      child: Container(
                        height: 50,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [AppColors.primary, AppColors.accent],
                          ),
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x30E8637A),
                              blurRadius: 10,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: const Center(
                          child: Text(
                            "Save Address",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sheetField(
    String label,
    TextEditingController controller, {
    IconData? icon,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        style: const TextStyle(fontSize: 13, color: AppColors.textDark),
        decoration: InputDecoration(
          labelText: label,
          labelStyle:
              const TextStyle(fontSize: 12, color: AppColors.textLight),
          prefixIcon: icon != null
              ? Icon(icon, size: 17, color: AppColors.primaryLight)
              : null,
          filled: true,
          fillColor: AppColors.background,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
                color: AppColors.primaryLight, width: 1.5),
          ),
          contentPadding:
              const EdgeInsets.symmetric(vertical: 13, horizontal: 14),
        ),
      ),
    );
  }
}