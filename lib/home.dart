import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'models/package_model.dart';

class Home extends StatelessWidget {
  const Home({super.key});

  @override
  Widget build(BuildContext context) {
    final List<PackageModel> packages = [
      PackageModel(
        id: 'basic',
        name: 'Basic',
        duration: 24,
        price: 0.01,
        benefits: ['1 slot for 24 hours'],
        discount: null,
        isActive: true,
      ),
      PackageModel(
        id: 'medium',
        name: 'Medium',
        duration: 72,
        price: 13.5,
        benefits: [
          '1 slot for 3 days',
          '5% discount on further purchases',
        ],
        discount: 5.0,
        isActive: true,
      ),
      PackageModel(
        id: 'advanced',
        name: 'Advanced',
        duration: 720,
        price: 50.0,
        benefits: [
          'Long-term subscription (monthly)',
          'Priority entry',
        ],
        discount: null,
        isActive: true,
      ),
    ];

    Color primaryBlue = const Color(0xFF1565C0);
    Color darkText = Colors.black;
    Color lightBg = Colors.white;

    return Scaffold(
      backgroundColor: lightBg,
      appBar: AppBar(
        backgroundColor: primaryBlue,
        title: const Text('SmartPark Packages',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
            },
            tooltip: 'Logout',
          ),
        ],
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Comparison Section
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: primaryBlue.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: packages
                      .map((pkg) => Expanded(
                            child: Column(
                              children: [
                                Text(pkg.name,
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: primaryBlue,
                                        fontSize: 16)),
                                const SizedBox(height: 6),
                                Text(
                                    '${pkg.duration >= 24 ? (pkg.duration ~/ 24) : pkg.duration} ${pkg.duration >= 24 ? 'day(s)' : 'hour(s)'}',
                                    style: TextStyle(
                                        color: darkText, fontSize: 14)),
                                const SizedBox(height: 4),
                                Text('USD ${pkg.price.toStringAsFixed(2)}',
                                    style: TextStyle(
                                        color: darkText,
                                        fontWeight: FontWeight.w500)),
                              ],
                            ),
                          ))
                      .toList(),
                ),
              ),
              const SizedBox(height: 24),
              Text('Choose Your Package',
                  style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: darkText)),
              const SizedBox(height: 12),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: packages.length,
                itemBuilder: (context, index) {
                  final pkg = packages[index];
                  return Container(
                    margin: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: lightBg,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.08),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                      border: Border.all(color: primaryBlue.withOpacity(0.15)),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(18.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.local_parking,
                                  color: primaryBlue, size: 28),
                              const SizedBox(width: 10),
                              Text(pkg.name,
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 20,
                                      color: darkText)),
                              const Spacer(),
                              if (pkg.discount != null)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: primaryBlue.withOpacity(0.12),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                      '${pkg.discount!.toStringAsFixed(0)}% OFF',
                                      style: TextStyle(
                                          color: primaryBlue,
                                          fontWeight: FontWeight.bold)),
                                ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Icon(Icons.timer,
                                  color: Colors.black54, size: 20),
                              const SizedBox(width: 6),
                              Text(
                                  '${pkg.duration >= 24 ? (pkg.duration ~/ 24) : pkg.duration} ${pkg.duration >= 24 ? 'day(s)' : 'hour(s)'}',
                                  style: TextStyle(color: Colors.black87)),
                              const SizedBox(width: 16),
                              Icon(Icons.attach_money,
                                  color: Colors.black54, size: 20),
                              const SizedBox(width: 6),
                              Text('USD ${pkg.price.toStringAsFixed(2)}',
                                  style: TextStyle(color: Colors.black87)),
                            ],
                          ),
                          const SizedBox(height: 10),
                          ...pkg.benefits.map((b) => Row(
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
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primaryBlue,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onPressed: () {
                                Navigator.pushNamed(
                                  context,
                                  '/checkout',
                                  arguments: pkg,
                                );
                              },
                              child: const Text('Select Package',
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                      color: Colors.white)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
