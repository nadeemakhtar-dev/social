import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class WebRTCService {

  RTCPeerConnection? peerConnection;

  final RTCVideoRenderer localRenderer = RTCVideoRenderer();
  final RTCVideoRenderer remoteRenderer = RTCVideoRenderer();

  MediaStream? localStream;

  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  Future<void> initRenderers() async {
    await localRenderer.initialize();
    await remoteRenderer.initialize();
  }

  Future<void> openCamera() async {

    final mediaConstraints = {
      'audio': true,
      'video': {'facingMode': 'user'}
    };

    localStream =
        await navigator.mediaDevices.getUserMedia(mediaConstraints);

    localRenderer.srcObject = localStream;
  }

Future<void> initPeerConnection(String callId) async {

  Map<String, dynamic> config = {
    'iceServers': [
      {'urls': 'stun:stun.l.google.com:19302'}
    ]
  };

  peerConnection = await createPeerConnection(config);

  localStream!.getTracks().forEach((track) {
    peerConnection!.addTrack(track, localStream!);
  });

  peerConnection!.onTrack = (event) {
    remoteRenderer.srcObject = event.streams[0];
  };

  peerConnection!.onIceCandidate = (candidate) {
    firestore
        .collection("calls")
        .doc(callId)
        .collection("candidates")
        .add(candidate.toMap());
  };
}
  Future<void> createOffer(String callId) async {

    var offer = await peerConnection!.createOffer();

    await peerConnection!.setLocalDescription(offer);

    await firestore.collection("calls").doc(callId).set({
      "offer": offer.toMap()
    });
  }

  Future<void> createAnswer(String callId) async {

    var answer = await peerConnection!.createAnswer();

    await peerConnection!.setLocalDescription(answer);

    await firestore.collection("calls").doc(callId).update({
      "answer": answer.toMap()
    });
  }

  Future<void> listenForOffer(String callId) async {

    firestore.collection("calls").doc(callId).snapshots().listen((snapshot) async {

      if (snapshot.data()?['offer'] != null) {

        var offer = snapshot.data()?['offer'];

        await peerConnection!.setRemoteDescription(
          RTCSessionDescription(
            offer['sdp'],
            offer['type'],
          ),
        );
      }

      if (snapshot.data()?['answer'] != null) {

        var answer = snapshot.data()?['answer'];

        await peerConnection!.setRemoteDescription(
          RTCSessionDescription(
            answer['sdp'],
            answer['type'],
          ),
        );
      }
    });
  }

}