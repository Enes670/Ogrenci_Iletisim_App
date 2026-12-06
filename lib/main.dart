import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LocalDatabase.initSeedData();
  runApp(const StudentNetworkApp());
}

class StudentNetworkApp extends StatelessWidget {
  const StudentNetworkApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'İKÇÜ Öğrenci Ağı',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0D47A1),
          brightness: Brightness.light,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.grey.shade50,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      home: const LoginScreen(),
    );
  }
}

// ============================================================================
// VERİ MODELLERİ
// ============================================================================

class Student {
  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final String password;
  final String department;
  final int grade;
  final String phone;

  Student({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.password,
    required this.department,
    required this.grade,
    required this.phone,
  });

  String get fullName => '$firstName $lastName';

  Map<String, dynamic> toJson() => {
        'id': id,
        'firstName': firstName,
        'lastName': lastName,
        'email': email,
        'password': password,
        'department': department,
        'grade': grade,
        'phone': phone,
      };

  factory Student.fromJson(Map<String, dynamic> json) => Student(
        id: json['id'],
        firstName: json['firstName'],
        lastName: json['lastName'],
        email: json['email'],
        password: json['password'],
        department: json['department'],
        grade: json['grade'],
        phone: json['phone'],
      );
}

class StudentMessage {
  final String id;
  final String senderId;
  final String senderName;
  final String senderEmail;
  final String receiverId;
  final String content;
  final String timestamp;

  StudentMessage({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.senderEmail,
    required this.receiverId,
    required this.content,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'senderId': senderId,
        'senderName': senderName,
        'senderEmail': senderEmail,
        'receiverId': receiverId,
        'content': content,
        'timestamp': timestamp,
      };

  factory StudentMessage.fromJson(Map<String, dynamic> json) => StudentMessage(
        id: json['id'],
        senderId: json['senderId'],
        senderName: json['senderName'],
        senderEmail: json['senderEmail'],
        receiverId: json['receiverId'],
        content: json['content'],
        timestamp: json['timestamp'],
      );
}

// ============================================================================
// YEREL VERİTABANI SERVİSİ (SHARED PREFERENCES)
// ============================================================================

class LocalDatabase {
  static const String _studentsKey = 'registered_students_v2';
  static const String _messagesKey = 'student_messages_v2';

  static Future<void> initSeedData() async {
    final prefs = await SharedPreferences.getInstance();
    if (!prefs.containsKey(_studentsKey)) {
      final seedStudents = [
        Student(
          id: 'stu_1',
          firstName: 'Çağdaş',
          lastName: 'Eşiyok',
          email: 'cagdas@ikcu.edu.tr',
          password: '123',
          department: 'Bilgisayar Mühendisliği',
          grade: 3,
          phone: '0532 100 20 30',
        ),
        Student(
          id: 'stu_2',
          firstName: 'Özgür Umut',
          lastName: 'Pirinç',
          email: 'ozgur@ikcu.edu.tr',
          password: '123',
          department: 'Bilgisayar Mühendisliği',
          grade: 3,
          phone: '0533 200 30 40',
        ),
        Student(
          id: 'stu_3',
          firstName: 'Zeynep',
          lastName: 'Kaya',
          email: 'zeynep@ikcu.edu.tr',
          password: '123',
          department: 'Bilgisayar Mühendisliği',
          grade: 3,
          phone: '0534 300 40 50',
        ),
        Student(
          id: 'stu_4',
          firstName: 'Ahmet',
          lastName: 'Yılmaz',
          email: 'ahmet@ikcu.edu.tr',
          password: '123',
          department: 'Elektrik-Elektronik Müh.',
          grade: 2,
          phone: '0535 400 50 60',
        ),
        Student(
          id: 'stu_5',
          firstName: 'Elif',
          lastName: 'Demir',
          email: 'elif@ikcu.edu.tr',
          password: '123',
          department: 'Yazılım Mühendisliği',
          grade: 4,
          phone: '0536 500 60 70',
        ),
      ];
      await saveStudents(seedStudents);

      final seedMessages = [
        StudentMessage(
          id: 'msg_1',
          senderId: 'stu_2',
          senderName: 'Özgür Umut Pirinç',
          senderEmail: 'ozgur@ikcu.edu.tr',
          receiverId: 'stu_1',
          content: 'Selam Çağdaş, mobil uygulama proje raporunu ÜBYS sistemine yükledin mi?',
          timestamp: '03.12.2026 14:30',
        ),
        StudentMessage(
          id: 'msg_2',
          senderId: 'stu_3',
          senderName: 'Zeynep Kaya',
          senderEmail: 'zeynep@ikcu.edu.tr',
          receiverId: 'stu_1',
          content: 'Merhaba, yarınki Algoritma Analizi dersi notlarını paylaşabilir misin?',
          timestamp: '03.12.2026 16:15',
        ),
      ];
      await saveMessages(seedMessages);
    }
  }

