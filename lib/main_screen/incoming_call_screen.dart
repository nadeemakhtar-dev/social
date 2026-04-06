import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:social/main_screen/caller_screen.dart';
import 'package:social/models/call_model.dart';
import 'package:social/providers/call_provider.dart';

class IncomingCallScreen extends StatelessWidget {

  final CallModel call;

  const IncomingCallScreen({super.key, required this.call});

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: Colors.black,
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [

          CircleAvatar(
            radius: 60,
            backgroundImage: NetworkImage(call.callerImage),
          ),

          const SizedBox(height:20),

          Text(
            call.callerName,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
            ),
          ),

          const SizedBox(height:40),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [

              FloatingActionButton(
                backgroundColor: Colors.red,
                onPressed: (){
                  context.read<CallProvider>().endCall(call.callID);
                  Navigator.pop(context);
                },
                child: const Icon(Icons.call_end),
              ),

              FloatingActionButton(
                backgroundColor: Colors.green,
                onPressed: (){
                  context.read<CallProvider>().acceptCall(call.callID);

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CallingScreen(call: call),
                    ),
                  );

                },
                child: const Icon(Icons.call),
              )

            ],
          )

        ],
      ),
    );
  }
}