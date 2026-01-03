import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final loggedIn = prefs.getBool('loggedIn') ?? false;
  runApp(VFormApp(loggedIn: loggedIn));
}

class VFormApp extends StatelessWidget {
  final bool loggedIn;
  const VFormApp({required this.loggedIn});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      home: loggedIn ? const Loader() : VFormPage(),
    );
  }
}

class Loader extends StatelessWidget {
  const Loader({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: SharedPreferences.getInstance(),
      builder: (context, snap) {
        if (!snap.hasData) {
          return const Scaffold(
              body: Center(child: CircularProgressIndicator()));
        }
        final prefs = snap.data as SharedPreferences;
        return HomePage(
          name: prefs.getString('name') ?? '',
          age: prefs.getString('age') ?? '',
          email: prefs.getString('email') ?? '',
        );
      },
    );
  }
}

/* ================= REGISTER PAGE ================= */

class VFormPage extends StatefulWidget {
  @override
  _VFormPageState createState() => _VFormPageState();
}

class _VFormPageState extends State<VFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  String name = '', age = '', email = '';

  bool _obscurePassword = true;
  bool _obscureConfirm = true;

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: Colors.amberAccent[200]),
      prefixIcon: Icon(icon, color: Colors.amberAccent[200]),
      filled: true,
      fillColor: Colors.grey[900],
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.amberAccent),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.amberAccent[200]!, width: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: SingleChildScrollView(
          child: Container(
            width: 400,
            padding: EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.grey[900],
              borderRadius: BorderRadius.circular(24),
            ),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  Text('Register',
                      style: GoogleFonts.lato(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.amberAccent[200])),
                  SizedBox(height: 24),

                  TextFormField(
                    decoration: _inputDecoration('Name', Icons.person),
                    onSaved: (v) => name = v ?? '',
                    validator: (v) => v!.isEmpty ? 'Enter name' : null,
                  ),
                  SizedBox(height: 12),

                  TextFormField(
                    decoration: _inputDecoration('Age', Icons.cake),
                    keyboardType: TextInputType.number,
                    onSaved: (v) => age = v ?? '',
                    validator: (v) => v!.isEmpty ? 'Enter age' : null,
                  ),
                  SizedBox(height: 12),

                  TextFormField(
                    decoration: _inputDecoration('Email', Icons.email),
                    onSaved: (v) => email = v ?? '',
                    validator: (v) => v!.isEmpty ? 'Enter email' : null,
                  ),
                  SizedBox(height: 12),

                  TextFormField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    decoration: _inputDecoration('Password', Icons.lock).copyWith(
                      suffixIcon: IconButton(
                        icon: Icon(_obscurePassword
                            ? Icons.visibility
                            : Icons.visibility_off),
                        onPressed: () =>
                            setState(() => _obscurePassword = !_obscurePassword),
                      ),
                    ),
                    validator: (v) => v!.isEmpty ? 'Enter password' : null,
                  ),
                  SizedBox(height: 12),

                  TextFormField(
                    controller: _confirmController,
                    obscureText: _obscureConfirm,
                    decoration:
                        _inputDecoration('Confirm Password', Icons.lock)
                            .copyWith(
                      suffixIcon: IconButton(
                        icon: Icon(_obscureConfirm
                            ? Icons.visibility
                            : Icons.visibility_off),
                        onPressed: () =>
                            setState(() => _obscureConfirm = !_obscureConfirm),
                      ),
                    ),
                    validator: (v) =>
                        v != _passwordController.text ? 'Mismatch' : null,
                  ),
                  SizedBox(height: 24),

                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.amberAccent[200]),
                    child: Text("Register",
                        style: TextStyle(color: Colors.black)),
                    onPressed: () async {
                      if (_formKey.currentState!.validate()) {
                        _formKey.currentState!.save();
                        final prefs = await SharedPreferences.getInstance();
                        await prefs.setBool('loggedIn', true);
                        await prefs.setString('name', name);
                        await prefs.setString('age', age);
                        await prefs.setString('email', email);

                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (_) => const Loader()),
                        );
                      }
                    },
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