  static Future<List<Student>> getStudents() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_studentsKey);
    if (raw == null) return [];
    final List<dynamic> decoded = jsonDecode(raw);
    return decoded.map((e) => Student.fromJson(e)).toList();
  }

  static Future<void> saveStudents(List<Student> students) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(students.map((s) => s.toJson()).toList());
    await prefs.setString(_studentsKey, encoded);
  }

  static Future<void> saveMessages(List<StudentMessage> messages) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(messages.map((m) => m.toJson()).toList());
    await prefs.setString(_messagesKey, encoded);
  }

  static Future<Student?> login(String email, String password) async {
    final students = await getStudents();
    try {
      return students.firstWhere(
        (s) => s.email.toLowerCase() == email.trim().toLowerCase() && s.password == password,
      );
    } catch (_) {
      return null;
    }
  }

  static Future<bool> registerStudent(Student newStudent) async {
    final students = await getStudents();
    final exists = students.any(
      (s) => s.email.toLowerCase() == newStudent.email.trim().toLowerCase(),
    );
    if (exists) return false;
    students.add(newStudent);
    await saveStudents(students);
    return true;
  }

  static Future<List<Student>> getClassmates(Student currentUser) async {
    final students = await getStudents();
    return students
        .where((s) => s.grade == currentUser.grade && s.id != currentUser.id)
        .toList();
  }

  static Future<List<StudentMessage>> getMessagesForUser(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_messagesKey);
    if (raw == null) return [];
    final List<dynamic> decoded = jsonDecode(raw);
    final allMessages = decoded.map((e) => StudentMessage.fromJson(e)).toList();
    return allMessages.where((m) => m.receiverId == userId).toList().reversed.toList();
  }

  static Future<void> sendMessage(StudentMessage message) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_messagesKey);
    final List<StudentMessage> allMessages = raw != null
        ? (jsonDecode(raw) as List<dynamic>).map((e) => StudentMessage.fromJson(e)).toList()
        : [];
    allMessages.add(message);
    await saveMessages(allMessages);
  }
}

// ============================================================================
// 1. GİRİŞ EKRANI (LOGIN SCREEN)
// ============================================================================

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  Future<void> _handleLogin() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      _showSnackBar('Lütfen e-posta ve şifre alanlarını doldurun.', isError: true);
      return;
    }

    final student = await LocalDatabase.login(email, password);
    if (!mounted) return;

    if (student != null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => ProfileScreen(student: student)),
      );
    } else {
      _showSnackBar('E-posta veya şifre hatalı!', isError: true);
    }
  }

  void _showSnackBar(String text, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(text),
        backgroundColor: isError ? Colors.red.shade700 : Colors.green.shade700,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Icon(
                  Icons.school_rounded,
                  size: 80,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(height: 16),
                Text(
                  'Öğrenci İletişim Sistemi',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Sınıf arkadaşlarınızla bağlantı kurmak için giriş yapın',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.grey.shade600,
                      ),
                ),
                const SizedBox(height: 32),
                TextField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'E-posta Adresi',
                    hintText: 'ornek@ikcu.edu.tr',
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  decoration: InputDecoration(
                    labelText: 'Şifre',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      icon: Icon(_obscurePassword ? Icons.visibility : Icons.visibility_off),
                      onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _handleLogin,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Giriş Yap', style: TextStyle(fontSize: 16)),
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const SignUpScreen()),
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Üye Ol (Sign Up)', style: TextStyle(fontSize: 16)),
                ),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'Demo Hesap (3. Sınıf):\nE-posta: cagdas@ikcu.edu.tr  |  Şifre: 123',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: Colors.black87),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// 2. KAYIT EKRANI (SIGN UP SCREEN)
