import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:market/features/employers/presentation/cubit/cubit.dart';
import 'package:market/features/employers/presentation/cubit/states.dart';
import 'package:market/global/widgets/default_button.dart';
import 'package:market/global/widgets/default_text_form_field.dart';

class LogIn extends StatefulWidget {
  const LogIn({super.key});

  @override
  State<LogIn> createState() => _LogInState();
}

class _LogInState extends State<LogIn> {
  final TextEditingController passController = TextEditingController();
  String username = '';
  bool isObscure = true;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<EmployersCubit, EmployersStates>(
      builder: (BuildContext context, EmployersStates state) {
        final employersList = EmployersCubit.get(context).employers;

        return Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            backgroundColor: const Color(0xFFF1F5F9),
            body: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: SizedBox(
                  width: 440,
                  child: Card(
                    elevation: 4,
                    shadowColor: Colors.black26,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                    child: Padding(
                      padding: const EdgeInsets.all(32.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Brand Header
                          CircleAvatar(
                            radius: 36,
                            backgroundColor: const Color(0xFF0D9488)
                                .withValues(alpha: 0.1),
                            child: const Icon(Icons.point_of_sale,
                                color: Color(0xFF0D9488), size: 40),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Tajer POS',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'تسجيل دخول الكادر والموظفين',
                            style:
                                TextStyle(fontSize: 14, color: Colors.grey),
                          ),
                          const SizedBox(height: 28),

                          // User Selection Dropdown
                          DropdownButtonFormField<String>(
                            decoration: InputDecoration(
                              labelText: 'اختر اسم المستخدم',
                              prefixIcon: const Icon(Icons.person_outline,
                                  color: Color(0xFF0D9488)),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 12),
                            ),
                            initialValue: username.isNotEmpty ? username : null,
                            hint: const Text('حدد اسم الموظف...'),
                            items: List.generate(
                              employersList.length,
                              (index) => DropdownMenuItem(
                                value: employersList[index].username,
                                child: Text(employersList[index].username,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold)),
                              ),
                            ),
                            onChanged: (value) {
                              setState(() {
                                username = value ?? username;
                              });
                            },
                          ),
                          const SizedBox(height: 16),

                          // Password Field
                          DefaultFormField(
                            maxLines: 1,
                            controller: passController,
                            obscureText: isObscure,
                            hintText: 'كلمة السر المخصصة...',
                            labelText: 'كلمة المرور',
                            prefix: const Icon(Icons.lock_outline,
                                color: Color(0xFF0D9488)),
                            suffix: IconButton(
                              icon: Icon(
                                isObscure
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                                color: Colors.grey,
                              ),
                              onPressed: () {
                                setState(() {
                                  isObscure = !isObscure;
                                });
                              },
                            ),
                            onFieldSubmitted: (pass) {
                              if (username.isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                      content: Text(
                                          'يرجى اختيار اسم المستخدم أولاً')),
                                );
                                return;
                              }
                              EmployersCubit.get(context).logIn(
                                username,
                                pass,
                                context,
                              );
                            },
                          ),
                          const SizedBox(height: 24),

                          // Submit Button
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: DefaultButton(
                              color: const Color(0xFF059669),
                              onPressed: () {
                                if (username.isEmpty) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                        content: Text(
                                            'يرجى اختيار اسم المستخدم أولاً')),
                                  );
                                  return;
                                }
                                EmployersCubit.get(context).logIn(
                                  username,
                                  passController.text,
                                  context,
                                );
                              },
                              textBtn: 'تسجيل الدخول للنظام',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
      listener: (context, state) {},
    );
  }
}
