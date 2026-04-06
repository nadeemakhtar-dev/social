import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:lottie/lottie.dart';
import 'package:pinput/pinput.dart';
import 'package:provider/provider.dart';
import 'package:social/providers/authentication_provider.dart';
import 'package:social/utlities/Constants.dart';
import 'package:social/utlities/assets_manager.dart';
import 'package:social/utlities/global_methods.dart';

class OTPScreen extends StatefulWidget {
  const OTPScreen({super.key});

  @override
  State<OTPScreen> createState() => _OTPScreenState();
}

class _OTPScreenState extends State<OTPScreen> {
  final controller = TextEditingController();
  final focusNode = FocusNode();
  String? otpCode;

  @override
  void dispose() {
    controller.dispose();
    focusNode.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AuthenticationProvider>().resetSuccess();
    });
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)!.settings.arguments as Map;
    final verificationId = args[Constants.verificationID] as String;
    final phoneNumber = args[Constants.phoneNumber] as String;

    final authProvider = context.watch<AuthenticationProvider>();

    final defaultPintheme = PinTheme(
      width: 64,
      height: 64,
      textStyle: GoogleFonts.openSans(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: Theme.of(context).textTheme.bodyMedium!.color,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? Colors.white10
            : Colors.grey.withOpacity(0.1),
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.lightBlue.withOpacity(0.04),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
        border: Border.all(color: Colors.transparent),
      ),
    );

    final focusedPinTheme = defaultPintheme.copyWith(
      decoration: defaultPintheme.decoration!.copyWith(
        color: Theme.of(context).cardColor,
        border: Border.all(color: Colors.lightBlue.shade100, width: 2),
      ),
    );

    final submittedPinTheme = defaultPintheme.copyWith(
      decoration: defaultPintheme.decoration!.copyWith(
        color: Theme.of(context).primaryColor.withOpacity(0.08),
        border: Border.all(color: Theme.of(context).primaryColor, width: 1.5),
      ),
    );

    final errorPinTheme = defaultPintheme.copyWith(
      decoration: defaultPintheme.decoration!.copyWith(
        color: Colors.red.withOpacity(0.03),
        border: Border.all(color: Colors.redAccent, width: 1.8),
      ),
    );
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: EdgeInsets.only(
                left: 24.0,
                right: 24.0,
                top: 16.0,
                bottom: MediaQuery.of(context).viewInsets.bottom + 16.0,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(height: 50),

                      Lottie.asset(AssetsManager.otpAnimation, height: 200),

                      Text(
                        'Verification',
                        style: GoogleFonts.adventPro(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).textTheme.bodyMedium!.color,
                        ),
                      ),

                      SizedBox(height: 20),

                      Text(
                        'Enter the OTP sent to your phone number',
                        style: GoogleFonts.adventPro(
                          fontSize: 16,
                          color: Theme.of(context).textTheme.bodyMedium!.color,
                        ),
                      ),

                      SizedBox(height: 10),

                      Text(
                        phoneNumber,
                        style: GoogleFonts.openSans(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).textTheme.bodyMedium!.color,
                        ),
                      ),

                      SizedBox(height: 20),

                      SizedBox(
                        height: 60,
                        child: Pinput(
                          length: 6,
                          controller: controller,
                          focusNode: focusNode,
                          defaultPinTheme: defaultPintheme,
                          focusedPinTheme: focusedPinTheme,
                          submittedPinTheme: submittedPinTheme,
                          errorPinTheme: errorPinTheme,
                          pinAnimationType: PinAnimationType.scale,
                          animationDuration: Duration(milliseconds: 140),
                          keyboardType: TextInputType.number,
                          showCursor: true,
                          onCompleted: (pin) {
                            setState(() {
                              otpCode = pin;
                            });

                            verifyOTPCode(
                              verificationId: verificationId,
                              otpCode: otpCode!,
                            );
                          },
                        ),
                      ),

                      SizedBox(height: 15),
                      
                      if (authProvider.isLoading)
                        LoadingAnimationWidget.fourRotatingDots(
                          color: Theme.of(context).primaryColor,
                          size: 30,
                        )
                      else if (authProvider.isSuccessful)
                      const Icon(
          Icons.verified,
          color: Colors.blue,
          size: 30,
        ),

                      SizedBox(height: 20),

                      Text(
                        'Didn\'t receive the code? ',
                        style: GoogleFonts.adventPro(
                          fontSize: 18,
                          color: Theme.of(context).textTheme.bodyMedium!.color,
                        ),
                      ),

                      if (!authProvider.isLoading)
                        TextButton(
                          onPressed: () {
                            // Resend OTP logic here
                          },
                          child: Text(
                            "Resend OTP",
                            style: GoogleFonts.abhayaLibre(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).primaryColor,
                            ),
                          ),
                        ),

                      Expanded(child: SizedBox.shrink()),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void verifyOTPCode({
    required String verificationId,
    required String otpCode,
  }) async {
    // Implement OTP verification logic here
    final authProvider = context.read<AuthenticationProvider>();

    authProvider.verifyOTPCode(
      verificationId: verificationId,
      otpCode: otpCode,
      context: context,
      onSuccess: () async {
        //1. Check if user exists in Firestore

        bool userExists = await authProvider.checkUserExists();

        if (userExists) {
          //* Get user data from Firestore
          await authProvider.getUserDataFromFirestore();

          //*Save user information to provider/shared preferences
          await authProvider.saveUserDataToSharedPreferences();

          //2. If user exists, navigate to Home Screen

          navigate(userExists: true);

          //3. Save user information to provider/shared preferences
        } else {
          //4.If user doesn't exist, navigate to User Information Screen to collect additional details
          navigate(userExists: false);
        }
      },
      onError: (error) {
        showSnackBar(context, error);
        controller.clear(); // optional: clear OTP input
        focusNode.requestFocus(); // optional: refocus
      },
    );
  }

  void navigate({required bool userExists}) {
    if (userExists) {
      Navigator.pushNamedAndRemoveUntil(
        context,
        Constants.homeScreen,
        (route) => false,
      );
    } else {
      Navigator.pushNamedAndRemoveUntil(
        context,
        Constants.userInformationScreen,
        (route) => false,
      );
    }
  }
}
