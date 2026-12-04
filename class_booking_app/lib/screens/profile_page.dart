import 'package:material_ui/material_ui.dart';

import '../models/user_profile.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key, required this.profile});

  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const CircleAvatar(radius: 48, child: Icon(Icons.person, size: 52)),
            const SizedBox(height: 32),
            ListTile(
              leading: const Icon(Icons.person_outline),
              title: const Text('Full name'),
              subtitle: Text(profile.fullName),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.email_outlined),
              title: const Text('Email address'),
              subtitle: Text(profile.email),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.cake_outlined),
              title: const Text('Date of birth'),
              subtitle: Text(profile.dateOfBirthLabel),
            ),
          ],
        ),
      ),
    );
  }
}
