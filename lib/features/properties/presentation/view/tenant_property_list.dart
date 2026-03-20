import 'package:flutter/material.dart';

class TenantPropertyListScreen extends StatelessWidget {
  static const String route = '/tenant-properties';

  const TenantPropertyListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Properties')),
      body: const Center(child: Text('Tenant Property List')),
    );
  }
}
