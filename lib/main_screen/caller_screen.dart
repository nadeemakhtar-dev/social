import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:social/models/call_model.dart';
import 'package:social/providers/call_provider.dart';

class CallingScreen extends StatelessWidget {

  final CallModel call;

  const CallingScreen({super.key, required this.call});

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: Colors.black,
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [

          CircleAvatar(
            radius: 60,
            backgroundImage: NetworkImage(call.receiverImage),
          ),

          const SizedBox(height:20),

          Text(
            call.receiverName,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
            ),
          ),

          const SizedBox(height:10),

          const Text(
            "Calling...",
            style: TextStyle(color: Colors.grey),
          ),

          const SizedBox(height:50),

          FloatingActionButton(
            backgroundColor: Colors.red,
            onPressed: (){
              context.read<CallProvider>().endCall(call.callID);
              Navigator.pop(context);
            },
            child: const Icon(Icons.call_end),
          )

        ],
      ),
    );
  }
}