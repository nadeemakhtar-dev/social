import 'package:country_picker/country_picker.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import 'package:rounded_loading_button_plus/rounded_loading_button.dart';
import 'package:social/providers/authentication_provider.dart';
import 'package:social/utlities/assets_manager.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final RoundedLoadingButtonController _btnController =
      RoundedLoadingButtonController();
  final TextEditingController _phoneController = TextEditingController();

  bool phoneNumberComplete = false;
  // bool _lastLoadingState = false;

  Country _selectedCountry = Country(
    phoneCode: '91',
    countryCode: 'IN',
    e164Sc: 0,
    geographic: true,
    level: 1,
    name: 'India',
    example: '9289744789',
    displayName: 'India (IN) +91',
    displayNameNoCountryCode: 'IN',
    e164Key: '',
  );

  @override
  void dispose() {
    _phoneController.dispose();

    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final auth = context.watch<AuthenticationProvider>();

    // LOADING → keep spinning
    if (auth.isLoading) {
      _btnController.start();
      return;
    }

    // NOT loading anymore
    if (!auth.isLoading) {
      if (auth.isSuccessful) {
        _btnController.success();
      } else {
        _btnController.stop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthenticationProvider>();

    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            // ensure the scroll view adjusts for the keyboard
            padding: EdgeInsets.only(
              left: 20.0,
              right: 20.0,
              top: 20.0,
              bottom: MediaQuery.of(context).viewInsets.bottom + 20.0,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: IntrinsicHeight(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(height: 50),
                    //Lottie Animation for Login
                    SizedBox(
                      height: 300,
                      width: 300,
                      child: Lottie.asset(
                        AssetsManager.loginAnimation,
                        fit: BoxFit.contain,
                      ),
                    ),

                    Text(
                      'Social',
                      style: GoogleFonts.fugazOne(
                        fontSize: 40,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
                    SizedBox(height: 20),

                    Text(
                      'Connect with friends and the world around you.',
                      style: GoogleFonts.adventPro(
                        fontSize: 16,
                        color: Theme.of(context).textTheme.bodyMedium!.color,
                      ),
                    ),
                    SizedBox(height: 40),

                    TextFormField(
                      keyboardType: TextInputType.phone,
                      controller: _phoneController,
                      maxLength: 10,
                      textInputAction: TextInputAction.done,
                      onChanged: (value) {
                        final trimmed = value.replaceAll(RegExp(r"[^0-9]"), '');

                        setState(() {
                          if (trimmed.length >= 10) {
                            phoneNumberComplete = true;

                            // enforce max length
                            _phoneController.text = trimmed.substring(0, 10);
                            _phoneController.selection =
                                TextSelection.fromPosition(
                                  TextPosition(
                                    offset: _phoneController.text.length,
                                  ),
                                );

                            // 👇 hide keyboard automatically
                            FocusScope.of(context).unfocus();
                          } else {
                            phoneNumberComplete = false;
                          }
                        });
                      },
                      decoration: InputDecoration(
                        hintText: 'Phone Number',
                        hintStyle: GoogleFonts.adventPro(
                          fontSize: 16,
                          color: Theme.of(
                            context,
                          ).textTheme.bodyMedium!.color!.withOpacity(0.6),
                        ),
                        counterText: '',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.0),
                        ),
                        prefixIcon: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 5.0,
                            vertical: 14.0,
                          ),
                          child: GestureDetector(
                            onTap: () {
                              showCountryPicker(
                                context: context,
                                countryListTheme: CountryListThemeData(
                                  bottomSheetHeight: 400,
                                  borderRadius: BorderRadius.only(
                                    topLeft: Radius.circular(10.0),
                                    topRight: Radius.circular(10.0),
                                  ),
                                ),
                                showPhoneCode: true,
                                onSelect: (Country country) {
                                  setState(() {
                                    _selectedCountry = country;
                                  });
                                },
                              );
                            },
                            child: Text(
                              '${_selectedCountry.flagEmoji} +${_selectedCountry.phoneCode} ▼',
                              style: GoogleFonts.adventPro(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: Theme.of(
                                  context,
                                ).textTheme.bodyMedium!.color,
                              ),
                            ),
                          ),
                        ),
                        suffixIcon: authProvider.isLoading
                            ? Padding(
                                padding: const EdgeInsets.all(12.0),
                                child: LoadingAnimationWidget.fourRotatingDots(
                                  color: Theme.of(context).primaryColor,
                                  size: 16,
                                ),
                              )
                            : null,
                      ),
                    ),
                    SizedBox(height: 20),

                    Visibility(
                      // show the Continue button only when phone is complete and no auth request is in progress
                      visible: phoneNumberComplete,
                      child: RoundedLoadingButton(
                        controller: _btnController,
                        borderRadius: 10,
                        color: Colors.blue[400],
                        loaderSize: 18,
                        resetAfterDuration: true,
                        resetDuration: Duration(seconds: 4),
                        onPressed: authProvider.isLoading
                            ? null
                            : () {
                                FocusScope.of(context).unfocus();

                                authProvider.signInWithPhoneNumber(
                                  phoneNumber:
                                      '+${_selectedCountry.phoneCode}${_phoneController.text.trim()}',
                                  context: context,
                                );
                              },

                        child: Text(
                          'Continue',
                          style: GoogleFonts.adventPro(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),

                    // fills remaining space if any
                    Expanded(child: SizedBox.shrink()),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
