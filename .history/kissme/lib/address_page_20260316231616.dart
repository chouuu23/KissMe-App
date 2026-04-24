import 'package:flutter/material.dart';
import '../services/address_service.dart';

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
    loadAddresses();
  }

  Future<void> loadAddresses() async {

    try {

      final data = await AddressService.getAddresses(widget.token);

      setState(() {
        addresses = data;
        loading = false;
      });

    } catch (e) {

      setState(() {
        loading = false;
      });

    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: const Color(0xFFD8C3C3),

      body: SafeArea(
        child: Column(
          children: [

            /// HEADER
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              child: Row(
                children: [

                  IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () {
                      Navigator.pop(context);
                    },
                  ),

                  const Expanded(
                    child: Center(
                      child: Text(
                        "My Addresses",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                  IconButton(
                    icon: const Icon(Icons.add, color: Colors.redAccent),
                    onPressed: () {
                      showAddressDialog();
                    },
                  ),

                ],
              ),
            ),

            /// BODY
            Expanded(
              child: loading
                  ? const Center(child: CircularProgressIndicator())
                  : addresses.isEmpty
                      ? const Center(child: Text("No address found"))
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                          itemCount: addresses.length,
                          itemBuilder: (context, index) {
                            return buildAddressCard(addresses[index]);
                          },
                        ),
            ),

          ],
        ),
      ),
    );
  }

  Widget buildAddressCard(Map address) {

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),

      decoration: BoxDecoration(
        color: Colors.white70,
        borderRadius: BorderRadius.circular(12),
        border: address["is_default"] == true
            ? Border.all(color: Colors.redAccent, width: 2)
            : null,
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          /// HEADER
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [

              Row(
                children: [

                  const Icon(Icons.home_outlined, color: Colors.redAccent),

                  const SizedBox(width: 8),

                  Text(
                    address["name"] ?? "",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),

                  if (address["is_default"] == true)
                    Container(
                      margin: const EdgeInsets.only(left: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.redAccent.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        "Default",
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.redAccent,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    )

                ],
              ),

              PopupMenuButton(

                itemBuilder: (context) => [

                  PopupMenuItem(
                    child: const Text("Edit"),
                    onTap: () {
                      Future.delayed(
                        const Duration(milliseconds: 100),
                        () => showAddressDialog(address),
                      );
                    },
                  ),

                  PopupMenuItem(
                    child: const Text("Delete"),
                    onTap: () {
                      deleteAddress(address["id"]);
                    },
                  ),

                ],

              )

            ],
          ),

          const SizedBox(height: 12),

          Row(
            children: [

              const Icon(Icons.person_outline, size: 16),

              const SizedBox(width: 8),

              Text(address["recipient_name"] ?? "")

            ],
          ),

          const SizedBox(height: 6),

          Row(
            children: [

              const Icon(Icons.phone_outlined, size: 16),

              const SizedBox(width: 8),

              Text(address["phone"] ?? "")

            ],
          ),

          const SizedBox(height: 8),
          const Divider(),
          const SizedBox(height: 8),

          Row(
            children: [

              const Icon(Icons.location_on_outlined, size: 16),

              const SizedBox(width: 8),

              Expanded(
                child: Text(
                  "${address["street"]}, ${address["city"]}, ${address["state"]}, ${address["country"]}",
                ),
              ),

            ],
          ),

        ],
      ),
    );
  }

  void deleteAddress(int id) async {

    await AddressService.deleteAddress(widget.token, id);

    loadAddresses();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Address deleted")),
    );
  }

  void showAddressDialog([Map? address]) {

    final name = TextEditingController(text: address?["name"] ?? "");
    final recipient = TextEditingController(text: address?["recipient_name"] ?? "");
    final phone = TextEditingController(text: address?["phone"] ?? "");
    final street = TextEditingController(text: address?["street"] ?? "");
    final city = TextEditingController(text: address?["city"] ?? "");
    final state = TextEditingController(text: address?["state"] ?? "");
    final country = TextEditingController(text: address?["country"] ?? "");

    showDialog(

      context: context,

      builder: (context) {

        return AlertDialog(

          title: Text(address == null ? "Add Address" : "Edit Address"),

          content: SingleChildScrollView(

            child: Column(
              children: [

                textField("Name", name),
                textField("Recipient", recipient),
                textField("Phone", phone),
                textField("Street", street),
                textField("City", city),
                textField("State", state),
                textField("Country", country),

              ],
            ),

          ),

          actions: [

            TextButton(
              child: const Text("Cancel"),
              onPressed: () {
                Navigator.pop(context);
              },
            ),

            TextButton(
              child: const Text("Save"),
              onPressed: () async {

                Map data = {
                  "name": name.text,
                  "recipient_name": recipient.text,
                  "phone": phone.text,
                  "street": street.text,
                  "city": city.text,
                  "state": state.text,
                  "country": country.text
                };

                if (address == null) {
                  await AddressService.addAddress(widget.token, data);
                } else {
                  await AddressService.updateAddress(widget.token, address["id"], data);
                }

                Navigator.pop(context);

                loadAddresses();
              },
            ),

          ],

        );

      },

    );
  }

  Widget textField(String label, TextEditingController controller) {

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),

      child: TextField(

        controller: controller,

        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),

      ),

    );
  }
}