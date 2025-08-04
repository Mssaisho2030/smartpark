import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'payment_service.dart';
import 'models/package_model.dart';

class CheckoutPage extends StatefulWidget {
  final PackageModel package;
  const CheckoutPage({Key? key, required this.package}) : super(key: key);

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _rfidController = TextEditingController();
  bool _isLoading = false;
  String? _resultMessage;

  Future<void> _handleOrder() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isLoading = true;
      _resultMessage = null;
    });
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      setState(() {
        _isLoading = false;
        _resultMessage = 'User not logged in.';
      });
      return;
    }
    // Check available spots before payment
    final spotsSnapshot =
        await FirebaseDatabase.instance.ref('availableSpots').get();
    final spots = spotsSnapshot.value;
    if (spots == null ||
        (spots is int && spots <= 0) ||
        (spots is num && spots.toInt() <= 0)) {
      setState(() {
        _isLoading = false;
        _resultMessage =
            'There is no available parking spot, please try again later.';
      });
      return;
    }
    try {
      final paymentMsg = await makePayment(
        _phoneController.text.trim(),
        widget.package.price,
        '${widget.package.name} Parking Package',
      );
      if (paymentMsg.toLowerCase().contains('success')) {
        // Save to Firestore
        await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
          'name': _nameController.text.trim(),
          'phone': _phoneController.text.trim(),
          'rfidCardId': _rfidController.text.trim(),
          'packageId': widget.package.id,
          'subscriptionStatus': 'active',
          'subscriptionStart': DateTime.now().toIso8601String(),
          'subscriptionEnd': DateTime.now()
              .add(Duration(hours: widget.package.duration))
              .toIso8601String(),
        }, SetOptions(merge: true));
        // Save to Realtime DB only if payment is successful
        await FirebaseDatabase.instance
            .ref('/${_rfidController.text.trim()}')
            .set(1);
        setState(() {
          _resultMessage = 'Payment successful! Subscription activated.';
        });
      } else {
        setState(() {
          _resultMessage = 'Payment failed: $paymentMsg';
        });
      }
    } catch (e) {
      setState(() {
        _resultMessage = 'Error: $e';
      });
    }
    setState(() {
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final Color primaryBlue = const Color(0xFF1565C0);
    final Color darkText = Colors.black;
    final Color lightBg = Colors.white;
    return Scaffold(
      backgroundColor: lightBg,
      appBar: AppBar(
        backgroundColor: primaryBlue,
        title: Text('Checkout - ${widget.package.name}',
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Package summary card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  margin: const EdgeInsets.only(bottom: 24),
                  decoration: BoxDecoration(
                    color: primaryBlue.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.local_parking,
                              color: primaryBlue, size: 28),
                          const SizedBox(width: 10),
                          Text(widget.package.name,
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 20,
                                  color: primaryBlue)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(Icons.timer, color: Colors.black54, size: 20),
                          const SizedBox(width: 6),
                          Text(
                              '${widget.package.duration >= 24 ? (widget.package.duration ~/ 24) : widget.package.duration} ${widget.package.duration >= 24 ? 'day(s)' : 'hour(s)'}',
                              style: TextStyle(color: Colors.black87)),
                          const SizedBox(width: 16),
                          Icon(Icons.attach_money,
                              color: Colors.black54, size: 20),
                          const SizedBox(width: 6),
                          Text('USD ${widget.package.price.toStringAsFixed(2)}',
                              style: TextStyle(color: Colors.black87)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ...widget.package.benefits.map((b) => Row(
                            children: [
                              Icon(Icons.check_circle,
                                  color: primaryBlue, size: 18),
                              const SizedBox(width: 6),
                              Expanded(
                                  child: Text(b,
                                      style: TextStyle(
                                          color: darkText, fontSize: 15))),
                            ],
                          )),
                      if (widget.package.discount != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: primaryBlue.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                                '${widget.package.discount!.toStringAsFixed(0)}% OFF',
                                style: TextStyle(
                                    color: primaryBlue,
                                    fontWeight: FontWeight.bold)),
                          ),
                        ),
                    ],
                  ),
                ),
                Text('Enter Your Details',
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: darkText)),
                const SizedBox(height: 18),
                TextFormField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: 'Full Name',
                    prefixIcon: Icon(Icons.person, color: primaryBlue),
                    filled: true,
                    fillColor: lightBg,
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  validator: (v) =>
                      v == null || v.isEmpty ? 'Enter your name' : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _phoneController,
                  decoration: InputDecoration(
                    labelText: 'Phone Number',
                    prefixIcon: Icon(Icons.phone, color: primaryBlue),
                    filled: true,
                    fillColor: lightBg,
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  keyboardType: TextInputType.phone,
                  validator: (v) =>
                      v == null || v.isEmpty ? 'Enter your phone number' : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _rfidController,
                  decoration: InputDecoration(
                    labelText: 'RFID Card ID',
                    prefixIcon: Icon(Icons.credit_card, color: primaryBlue),
                    filled: true,
                    fillColor: lightBg,
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  validator: (v) =>
                      v == null || v.isEmpty ? 'Enter your RFID card ID' : null,
                ),
                const SizedBox(height: 30),
                _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryBlue,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: _handleOrder,
                          child: const Text('Order & Pay',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                  color: Colors.white)),
                        ),
                      ),
                if (_resultMessage != null) ...[
                  const SizedBox(height: 20),
                  Text(_resultMessage!,
                      style: TextStyle(
                          color: _resultMessage!.contains('success')
                              ? Colors.green
                              : Colors.red,
                          fontWeight: FontWeight.bold,
                          fontSize: 16)),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
