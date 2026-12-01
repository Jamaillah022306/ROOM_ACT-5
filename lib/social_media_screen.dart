import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'social_media/social_media.dart';

class SocialMediaScreen extends StatelessWidget {
  // Gi-keep ra ni para dili mag-error ang main_screen.dart.
  // Ang gigamit sa newsfeed kay ang instagramUsername sa ubos.
  final String username;

  const SocialMediaScreen({
    super.key,
    this.username = 'admin',
  });

  // Mga account details (usba lang diri kung gusto nimo)
  static const String facebookName = 'Jamaillah Santi';
  static const String instagramUsername = 'jammmyyy';
  static const String youtubeHandle = '@jamjam';

  Widget buildAccount(
    BuildContext context,
    IconData icon,
    String name,
    String accountName, {
    VoidCallback? onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon, color: AppColors.maroon, size: 30),
        title: Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(accountName),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap ??
            () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('$name: $accountName'),
                  backgroundColor: AppColors.maroon,
                ),
              );
            },
      ),
    );
  }

  void openNewsfeed(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const SocialMediaPage(username: instagramUsername),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 500),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Connect With Me',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: AppColors.maroon,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text('Choose a social media account to open.'),
                  const SizedBox(height: 20),
                  buildAccount(
                    context,
                    Icons.facebook,
                    'Facebook',
                    facebookName,
                  ),
                  // Instagram opens the newsfeed
                  buildAccount(
                    context,
                    Icons.camera_alt,
                    'Instagram',
                    '@$instagramUsername',
                    onTap: () => openNewsfeed(context),
                  ),
                  buildAccount(
                    context,
                    Icons.play_circle_fill,
                    'YouTube',
                    youtubeHandle,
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