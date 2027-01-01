import 'package:flutter/material.dart';
import 'package:gym_mobile/features/auth/models/local_user.dart';
import 'package:gym_mobile/measurements/widgets/profile_measurements_card.dart';
import 'package:gym_mobile/services/auth_service.dart';
import 'package:gym_mobile/widget/Button_navig.dart';
import 'package:gym_mobile/widget/card2.dart';
import 'package:gym_mobile/widget/navBar.dart';

class Profil extends StatefulWidget {
  const Profil({super.key});

  @override
  State<Profil> createState() => _ProfilState();
}

class _ProfilState extends State<Profil> {
  final _auth = AuthService();
  LocalUser? _user;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final user = await _auth.getLoggedInUser();
    if (!mounted) return;
    setState(() {
      _user = user;
      _loading = false;
    });
  }

  Future<void> _editProfile() async {
    if (_user == null) return;
    final first = TextEditingController(text: _user!.firstName);
    final last = TextEditingController(text: _user!.lastName);
    final email = TextEditingController(text: _user!.email);
    final goal = TextEditingController(text: _user!.fitnessGoal);
    final age = TextEditingController(text: _user!.age?.toString() ?? '');
    final weight = TextEditingController(
      text: _user!.weightKg?.toString() ?? '',
    );
    final height = TextEditingController(
      text: _user!.heightCm?.toString() ?? '',
    );

    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: const Text(
          'Edit profile',
          style: TextStyle(color: Colors.white),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _field(first, 'First name'),
              _field(last, 'Last name'),
              _field(email, 'Email'),
              _field(age, 'Age', number: true),
              _field(weight, 'Weight (kg)', number: true),
              _field(height, 'Height (cm)', number: true),
              _field(goal, 'Fitness goal'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (saved != true) return;

    try {
      final updated = await _auth.updateProfile(
        LocalUser(
          id: _user!.id,
          firstName: first.text,
          lastName: last.text,
          email: email.text,
          age: int.tryParse(age.text),
          weightKg: double.tryParse(weight.text),
          heightCm: double.tryParse(height.text),
          fitnessGoal: goal.text,
        ),
      );
      if (!mounted) return;
      setState(() => _user = updated);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('$error')));
    }
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    bool number = false,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: TextField(
      controller: controller,
      keyboardType: number ? TextInputType.number : TextInputType.text,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.grey),
        border: const OutlineInputBorder(),
      ),
    ),
  );

  Future<void> _logout() async {
    await _auth.logout();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final user = _user;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Padding(
          padding: EdgeInsets.only(top: 10, left: 10),
          child: Text(
            'Profile',
            style: TextStyle(
              fontSize: 32,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        backgroundColor: Colors.black,
        automaticallyImplyLeading: false,
      ),
      bottomNavigationBar: navbar(currentIndex: 4, onTap: (_) {}),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Colors.red))
          : user == null
          ? const Center(
              child: Text(
                'No connected user',
                style: TextStyle(color: Colors.white),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const SizedBox(height: 20),
                const CircleAvatar(
                  radius: 55,
                  backgroundColor: Colors.grey,
                  child: Icon(Icons.person, size: 96, color: Colors.black),
                ),
                const SizedBox(height: 20),
                Text(
                  user.fullName,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 22, color: Colors.white),
                ),
                const SizedBox(height: 10),
                Text(
                  user.email,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 18, color: Colors.white),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Card2(txt1: user.age?.toString() ?? '-', txt2: 'Age'),
                    const SizedBox(width: 15),
                    Card2(
                      txt1: user.weightKg == null ? '-' : '${user.weightKg} Kg',
                      txt2: 'Weight',
                    ),
                    const SizedBox(width: 15),
                    Card2(
                      txt1: user.heightCm == null ? '-' : '${user.heightCm} cm',
                      txt2: 'Height',
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: Colors.grey[850],
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'FITNESS GOAL',
                        style: TextStyle(color: Colors.grey, fontSize: 16),
                      ),
                      Text(
                        user.fitnessGoal.isEmpty
                            ? 'Build muscle & get stronger'
                            : user.fitnessGoal,
                        style: const TextStyle(color: Colors.red, fontSize: 20),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                const ProfileMeasurementsCard(),
                const SizedBox(height: 10),
                Button_navig(
                  icon: Icons.edit,
                  txt: 'Edit Profile',
                  fon: _editProfile,
                ),
                const SizedBox(height: 20),
                Button_navig(icon: Icons.logout, txt: 'Logout', fon: _logout),
              ],
            ),
    );
  }
}
