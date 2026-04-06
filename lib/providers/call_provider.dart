import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:social/models/call_model.dart';
import 'package:social/models/user_model.dart';
import 'package:uuid/uuid.dart';

class CallProvider extends ChangeNotifier {

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// CALL USER
  Future<String> makeCall({
  required UserModel caller,
  required UserModel receiver,
  required String callType,
}) async {

  String callID = const Uuid().v4();

  CallModel call = CallModel(
    callID: callID,
    callerUID: caller.uid,
    callerName: caller.name,
    callerImage: caller.image,
    receiverUID: receiver.uid,
    receiverName: receiver.name,
    receiverImage: receiver.image,
    callType: callType,
    status: "ringing",
    createdAt: DateTime.now().millisecondsSinceEpoch,
  );

  await _firestore
      .collection("calls")
      .doc(callID)
      .set(call.toMap());

  return callID;
}
  /// ACCEPT CALL
  Future<void> acceptCall(String callID) async {

    await _firestore
        .collection("calls")
        .doc(callID)
        .update({
      "status":"accepted"
    });

  }

  /// END CALL
  Future<void> endCall(String callID) async {

    await _firestore
        .collection("calls")
        .doc(callID)
        .delete();

  }

  Stream<CallModel?> listenCallStatus(String callID) {
  return _firestore
      .collection("calls")
      .doc(callID)
      .snapshots()
      .map((snapshot) {

    if (!snapshot.exists) return null;

    return CallModel.fromMap(snapshot.data()!);
  });
}

  /// STREAM FOR INCOMING CALL
  Stream<CallModel?> listenIncomingCall(String userUID){

    return _firestore
        .collection("calls")
        .where("receiverUID", isEqualTo: userUID)
        .where("status", isEqualTo: "ringing")
        .snapshots()
        .map((snapshot){

      if(snapshot.docs.isEmpty){
        return null;
      }

      return CallModel.fromMap(snapshot.docs.first.data());

    });

  }

}