// ============================================================================

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameCtrl = TextEditingController();
  final _lastNameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _departmentCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  int _selectedGrade = 3;

  Future<void> _handleSignUp() async {
    if (!_formKey.currentState!.validate()) return;

    final newStudent = Student(
      id: 'stu_${DateTime.now().millisecondsSinceEpoch}',
      firstName: _firstNameCtrl.text.trim(),
      lastName: _lastNameCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      password: _passwordCtrl.text,
      department: _departmentCtrl.text.trim(),
      grade: _selectedGrade,
      phone: _phoneCtrl.text.trim(),
    );

    final success = await LocalDatabase.registerStudent(newStudent);
    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Kayıt başarılı! Giriş yapabilirsiniz.'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Bu e-posta adresi zaten sistemde kayıtlı!'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Yeni Öğrenci Kaydı')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _firstNameCtrl,
                      decoration: const InputDecoration(labelText: 'Ad'),
                      validator: (v) => v == null || v.isEmpty ? 'Zorunlu alan' : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _lastNameCtrl,
                      decoration: const InputDecoration(labelText: 'Soyad'),
                      validator: (v) => v == null || v.isEmpty ? 'Zorunlu alan' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'E-posta Adresi',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
                validator: (v) => (v == null || !v.contains('@')) ? 'Geçerli e-posta girin' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _passwordCtrl,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Şifre',
                  prefixIcon: Icon(Icons.lock_outline),
                ),
                validator: (v) => (v == null || v.length < 3) ? 'En az 3 karakter girin' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _departmentCtrl,
                decoration: const InputDecoration(
                  labelText: 'Bölüm',
                  hintText: 'Örn: Bilgisayar Mühendisliği',
                  prefixIcon: Icon(Icons.account_balance_outlined),
                ),
                validator: (v) => v == null || v.isEmpty ? 'Zorunlu alan' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                value: _selectedGrade,
                decoration: const InputDecoration(
                  labelText: 'Sınıf',
                  prefixIcon: Icon(Icons.stairs_outlined),
                ),
                items: [1, 2, 3, 4]
                    .map((g) => DropdownMenuItem(value: g, child: Text('$g. Sınıf')))
                    .toList(),
                onChanged: (val) => setState(() => _selectedGrade = val ?? 3),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Telefon Numarası',
                  hintText: '05XX XXX XX XX',
                  prefixIcon: Icon(Icons.phone_outlined),
                ),
                validator: (v) => v == null || v.isEmpty ? 'Zorunlu alan' : null,
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _handleSignUp,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Kaydı Tamamla', style: TextStyle(fontSize: 16)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// 3. ÖĞRENCİ PROFİL EKRANI (PROFILE SCREEN)
// ============================================================================

class ProfileScreen extends StatelessWidget {
  final Student student;

  const ProfileScreen({super.key, required this.student});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Öğrenci Profili'),
        actions: [
          IconButton(
            tooltip: 'Çıkış Yap',
            icon: const Icon(Icons.logout),
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 40,
                      backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                      child: Text(
                        '${student.firstName[0]}${student.lastName[0]}'.toUpperCase(),
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.onPrimaryContainer,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      student.fullName,
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      student.email,
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                    const Divider(height: 32),
                    _buildInfoRow(Icons.account_balance, 'Bölüm', student.department),
                    const SizedBox(height: 12),
                    _buildInfoRow(Icons.school, 'Sınıf', '${student.grade}. Sınıf'),
                    const SizedBox(height: 12),
                    _buildInfoRow(Icons.phone, 'Telefon', student.phone),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 28),
            FilledButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ClassmatesScreen(currentUser: student),
                  ),
                );
              },
              icon: const Icon(Icons.people_alt_rounded),
              label: const Text('Sınıf Arkadaşlarım', style: TextStyle(fontSize: 16)),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 14),
            FilledButton.tonalIcon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => MessagesScreen(currentUser: student),
                  ),
                );
              },
              icon: const Icon(Icons.mark_email_unread_rounded),
              label: const Text('Mesajlarım', style: TextStyle(fontSize: 16)),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 22, color: Colors.blue.shade800),
        const SizedBox(width: 12),
        Text('$label:', style: const TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(fontSize: 15),
          ),
        ),
      ],
    );
  }
}

// ============================================================================
// 4. SINIF ARKADAŞLARIM EKRANI (DİNAMİK FİLTRELEME + MESAJ GÖNDERME)
// ============================================================================

class ClassmatesScreen extends StatefulWidget {
  final Student currentUser;

  const ClassmatesScreen({super.key, required this.currentUser});

  @override
  State<ClassmatesScreen> createState() => _ClassmatesScreenState();
}

class _ClassmatesScreenState extends State<ClassmatesScreen> {
  late Future<List<Student>> _classmatesFuture;

  @override
  void initState() {
    super.initState();
    _classmatesFuture = LocalDatabase.getClassmates(widget.currentUser);
  }

