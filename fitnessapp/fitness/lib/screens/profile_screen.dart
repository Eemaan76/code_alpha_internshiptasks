import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/fitness_profile_store.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  FitnessProfile _profile = FitnessProfile.defaults();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final profile = await FitnessAppStore.loadProfile();
    setState(() => _profile = profile);
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    return Scaffold(
      backgroundColor: const Color(0xFF070707),
      appBar: AppBar(
        title: Text('Profile', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Center(
            child: Column(
              children: [
                CircleAvatar(
                  radius: 48,
                  backgroundImage: user?.photoURL != null ? NetworkImage(user!.photoURL!) : null,
                  backgroundColor: const Color(0xFFFFA000).withValues(alpha: 0.2),
                  child: user?.photoURL == null
                      ? const Icon(Icons.person, size: 48, color: Color(0xFFFFA000))
                      : null,
                ),
                const SizedBox(height: 12),
                Text(user?.displayName ?? _profile.name,
                    style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w800, color: Colors.white)),
                Text(user?.email ?? 'No email',
                    style: GoogleFonts.poppins(fontSize: 13, color: Colors.white70)),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _section('Fitness Profile', [
            _infoRow('Age', '${_profile.age}'),
            _infoRow('Weight', '${_profile.weightKg} kg'),
            _infoRow('Height', '${_profile.heightCm} cm'),
            _infoRow('BMI', (_profile.heightCm == 0 ? 0 : _profile.weightKg / ((_profile.heightCm / 100) * (_profile.heightCm / 100))).toStringAsFixed(1)),
          ]),
          const SizedBox(height: 16),
          _section('Account', [
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.redAccent),
              title: Text('Sign out', style: GoogleFonts.poppins(color: Colors.white)),
              onTap: () async {
                await FirebaseAuth.instance.signOut();
                if (context.mounted) Navigator.of(context).pushReplacementNamed('/auth');
              },
            ),
          ]),
        ],
      ),
    );
  }

  Widget _section(String title, List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [const Color(0xFF171717).withValues(alpha: 0.96), const Color(0xFF22170A).withValues(alpha: 0.9)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: GoogleFonts.poppins(fontSize: 17, fontWeight: FontWeight.w700, color: Colors.white)),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Text(label, style: GoogleFonts.poppins(color: Colors.white70)),
          const Spacer(),
          Text(value, style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
