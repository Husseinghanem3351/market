import 'dart:convert';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:market/features/employers/presentation/screens/log_in.dart';
import 'package:market/global/flutter_secure_storage.dart';
import 'package:market/global/global_methods.dart';
import 'package:market/global/pass_key_secret.dart';
import 'package:market/global/widgets/default_button.dart';
import 'package:market/global/widgets/default_text_form_field.dart';

class PassKey extends StatefulWidget {
  const PassKey({super.key, required this.messageKey});

  final String messageKey;

  @override
  State<PassKey> createState() => _PassKeyState();
}

class _PassKeyState extends State<PassKey> {
  final TextEditingController passKeyController = TextEditingController();
  bool isObscure = true;
  bool isChecking = false;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF1F5F9),
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: SizedBox(
              width: 520,
              child: Card(
                elevation: 4,
                shadowColor: Colors.black26,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(28.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Brand Header
                      CircleAvatar(
                        radius: 36,
                        backgroundColor: const Color(0xFF047857).withValues(alpha: 0.1),
                        child: const Icon(Icons.verified_user,
                            color: Color(0xFF047857), size: 40),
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
                        'تفعيل ترخيص المنظومة وترخيص الجهاز',
                        style: TextStyle(fontSize: 14, color: Colors.grey),
                      ),
                      const SizedBox(height: 24),

                      // Device ID Card
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Icon(Icons.qr_code,
                                    size: 18, color: Color(0xFF0D9488)),
                                SizedBox(width: 8),
                                Text(
                                  'رمز معرّف الجهاز (Device Code):',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                    color: Color(0xFF0F172A),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  child: SelectableText(
                                    widget.messageKey,
                                    style: const TextStyle(
                                      fontFamily: 'monospace',
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                      color: Color(0xFF0F766E),
                                    ),
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'نسخ رمز الجهاز للإرسال',
                                  icon: const Icon(Icons.copy,
                                      color: Color(0xFF0D9488), size: 20),
                                  onPressed: () {
                                    Clipboard.setData(ClipboardData(
                                        text: widget.messageKey));
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                            'تم نسخ رمز الجهاز بنجاح! أرسله للمطور للحصول على كود التفعيل.'),
                                        duration: Duration(seconds: 2),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Activation License Input Field
                      DefaultFormField(
                        controller: passKeyController,
                        obscureText: isObscure,
                        hintText: 'أدخل كود مفتاح التفعيل...',
                        labelText: 'كود التفعيل (License Key)',
                        suffix: IconButton(
                          icon: Icon(
                            isObscure ? Icons.visibility_off : Icons.visibility,
                            color: Colors.grey,
                          ),
                          onPressed: () {
                            setState(() {
                              isObscure = !isObscure;
                            });
                          },
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Activation Action Button
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: DefaultButton(
                          color: const Color(0xFF059669),
                          onPressed: isChecking
                              ? () {}
                              : () async {
                                  if (passKeyController.text.trim().isEmpty) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                          content: Text(
                                              'يرجى إدخال كود مفتاح التفعيل')),
                                    );
                                    return;
                                  }

                                  setState(() {
                                    isChecking = true;
                                  });

                                  bool checkPassVal = await PassKeySecret.verifyPass(
                                      passKeyController.text,
                                      widget.messageKey);

                                  setState(() {
                                    isChecking = false;
                                  });

                                  if (checkPassVal) {
                                    if (context.mounted) {
                                      await SecureStorage.writeValue(
                                          key: 'checkPassVal', value: 'true');
                                      if (context.mounted) {
                                        navigateAndFinish(
                                            context, const LogIn());
                                      }
                                    }
                                  } else {
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                              'كود التفعيل غير صحيح، يرجى التواصل مع الدعم الفني'),
                                          backgroundColor: Colors.red,
                                        ),
                                      );
                                    }
                                  }
                                },
                          textBtn: isChecking
                              ? 'جاري التحقق...'
                              : 'تأكيد وتفعيل الترخيص والدخول',
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Support Contact Footer
                      Container(
                        padding: const EdgeInsets.symmetric(
                            vertical: 10, horizontal: 16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFBFDBFE)),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.headset_mic,
                                size: 18, color: Color(0xFF1D4ED8)),
                            SizedBox(width: 8),
                            Text(
                              'للحصول على كود التفعيل: التواصل مع المطور 963931890899+',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1E40AF),
                              ),
                            ),
                          ],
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
  }
}

Future<String> getMessage() async {
  WindowsDeviceInfo windowsDeviceInfo = await DeviceInfoPlugin().windowsInfo;
  String deviceId = windowsDeviceInfo.deviceId;
  String userMessage = base64.encode(utf8.encode(deviceId));
  return userMessage;
}