  void _openSendMessageDialog(Student recipient) {
    final messageController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('${recipient.fullName} Kişisine Mesaj'),
        content: TextField(
          controller: messageController,
          maxLines: 4,
          decoration: const InputDecoration(
            hintText: 'Mesajınızı buraya yazın...',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('İptal'),
          ),
          FilledButton.icon(
            onPressed: () async {
              final text = messageController.text.trim();
              if (text.isEmpty) return;

              final now = DateTime.now();
              final formattedDate =
                  '${now.day.toString().padLeft(2, '0')}.${now.month.toString().padLeft(2, '0')}.${now.year} '
                  '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

              final newMessage = StudentMessage(
                id: 'msg_${now.millisecondsSinceEpoch}',
                senderId: widget.currentUser.id,
                senderName: widget.currentUser.fullName,
                senderEmail: widget.currentUser.email,
                receiverId: recipient.id,
                content: text,
                timestamp: formattedDate,
              );

              await LocalDatabase.sendMessage(newMessage);
              if (!mounted) return;
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('${recipient.fullName} adlı kişiye mesaj gönderildi.'),
                  backgroundColor: Colors.green.shade700,
                ),
              );
            },
            icon: const Icon(Icons.send, size: 18),
            label: const Text('Gönder'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.currentUser.grade}. Sınıf Arkadaşlarım'),
      ),
      body: FutureBuilder<List<Student>>(
        future: _classmatesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final classmates = snapshot.data ?? [];
          if (classmates.isEmpty) {
            return Center(
              child: Text(
                '${widget.currentUser.grade}. sınıfta kayıtlı başka öğrenci bulunamadı.',
                style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: classmates.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final friend = classmates[index];
              return Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  leading: CircleAvatar(
                    child: Text(friend.firstName[0].toUpperCase()),
                  ),
                  title: Text(
                    friend.fullName,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text('${friend.department}\nTel: ${friend.phone}'),
                  isThreeLine: true,
                  trailing: FilledButton.tonalIcon(
                    onPressed: () => _openSendMessageDialog(friend),
                    icon: const Icon(Icons.send, size: 18),
                    label: const Text('Mesaj'),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// ============================================================================
// 5. MESAJLARIM EKRANI (GELEN KUTUSU + HIZLI YANIT)
// ============================================================================

class MessagesScreen extends StatefulWidget {
  final Student currentUser;

  const MessagesScreen({super.key, required this.currentUser});

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  late Future<List<StudentMessage>> _messagesFuture;

  @override
  void initState() {
    super.initState();
    _loadMessages();
  }

  void _loadMessages() {
    setState(() {
      _messagesFuture = LocalDatabase.getMessagesForUser(widget.currentUser.id);
    });
  }

  void _replyToMessage(StudentMessage incoming) {
    final replyController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Yanıtla: ${incoming.senderName}'),
        content: TextField(
          controller: replyController,
          maxLines: 3,
          decoration: const InputDecoration(hintText: 'Yanıtınızı yazın...'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('İptal'),
          ),
          FilledButton(
            onPressed: () async {
              final text = replyController.text.trim();
              if (text.isEmpty) return;

              final now = DateTime.now();
              final formattedDate =
                  '${now.day.toString().padLeft(2, '0')}.${now.month.toString().padLeft(2, '0')}.${now.year} '
                  '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

              final reply = StudentMessage(
                id: 'msg_${now.millisecondsSinceEpoch}',
                senderId: widget.currentUser.id,
                senderName: widget.currentUser.fullName,
                senderEmail: widget.currentUser.email,
                receiverId: incoming.senderId,
                content: text,
                timestamp: formattedDate,
              );

              await LocalDatabase.sendMessage(reply);
              if (!mounted) return;
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('${incoming.senderName} kişisine yanıt gönderildi.'),
                  backgroundColor: Colors.green.shade700,
                ),
              );
            },
            child: const Text('Gönder'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mesajlarım'),
        actions: [
          IconButton(
            tooltip: 'Yenile',
            icon: const Icon(Icons.refresh),
            onPressed: _loadMessages,
          ),
        ],
      ),
      body: FutureBuilder<List<StudentMessage>>(
        future: _messagesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final messages = snapshot.data ?? [];
          if (messages.isEmpty) {
            return Center(
              child: Text(
                'Henüz gelen mesajınız bulunmuyor.',
                style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: messages.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final msg = messages[index];
              return Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            msg.senderName,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            msg.timestamp,
                            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(msg.content, style: const TextStyle(fontSize: 15)),
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          onPressed: () => _replyToMessage(msg),
                          icon: const Icon(Icons.reply, size: 18),
                          label: const Text('Yanıtla'),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}