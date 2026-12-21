import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../services/study_controller.dart';
import '../widgets/study_widgets.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});
  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  final email = TextEditingController();
  final password = TextEditingController();
  bool create = false;
  bool busy = false;
  String? error;
  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (!email.text.contains('@') || password.text.length < 6) {
      setState(
        () => error =
            'Enter a valid email and a password of at least 6 characters.',
      );
      return;
    }
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await context.read<StudyController>().store.signIn(
        email.text.trim(),
        password.text,
        create: create,
      );
      if (mounted) password.clear();
    } on FirebaseAuthException {
      if (mounted) {
        setState(
          () => error =
              'Unable to authenticate. Check your details and try again.',
        );
      }
    } catch (_) {
      if (mounted) {
        setState(() => error = 'Account service unavailable. Please retry.');
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<StudyController>();
    return ListView(
      padding: EdgeInsets.all(20),
      children: [
        SectionTitle(
          'Your account',
          subtitle: 'Manage cloud sync for your study sessions.',
        ),
        if (!state.store.firebaseReady)
          Surface(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.phone_android_rounded,
                  color: context.studyTeal,
                  size: 32,
                ),
                SizedBox(height: 12),
                Text(
                  'Local mode',
                  style: TextStyle(
                    color: context.studyInk,
                    fontWeight: FontWeight.w800,
                    fontSize: 20,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Sessions are stored on this device. Configure Firebase to enable accounts and cloud sync. See README for setup.',
                  style: TextStyle(color: context.studyMuted, height: 1.5),
                ),
              ],
            ),
          )
        else if (state.user != null)
          Surface(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.account_circle_rounded,
                  color: context.studyTeal,
                  size: 40,
                ),
                SizedBox(height: 12),
                Text(
                  state.user!.email ?? 'Signed in',
                  style: TextStyle(
                    color: context.studyInk,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Your sessions sync with Firestore.',
                  style: TextStyle(color: context.studyMuted),
                ),
                SizedBox(height: 16),
                OutlinedButton(
                  onPressed: busy
                      ? null
                      : () async {
                          setState(() => busy = true);
                          try {
                            await state.store.signOut();
                          } catch (_) {
                            if (mounted) {
                              setState(
                                () => error = 'Sign out failed. Please retry.',
                              );
                            }
                          } finally {
                            if (mounted) setState(() => busy = false);
                          }
                        },
                  child: Text('Sign out'),
                ),
                if (error != null) Text(error!),
              ],
            ),
          )
        else
          Surface(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  create ? 'Create an account' : 'Sign in',
                  style: TextStyle(
                    color: context.studyInk,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 16),
                TextField(
                  controller: email,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(labelText: 'Email'),
                ),
                SizedBox(height: 12),
                TextField(
                  controller: password,
                  obscureText: true,
                  decoration: InputDecoration(labelText: 'Password'),
                ),
                if (error != null)
                  Padding(
                    padding: EdgeInsets.only(top: 8),
                    child: Text(
                      error!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: busy ? null : submit,
                    child: Text(
                      busy
                          ? 'Please wait…'
                          : create
                          ? 'Create account'
                          : 'Sign in',
                    ),
                  ),
                ),
                TextButton(
                  onPressed: busy
                      ? null
                      : () => setState(() {
                          create = !create;
                          error = null;
                        }),
                  child: Text(
                    create
                        ? 'Already registered? Sign in'
                        : 'New here? Create account',
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
