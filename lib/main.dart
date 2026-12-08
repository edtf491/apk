import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

// Если у вас есть файл firebase_options.dart, раскомментируйте строку ниже:
// import 'firebase_options.dart';

void main() async {
  // Обязательно для инициализации плагинов перед запуском приложения
  WidgetsFlutterBinding.ensureInitialized();
  
  // Инициализация Firebase
  // Если используете firebase_options.dart, замените на:
  // await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await Firebase.initializeApp();
  
  runApp(const MyApp());
}

// ===== ФУНКЦИЯ ВХОДА ЧЕРЕЗ GITHUB =====
Future<UserCredential?> signInWithGitHub() async {
  GithubAuthProvider githubProvider = GithubAuthProvider();

  try {
    if (kIsWeb) {
      // Для Web используем всплывающее окно
      return await FirebaseAuth.instance.signInWithPopup(githubProvider);
    } else {
      // Для Android (APK) и iOS используем signInWithProvider
      return await FirebaseAuth.instance.signInWithProvider(githubProvider);
    }
  } catch (e) {
    print("Ошибка входа через GitHub: $e");
    return null;
  }
}
// ======================================

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        // Исправлено: добавлено название класса ColorScheme
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const MyHomePage(title: 'demka krutih percev'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  int _counter = 0;

  void _incrementCounter() {
    setState(() {
      _counter++;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Center(
        child: Column(
          // Исправлено: добавлено название класса MainAxisAlignment
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('You have pushed the button this many times:'),
            Text(
              '$_counter',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 30), // Отступ для красоты
            
            // ===== КНОПКА ВХОДА ЧЕРЕЗ GITHUB =====
            ElevatedButton.icon(
              icon: const Icon(Icons.login),
              label: const Text('Войти через GitHub'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black, // Цвет как у GitHub
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                final userCredential = await signInWithGitHub();
                
                if (userCredential != null && userCredential.user != null) {
                  // Если вход успешен, показываем сообщение
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Успешный вход: ${userCredential.user!.displayName ?? 'Пользователь'}'),
                      ),
                    );
                  }
                } else {
                  // Если произошла ошибка
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Ошибка входа. Проверьте консоль.'),
                      ),
                    );
                  }
                }
              },
            ),
            // =====================================
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _incrementCounter,
        tooltip: 'Increment',
        child: const Icon(Icons.add),
      ),
    );
  }
}
