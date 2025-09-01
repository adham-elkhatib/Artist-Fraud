//t2 Core Packages Imports
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../../Data/Model/User/user.model.dart' as User;
import '../../../../Data/Repositories/user.repo.dart';
import '../../../../core/Services/Auth/auth.service.dart';
import '../../../../core/Services/Auth/src/Providers/auth_provider.dart';
import '../../../../core/utils/SnackBar/snackbar.helper.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/section_title.dart';
import '../../../authentication/presentation/pages/landing.screen.dart';

//t2 Dependencies Imports
//t3 Services
//t3 Models
//t1 Exports
class ProfileScreen extends StatefulWidget {
  //SECTION - Widget Arguments

  //!SECTION
  //
  const ProfileScreen({
    Key? key,
  }) : super(
          key: key,
        );

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  //
  //SECTION - State Variables
  //t2 --Controllers
  User.User? appUser;
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  bool isLoading = true;

  //t2 --Controllers
  //
  //t2 --State

  //t2 --State
  //
  //t2 --Constants
  final _formKey = GlobalKey<FormState>();

  //t2 --Constants
  //!SECTION

  @override
  void initState() {
    super.initState();
    //
    //SECTION - State Variables initializations & Listeners
    //t2 --Controllers & Listeners
    //t2 --Controllers & Listeners
    //
    //t2 --State
    String? userId = AuthService(
      authProvider: FirebaseAuthProvider(firebaseAuth: FirebaseAuth.instance),
    ).getCurrentUserId();
    if (userId != null) {
      AppUserRepo().readSingle(userId).then((value) {
        setState(() {
          appUser = value;
          _nameController.text = "${appUser?.name}";
          _emailController.text = "${appUser?.email}";
          isLoading = false;
        });
      });
    }
    //t2 --State
    //
    //t2 --Late & Async Initializers
    //t2 --Late & Async Initializers
    //!SECTION
  }

  //SECTION - Stateless functions
  //!SECTION

  //SECTION - Action Callbacks
  //!SECTION
  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text("الملف الشخصي"),
          centerTitle: true,
          actions: [
            TextButton(
                onPressed: () {
                  AuthService(
                    authProvider: FirebaseAuthProvider(
                      firebaseAuth: FirebaseAuth.instance,
                    ),
                  ).signOut();
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute<void>(
                      builder: (BuildContext context) => const LandingScreen(),
                    ),
                    (route) => false,
                  );
                },
                child: Text(
                  'تسجيل الخروج',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                  ),
                ))
          ],
        ),
        body: isLoading
            ? Center(
                child: CircularProgressIndicator(
                  color: Theme.of(context).colorScheme.primary,
                ),
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Directionality(
                  // تعيين اتجاه النص إلى اليمين
                  textDirection: TextDirection.rtl,
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        const SectionTitle(title: "تفاصيل الحساب"),
                        const SizedBox(
                          height: 16,
                        ),
                        TextFormField(
                          controller: _nameController,
                          decoration: const InputDecoration(
                            hintText: "الاسم الأول",
                            labelText: "الاسم الأول",
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'لا يمكن أن يكون الاسم الأول فارغًا';
                            } else if (value.length < 3) {
                              return 'يجب أن يكون الاسم الأول على الأقل 3 أحرف';
                            }
                            return null;
                          },
                          keyboardType: TextInputType.name,
                        ),
                        const SizedBox(
                          height: 16,
                        ),
                        TextFormField(
                          controller: _emailController,
                          readOnly: true,
                          enabled: false,
                          decoration: const InputDecoration(
                            hintText: "البريد الإلكتروني",
                            labelText: "البريد الإلكتروني",
                            border: OutlineInputBorder(),
                          ),
                          keyboardType: TextInputType.emailAddress,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
        bottomNavigationBar: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 42),
          child: PrimaryButton(
            onPressed: () async {
              if (_formKey.currentState!.validate()) {
                appUser?.name = _nameController.text;
                appUser?.email = _emailController.text;

                await AppUserRepo().updateSingle(appUser!.id, appUser!);
                SnackbarHelper.showTemplated(
                  context,
                  title: "تم تحديث ملفك الشخصي بنجاح!",
                );

                // Navigator.pop(context);
              }
            },
            color: Theme.of(context).colorScheme.primary,
            title: 'حفظ',
          ),
        ),
      ),
    );
  }
}
