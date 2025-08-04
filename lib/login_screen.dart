import 'dart:developer' as developer;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'auth_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();
  bool _otpSent = false;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    developer.log('LoginScreen initialized.');
  }

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context, listen: false);
    developer.log('LoginScreen build method called. OTP sent: $_otpSent');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Phone Authentication'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (!_otpSent) ...[
              TextField(
                key: const ValueKey('phoneField'),
                controller: _phoneController,
                decoration: const InputDecoration(
                  labelText: '10-digit Phone Number',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                key: const ValueKey('sendOtpButton'),
                onPressed: _isLoading
                    ? null
                    : () async {
                        final phoneNumber = "+91${_phoneController.text}";
                        developer.log('Send OTP button pressed for: $phoneNumber');
                        setState(() {
                          _isLoading = true;
                          _errorMessage = null;
                        });
                        await authService.verifyPhoneNumber(
                          phoneNumber,
                          verificationCompleted: (credential) async {
                            developer.log('Phone verification completed automatically.');
                            await authService.signInWithCredential(credential.smsCode!);
                            setState(() {
                              _isLoading = false;
                            });
                          },
                          verificationFailed: (e) {
                            developer.log('Phone verification failed.', error: e);
                            setState(() {
                              _errorMessage = e.message;
                              _isLoading = false;
                            });
                          },
                          codeSent: (verificationId, resendToken) {
                            developer.log('OTP code sent, verification ID: $verificationId');
                            setState(() {
                              _otpSent = true;
                              _isLoading = false;
                            });
                          },
                          codeAutoRetrievalTimeout: (verificationId) {
                            developer.log('Code auto-retrieval timeout, verification ID: $verificationId');
                          },
                        );
                      },
                child: _isLoading
                    ? const CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      )
                    : const Text('Send OTP'),
              ),
            ] else ...[
              TextField(
                key: const ValueKey('otpField'),
                controller: _otpController,
                decoration: const InputDecoration(
                  labelText: 'OTP',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                key: const ValueKey('verifyOtpButton'),
                onPressed: _isLoading
                    ? null
                    : () async {
                        developer.log('Verify OTP button pressed with OTP: ${_otpController.text}');
                        setState(() {
                          _isLoading = true;
                          _errorMessage = null;
                        });
                        try {
                          await authService
                              .signInWithCredential(_otpController.text);
                          developer.log('Sign in with OTP successful.');
                        } catch (e, s) {
                          developer.log('Error signing in with OTP.', error: e, stackTrace: s);
                          setState(() {
                            _errorMessage = "Invalid OTP or error signing in.";
                          });
                        } finally {
                          setState(() {
                            _isLoading = false;
                          });
                        }
                      },
                child: _isLoading
                    ? const CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      )
                    : const Text('Verify & Sign In'),
              ),
            ],
            if (_errorMessage != null)
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Text(
                  _errorMessage!,
                  style: const TextStyle(color: Colors.red),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
