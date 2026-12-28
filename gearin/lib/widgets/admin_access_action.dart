import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/admin_auth_provider.dart';
import '../screens/admin_login_screen.dart';

class AdminAccessAction extends StatelessWidget {
  const AdminAccessAction({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AdminAuthProvider>(
      builder: (context, auth, child) => IconButton(
        tooltip: auth.isAuthenticated ? 'Keluar dari admin' : 'Login admin',
        onPressed: !auth.isInitialized
            ? null
            : () async {
                if (auth.isAuthenticated) {
                  auth.logout();
                  return;
                }
                await Navigator.push<bool>(
                  context,
                  MaterialPageRoute<bool>(
                    builder: (_) => const AdminLoginScreen(),
                  ),
                );
              },
        icon: Icon(
          auth.isAuthenticated
              ? Icons.lock_open_outlined
              : Icons.admin_panel_settings_outlined,
        ),
      ),
    );
  }
}
