import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

void showLogoutDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Log out'),
      content: const Text('Are you sure you want to log out?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(minimumSize: const Size(100, 40)),
          onPressed: () async {
            // Close the dialog first.
            Navigator.pop(ctx);

            // No Navigator to LoginScreen here. AuthGate shows it after sign out.
            await FirebaseAuth.instance.signOut();
          },
          child: const Text('Log out'),
        ),
      ],
    ),
  );
}

List<Widget> logoutActions(BuildContext context) {
  return [
    IconButton(
      icon: const Icon(Icons.logout),
      tooltip: 'Log out',
      onPressed: () => showLogoutDialog(context),
    ),
  ];
}