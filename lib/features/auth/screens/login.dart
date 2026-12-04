import 'package:firebase_core/firebase_core.dart' show FirebaseException;
import 'package:fooddeliveryapp/core/theme/hot_flavour_theme.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fooddeliveryapp/providers/auth_form_provider.dart';
import 'package:fooddeliveryapp/features/admin/screens/admin_login.dart';
import 'package:fooddeliveryapp/features/auth/screens/authwrapper.dart';
import 'package:fooddeliveryapp/features/auth/screens/forget_password.dart';
import 'package:fooddeliveryapp/features/auth/screens/signup.dart';
import 'package:fooddeliveryapp/features/auth/data/services/auth.dart';
import 'package:fooddeliveryapp/core/theme/widget_support.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  String email = "", password = "";
  TextEditingController emailController = new TextEditingController();
  TextEditingController passwordController = new TextEditingController();

  @override
  void dispose() {

    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  bool _isSigningIn = false;

  Future<void> userLogin() async {
    if (_isSigningIn) return;
    _isSigningIn = true;
    AuthMethod.interactiveAuth = true;
    User? signedInUser;
    try {
      final credential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text,
      );
      signedInUser = credential.user!;
      await AuthMethod().syncSession(signedInUser, enteredEmail: emailController.text);
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const Authwrapper(sessionReady: true)), (route) => false);
    } catch (e) {
      if (signedInUser != null && FirebaseAuth.instance.currentUser?.uid == signedInUser.uid) {
        await AuthMethod().SignOut();
      }
      if (!mounted) return;
      final message = e is FirebaseAuthException && ['invalid-credential', 'wrong-password', 'user-not-found'].contains(e.code)
          ? 'Invalid Email or Password'
          : e is FirebaseException ? e.message ?? e.code : e.toString();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(backgroundColor: Colors.red, content: Text(message)));
    } finally {
      _isSigningIn = false;
      AuthMethod.interactiveAuth = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final headerHeight = (MediaQuery.sizeOf(context).height * 0.32)
        .clamp(260.0, 320.0)
        .toDouble();
    return ChangeNotifierProvider<AuthFormProvider>(
      create: (_) => AuthFormProvider(),
      child: Scaffold(
        body: SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: SingleChildScrollView(
            child: Container(
              child: Stack(
                children: [
                  Container(
                    height: headerHeight,
                    padding: EdgeInsets.only(top: 20.0),
                    width: MediaQuery.of(context).size.width,
                    decoration: BoxDecoration(
                      color: HotFlavourColors.softRed,
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(40),
                        bottomRight: Radius.circular(40),
                      ),
                    ),
                    child: Column(
                      children: [
                        Image.asset(
                          "images/pan.png",
                          height: 170,
                          fit: BoxFit.contain,
                          width: 130,
                        ),
                        GestureDetector(
                          onLongPress: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => AdminLogin(),
                              ),
                            );
                          },
                          child: Image.asset(
                            "images/logo1.png",
                            width: 150,
                            height: 50,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ],
                    ),
                  ),

                  Container(
                    margin: EdgeInsets.only(
                      top: headerHeight - 10,
                      left: 20.0,
                      right: 20.0,
                    ),
                    child: Material(
                      elevation: 3.0,
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: EdgeInsets.fromLTRB(20, 0, 20, 24),
                        width: MediaQuery.of(context).size.width,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                        ),

                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(height: 10.0),
                            Center(
                              child: Text(
                                "Login",
                                style: AppWidget.HeadlineTextField(),
                              ),
                            ),

                            SizedBox(height: 20.0),
                            Text(
                              "Email",
                              style: AppWidget.SignUpTextFieldStyle(),
                            ),
                            SizedBox(height: 5.0),
                            Container(
                              decoration: BoxDecoration(
                                color: HotFlavourColors.cream,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: TextField(
                                controller: emailController,
                                decoration: InputDecoration(
                                  border: InputBorder.none,
                                  hintText: "Enter Email",
                                  prefixIcon: Icon(Icons.mail_outline),
                                ),
                              ),
                            ),

                            SizedBox(height: 20.0),
                            Text(
                              "Password",
                              style: AppWidget.SignUpTextFieldStyle(),
                            ),
                            SizedBox(height: 5.0),
                            Container(
                              decoration: BoxDecoration(
                                color: HotFlavourColors.cream,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Consumer<AuthFormProvider>(
                                builder: (context, provider, child) {
                                  return TextField(
                                    controller: passwordController,
                                    obscureText: provider.obscurePassword,
                                    decoration: InputDecoration(
                                      border: InputBorder.none,
                                      hintText: "Enter Password",
                                      prefixIcon: Icon(Icons.password_outlined),
                                      suffixIcon: GestureDetector(
                                        onTap: () {
                                          provider.togglePasswordVisibility();
                                        },

                                        child: Icon(
                                          provider.obscurePassword
                                              ? Icons.visibility
                                              : Icons.visibility_off,
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                            SizedBox(height: 10.0),

                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                GestureDetector(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            ForgetPassword(),
                                      ),
                                    );
                                  },

                                  child: Text(
                                    "Forget Password?",
                                    style: AppWidget.SimpleTextField(),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 40.0),
                            GestureDetector(
                              onTap: () {
                                if (emailController.text != "" &&
                                    passwordController.text != "") {
                                  email = emailController.text;
                                  password = passwordController.text;

                                  userLogin();
                                }
                              },
                              child: Center(
                                child: Container(
                                  width: 200,
                                  height: 50,
                                  decoration: BoxDecoration(
                                    color: HotFlavourColors.primary,
                                    borderRadius: BorderRadius.circular(
                                      30.0,
                                    ),
                                  ),
                                  child: Center(
                                    child: Text(
                                      "Login",
                                      style:
                                          AppWidget.BoldWhiteTextFieldStyle(),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: 30.0),
                            Wrap(
                              alignment: WrapAlignment.center,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              runSpacing: 8,
                              children: [
                                Text(
                                  "Dont Have An Account",
                                  style: AppWidget.SimpleTextField(),
                                ),
                                SizedBox(width: 10.0),
                                GestureDetector(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => Signup(),
                                      ),
                                    );
                                  },

                                  child: Text(
                                    "SignUp",
                                    style: AppWidget.boldTextFieldStyle(),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ))),
        ),
      ),
    );
  }
}