/* ================= HOME PAGE ================= */

class HomePage extends StatefulWidget {
  final String name, age, email;
  HomePage({required this.name, required this.age, required this.email});

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ImagePicker picker = ImagePicker();
  List<File> history = [];

  Future<void> pickImage(ImageSource source) async {
    final XFile? image = await picker.pickImage(source: source);
    if (image != null) {
      setState(() => history.add(File(image.path)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("VForm Dashboard"),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) async {
              if (value == 'profile') {
                Navigator.push(context,
                    MaterialPageRoute(builder: (_) => ProfilePage(widget)));
              } else if (value == 'history') {
                Navigator.push(context,
                    MaterialPageRoute(builder: (_) => HistoryPage(history)));
              } else if (value == 'logout') {
                final prefs = await SharedPreferences.getInstance();
                await prefs.clear();
                Navigator.pushReplacement(
                    context, MaterialPageRoute(builder: (_) => VFormPage()));
              }
            },
            itemBuilder: (_) => [
              PopupMenuItem(value: 'profile', child: Text('Profile')),
              PopupMenuItem(value: 'history', child: Text('History')),
              PopupMenuItem(value: 'logout', child: Text('Logout')),
            ],
          )
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton.icon(
              icon: Icon(Icons.photo),
              label: Text("Upload from Gallery"),
              onPressed: () => pickImage(ImageSource.gallery),
            ),
            SizedBox(height: 12),
            ElevatedButton.icon(
              icon: Icon(Icons.camera),
              label: Text("Take Photo"),
              onPressed: () => pickImage(ImageSource.camera),
            ),
          ],
        ),
      ),
    );
  }
}

/* ================= PROFILE ================= */
class ProfilePage extends StatefulWidget {
  final HomePage data;
  ProfilePage(this.data);

  @override
  _ProfilePageState createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  File? profileImage;
  final ImagePicker picker = ImagePicker();

  Future<void> pickProfileImage() async {
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() => profileImage = File(image.path));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      extendBodyBehindAppBar: true,
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFE3F2FD), Color(0xFFFFFFFF)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 30),

              GestureDetector(
                onTap: pickProfileImage,
                child: CircleAvatar(
                  radius: 60,
                  backgroundColor: Colors.blue.shade200,
                  backgroundImage:
                      profileImage != null ? FileImage(profileImage!) : null,
                  child: profileImage == null
                      ? const Icon(Icons.camera_alt,
                          size: 40, color: Colors.white)
                      : null,
                ),
              ),

              const SizedBox(height: 20),

              Text(widget.data.name,
                  style: GoogleFonts.lato(
                      fontSize: 24, fontWeight: FontWeight.bold)),

              const SizedBox(height: 8),

              Text(widget.data.email,
                  style: GoogleFonts.lato(color: Colors.grey[700])),

              const SizedBox(height: 30),

              _infoCard(Icons.person, "Name", widget.data.name),
              _infoCard(Icons.cake, "Age", widget.data.age),
              _infoCard(Icons.email, "Email", widget.data.email),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoCard(IconData icon, String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.blue.withOpacity(0.15),
              blurRadius: 10,
              offset: const Offset(0, 6),
            )
          ],
        ),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: Colors.blue.shade100,
              child: Icon(icon, color: Colors.blue),
            ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: GoogleFonts.lato(
                        fontWeight: FontWeight.bold, fontSize: 14)),
                Text(value,
                    style: GoogleFonts.lato(
                        fontSize: 16, color: Colors.grey[700])),
              ],
            )
          ],
        ),
      ),
    );
  }
}


/* ================= HISTORY ================= */
class HistoryPage extends StatelessWidget {
  final List<File> history;
  HistoryPage(this.history);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Upload History")),
      body: history.isEmpty
          ? Center(child: Text("No uploads yet"))
          : GridView.builder(
              padding: EdgeInsets.all(12),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3, crossAxisSpacing: 8, mainAxisSpacing: 8),
              itemCount: history.length,
              itemBuilder: (_, i) => Image.file(history[i], fit: BoxFit.cover),
            ),
    );
  }
}

