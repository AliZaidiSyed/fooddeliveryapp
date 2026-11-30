import 'package:fooddeliveryapp/core/theme/hot_flavour_theme.dart';
import "package:firebase_auth/firebase_auth.dart";
import "package:flutter/material.dart";
import 'package:provider/provider.dart';
import 'package:fooddeliveryapp/providers/auth_form_provider.dart';
import "package:fooddeliveryapp/features/navigation/screens/bottomnav.dart";
import "package:fooddeliveryapp/features/auth/screens/login.dart";
import "package:fooddeliveryapp/core/services/database.dart";
import "package:fooddeliveryapp/core/services/shared_pref.dart";
import "package:fooddeliveryapp/core/theme/widget_support.dart";
import "package:random_string/random_string.dart";

class Signup extends StatefulWidget {
  const Signup({super.key});

  @override
  State<Signup> createState() => _SignupState();
}

class _SignupState extends State<Signup> {
  String email = "", password = "", name = "";
  TextEditingController nameController = new TextEditingController();
  TextEditingController emailController = new TextEditingController();
  TextEditingController passwordController = new TextEditingController();

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  registration() async {
    if (password != null &&
        nameController.text != "" &&
        emailController.text != "") {
      try {
        UserCredential userCredential = await FirebaseAuth.instance
            .createUserWithEmailAndPassword(
              email: emailController.text.trim(),
              password: password,
            );
        String Id = randomAlphaNumeric(10);

        Map<String, dynamic> userInfoMap = {
          "Name": nameController.text,
          "Email": emailController.text,
          "Id": Id,
          "Wallet": "0",
        };
        await SharedpreferenceHelper.saveUserEmail(email);
        await SharedpreferenceHelper.saveUserName(nameController.text);
        await SharedpreferenceHelper.saveUserId(Id);
        await DataBaseMethods().addUserDetails(userInfoMap, Id);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.green,
            content: Text(
              "Registered Successfully",
              style: TextStyle(fontSize: 10.0, fontWeight: FontWeight.bold),
            ),
          ),
        );

        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => BottomNav()),
        );
      } on FirebaseAuthException catch (e) {
        if (e.code == "weak-password") {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: HotFlavourColors.orange,
              content: Text(
                "Password Provided is too weak",
                style: TextStyle(fontSize: 10.0),
              ),
            ),
          );
        } else if (e.code == "email-already-in-use") {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: HotFlavourColors.orange,
              content: Text(
                "Email Already Exists",
                style: TextStyle(fontSize: 10.0),
              ),
            ),
          );
        } else if (e.code == "invalid-email") {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: HotFlavourColors.orange,
              content: Text("Invalid Email Address"),
            ),
          );
        } else if (e.code == "network-request-failed") {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: HotFlavourColors.orange,
              content: Text("Check your Internet Connection"),
            ),
          );
        } else if (e.code == "too-many-requests") {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: HotFlavourColors.orange,
              content: Text("Too many attempts, try again later"),
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: Colors.red,
              content: Text("Something went wrong: ${e.message}"),
            ),
          );
        }
      }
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
                        Image.asset(
                          "images/logo1.png",
                          width: 150,
                          height: 50,
                          fit: BoxFit.cover,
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
                                "SignUp",
                                style: AppWidget.HeadlineTextField(),
                              ),
                            ),
                            SizedBox(height: 30.0),
                            Text(
                              "Name",
                              style: AppWidget.SignUpTextFieldStyle(),
                            ),
                            SizedBox(height: 5.0),
                            Container(
                              decoration: BoxDecoration(
                                color: HotFlavourColors.cream,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: TextField(
                                controller: nameController,
                                decoration: InputDecoration(
                                  border: InputBorder.none,
                                  hintText: "Enter Name",
                                  prefixIcon: Icon(Icons.person_outline),
                                ),
                              ),
                            ),
                            SizedBox(height: 10.0),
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

                            SizedBox(height: 10.0),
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
                            SizedBox(height: 20.0),
                            GestureDetector(
                              onTap: () {
                                if (nameController.text != "" &&
                                    emailController.text != "" &&
                                    passwordController.text != "") {
                                  name = nameController.text;
                                  email = emailController.text;
                                  password = passwordController.text;

                                  registration();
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
                                      "SignUp",
                                      style:
                                          AppWidget.BoldWhiteTextFieldStyle(),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: 20.0),
                            Wrap(
                              alignment: WrapAlignment.center,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              runSpacing: 8,
                              children: [
                                Text(
                                  "Already Have an Account",
                                  style: AppWidget.SimpleTextField(),
                                ),
                                SizedBox(width: 10.0),
                                GestureDetector(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => Login(),
                                      ),
                                    );
                                  },
                                  child: Text(
                                    "Login",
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
