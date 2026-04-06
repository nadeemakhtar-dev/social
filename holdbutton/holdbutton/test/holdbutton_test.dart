import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:holdbutton/holdbutton.dart';

void main() {
  testWidgets('HoldableButton renders child', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: HoldableButton(
            buttonColor: Colors.blue,
            loadingColor: Colors.white,
            duration: 2,
            loadingType: LoadingType.fillLoading,
            onConfirm: () {},
            child: const Text('Hold Me'),
          ),
        ),
      ),
    );

    expect(find.text('Hold Me'), findsOneWidget);
  });

  testWidgets('HoldableButton calls onStart on long press start', (tester) async {
    bool started = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: HoldableButton(
            buttonColor: Colors.blue,
            loadingColor: Colors.white,
            duration: 2,
            loadingType: LoadingType.fillLoading,
            onStart: () => started = true,
            onConfirm: () {},
            child: const Text('Hold'),
          ),
        ),
      ),
    );

    await tester.longPress(find.text('Hold'));
    await tester.pump();

    expect(started, true);
  });

  testWidgets('HoldableButton completes after duration', (tester) async {
    bool confirmed = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: HoldableButton(
            buttonColor: Colors.blue,
            loadingColor: Colors.white,
            duration: 1,
            tick: const Duration(milliseconds: 100),
            loadingType: LoadingType.fillLoading,
            onConfirm: () => confirmed = true,
            child: const Text('Hold'),
          ),
        ),
      ),
    );

    await tester.longPress(find.text('Hold'));
    await tester.pump(const Duration(seconds: 2));

    expect(confirmed, true);
  });

  testWidgets('HoldableButton does not start when disabled', (tester) async {
    bool confirmed = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: HoldableButton(
            enabled: false,
            buttonColor: Colors.blue,
            loadingColor: Colors.white,
            duration: 1,
            loadingType: LoadingType.fillLoading,
            onConfirm: () => confirmed = true,
            child: const Text('Hold'),
          ),
        ),
      ),
    );

    await tester.longPress(find.text('Hold'));
    await tester.pump(const Duration(seconds: 2));

    expect(confirmed, false);
  });
}
