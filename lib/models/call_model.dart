class CallModel {

  final String callID;
  final String callerUID;
  final String callerName;
  final String callerImage;

  final String receiverUID;
  final String receiverName;
  final String receiverImage;

  final String callType;
  final String status;
  final int createdAt;

  CallModel({
    required this.callID,
    required this.callerUID,
    required this.callerName,
    required this.callerImage,
    required this.receiverUID,
    required this.receiverName,
    required this.receiverImage,
    required this.callType,
    required this.status,
    required this.createdAt,
  });

  Map<String,dynamic> toMap(){
    return {
      "callID":callID,
      "callerUID":callerUID,
      "callerName":callerName,
      "callerImage":callerImage,
      "receiverUID":receiverUID,
      "receiverName":receiverName,
      "receiverImage":receiverImage,
      "callType":callType,
      "status":status,
      "createdAt":createdAt,
    };
  }

  factory CallModel.fromMap(Map<String,dynamic> map){
    return CallModel(
      callID: map["callID"],
      callerUID: map["callerUID"],
      callerName: map["callerName"],
      callerImage: map["callerImage"],
      receiverUID: map["receiverUID"],
      receiverName: map["receiverName"],
      receiverImage: map["receiverImage"],
      callType: map["callType"],
      status: map["status"],
      createdAt: map["createdAt"],
    );
  }
}