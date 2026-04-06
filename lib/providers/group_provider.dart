import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:social/enums/enums.dart';
import 'package:social/models/group_model.dart';
import 'package:social/models/user_model.dart';
import 'package:social/utlities/Constants.dart';
import 'package:social/utlities/global_methods.dart';
import 'package:uuid/uuid.dart';

class GroupProvider extends ChangeNotifier {

  bool _isLoading = false;
  // bool _editSettings = false;
  // bool _approveNewMembers = false;
  // bool _requestToJoin = false;
  // bool _lockMessages = false;

  DateTime? _lastGroupCreatedAt;


  GroupModel _groupModel = GroupModel(
    creatorUID: '', 
    groupName: '', 
    groupDescription: '', 
    groupImage: '', 
    groupID: '', 
    lastMessage: '', 
    senderUID: '', 
    messagetype: MessageEnum.text, 
    messageID: '', 
    timeSent: DateTime.now(), 
    createdAt: DateTime.now(), 
    isPrivate: true, 
    editSettings: true, 
    approveMembers: false, 
    lockMessages: false, 
    requestToJoin: false, 
    memberUIDs: [], 
    adminsUIDs: [], 
    awaitingApprovalUIDs: []
    );

  final List<UserModel> _groupMembersList = [];

  final List<UserModel> _groupAdminsList = [];

  List<String> selectedGroupMembers = [];



  //getters
  bool get isLoading => _isLoading;
  // bool get editSettings => _editSettings;
  // bool get approveNewMembers => _approveNewMembers;
  // bool get requestToJoin => _requestToJoin;
  // bool get lockMessages => _lockMessages;


  GroupModel get groupModel => _groupModel;

  List<UserModel> get groupMembersList => _groupMembersList;

  List<UserModel> get groupAdminsList => _groupAdminsList;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  // final FirebaseStorage _firebaseStorage = FirebaseStorage.instance;



String? validateGroup({
  required GroupModel group,
  required File? fileImage,
}) {
  final name = group.groupName.trim();
  final desc = group.groupDescription.trim();

  if (name.isEmpty) return "Group name required";

  if (name.length < 3 || name.length > 25) {
    return "Group name must be 3–25 chars";
  }

  if (!RegExp(r'^[a-zA-Z0-9 ]+$').hasMatch(name)) {
    return "Invalid group name";
  }

  if (desc.isEmpty || desc.length < 5) {
    return "Description too short";
  }

  if (fileImage == null) {
    return "Group image required";
  }

  if (selectedGroupMembers.isEmpty) {
    return "Select at least 1 member";
  }

  // 🚫 anti-spam
  if (_lastGroupCreatedAt != null) {
    final diff = DateTime.now().difference(_lastGroupCreatedAt!).inSeconds;
    if (diff < 10) {
      return "You're creating groups too fast";
    }
  }

  return null;
}

Future<bool> groupExists(String groupName) async {
  final result = await _firestore
      .collection(Constants.groupsCollection)
      .where("groupName", isEqualTo: groupName.trim())
      .get();

  return result.docs.isNotEmpty;
}


  //=============== setters ===========================//

  void setIsLoading({
    required bool value
  }){
    _isLoading = value;
    notifyListeners();
  }

  void setEditSettings({
    required bool value
  }){
    _groupModel.editSettings = value;
    notifyListeners();

    //return if groupID is empty - meaning we are creating a new group

    if(_groupModel.groupID.isEmpty) return;

    updateGroupDataInFirestore();

  }

  

  void setApproveNewMembers({
    required bool value
  }){
    _groupModel.approveMembers = value;
    notifyListeners();
     //return if groupID is empty - meaning we are creating a new group

    if(_groupModel.groupID.isEmpty) return;

    updateGroupDataInFirestore();
  }

  void setRequestToJoin({
    required bool value
  }){
    _groupModel.requestToJoin = value;
    notifyListeners();
     //return if groupID is empty - meaning we are creating a new group

    if(_groupModel.groupID.isEmpty) return;

    updateGroupDataInFirestore();
  }

  void setLockMessages({
    required bool value
  }){
    _groupModel.lockMessages = value;
    notifyListeners();
     //return if groupID is empty - meaning we are creating a new group

    if(_groupModel.groupID.isEmpty) return;

    updateGroupDataInFirestore();

  }

  //update group settings in firestore

  Future<void> updateGroupDataInFirestore() async{
    try{
      await _firestore
      .collection(Constants.groupsCollection)
      .doc(_groupModel.groupID)
      .update(groupModel.toMap());
    }catch(e){
      print(e.toString());
    }
  }

  // add a group member

  void addmemberToGroup({
    required UserModel groupMember
  }) {
    _groupMembersList.add(groupMember);
    _groupModel.memberUIDs.add(groupMember.uid);
    notifyListeners();
//return if groupID is empty - meaning we are creating a new group

    if(_groupModel.groupID.isEmpty) return;

    updateGroupDataInFirestore();

  }

  // add member as an Admin

  void addMembersToAdmins({
    required UserModel groupAdmin
  }) {
    _groupAdminsList.add(groupAdmin);
    _groupModel.adminsUIDs.add(groupAdmin.uid);

    notifyListeners();
  }

  Future<void> setGroupModel({
    required GroupModel groupModel
  }) async{
    _groupModel = groupModel;
    notifyListeners();
  }

 

  //remove member from group

  // void removeGroupMember({
  //   required UserModel groupMember
  // }){
  //   _groupMembersList.remove(groupMember);
  //   //also remove this member from admins list if he is an admin
  //   _groupAdminsList.remove(groupMember);
  //   _groupModel.adminsUIDs.remove(groupMember.uid);
  //   notifyListeners();

  //   //return if groupID is empty - meaning we are creating a new group

  //   if(_groupModel.groupID.isEmpty) return;

  //   updateGroupDataInFirestore();
  // }

  Future<void> removeGroupMember({
  required UserModel groupMember
}) async {

  _groupMembersList.removeWhere((m) => m.uid == groupMember.uid);

  // remove from members
  _groupModel.memberUIDs.remove(groupMember.uid);

  // remove from admins if needed
  _groupAdminsList.removeWhere((a) => a.uid == groupMember.uid);
  _groupModel.adminsUIDs.remove(groupMember.uid);

  notifyListeners();

  if (_groupModel.groupID.isEmpty) return;

  await updateGroupDataInFirestore();
}

Future<void> leaveGroup({
  required String uid
}) async {

  bool isAdmin = _groupModel.adminsUIDs.contains(uid);
  bool isCreator = _groupModel.creatorUID == uid;

  _groupModel.memberUIDs.remove(uid);
  _groupModel.adminsUIDs.remove(uid);

  if (isAdmin &&
      _groupModel.adminsUIDs.isEmpty &&
      _groupModel.memberUIDs.isNotEmpty) {

    String newAdmin = _groupModel.memberUIDs.first;

    _groupModel.adminsUIDs.add(newAdmin);

    if (isCreator) {
      _groupModel.creatorUID = newAdmin;
    }
  }

  notifyListeners();

  if (_groupModel.groupID.isEmpty) return;

  await updateGroupDataInFirestore();
}

//delete group 

Future<void> deleteGroup() async {

  if(_groupModel.groupID.isEmpty) return;

  await _firestore
      .collection(Constants.groupsCollection)
      .doc(_groupModel.groupID)
      .delete();

  resetGroup();
}

  //remove admin from group

  void removeAdmin({
    required UserModel groupAdmin
  }){
    _groupAdminsList.remove(groupAdmin);
    _groupModel.adminsUIDs.remove(groupAdmin.uid);
    notifyListeners();
  }

  //clear group members list
  Future<void> clearGroupMembersList() async {
    _groupMembersList.clear();
    _groupAdminsList.clear();

     _groupModel = GroupModel(
    creatorUID: '', 
    groupName: '', 
    groupDescription: '', 
    groupImage: '', 
    groupID: '', 
    lastMessage: '', 
    senderUID: '', 
    messagetype: MessageEnum.text, 
    messageID: '', 
    timeSent: DateTime.now(), 
    createdAt: DateTime.now(), 
    isPrivate: true, 
    editSettings: true, 
    approveMembers: false, 
    lockMessages: false, 
    requestToJoin: false, 
    memberUIDs: [], 
    adminsUIDs: [], 
    awaitingApprovalUIDs: []
    );

    notifyListeners();
  }

//get a list of group members data from firestore

Future<List<UserModel>> getGroupMembersDataFromFirestore({
  required bool isAdmin
}) async {
  try {

    List<String> memberUIDs =
        isAdmin ? _groupModel.adminsUIDs : _groupModel.memberUIDs;

    final users = await Future.wait(
      memberUIDs.map((uid) =>
          _firestore.collection(Constants.usersCollection).doc(uid).get()),
    );

    return users.map((doc) => UserModel.fromMap(doc.data()!)).toList();

  } catch (e) {
    print(e.toString());
    return [];
  }
}

//update the group members List

Future<void> updateGroupMembersList() async {

  if (_groupMembersList.isNotEmpty) {
    return; // ✅ use cached data
  }

  setIsLoading(value: true);

  _groupMembersList.addAll(
    await getGroupMembersDataFromFirestore(isAdmin: false),
  );

  setIsLoading(value: false);
}

//update the group members List

Future<void> updateGroupAdminsList() async {

  if (_groupAdminsList.isNotEmpty) {
    return; // ✅ cached
  }

  _groupAdminsList.addAll(
    await getGroupMembersDataFromFirestore(isAdmin: true),
  );

  notifyListeners();
}

  //get a list of UIDs from group members list
  List<String> getGroupMembersUIDs(){
    return _groupMembersList.map((e) => e.uid).toList();
  }

  //get a list of UIDs from group admins list
  List<String> getGroupAdminsUIDs(){
    return _groupAdminsList.map((e) => e.uid).toList();
  }

//   void resetGroup() {
//   _groupMembersList.clear();
//   _groupAdminsList.clear();
//   notifyListeners();
// }

void resetGroup() {
  _groupMembersList.clear();
  _groupAdminsList.clear();
  selectedGroupMembers.clear(); // 🔥 ADD THIS
  notifyListeners();
}

void toggleMember(String uid) {
  if (selectedGroupMembers.contains(uid)) {
    selectedGroupMembers.remove(uid);
  } else {
    selectedGroupMembers.add(uid);
  }
  notifyListeners();
}

  //stream of group data

  Stream<DocumentSnapshot> groupStream({
    required String groupID
  }){
    return _firestore.collection(Constants.groupsCollection).doc(groupID).snapshots();
  }

  //stream users data from firestore
  streamGroupMembersData({
    required List<String> membersUIDs
  }){
    return Stream.fromFuture(
      Future.wait<DocumentSnapshot>(
        membersUIDs.map<Future<DocumentSnapshot>>(
          (uid) async {
            return await _firestore.collection(Constants.usersCollection).doc(uid).get();
          }

        )
      )
    );
  }

//Create Group

Future<void> createGroup({
  required GroupModel newGroupModel,
  required File? fileImage,
  required Function onSuccess,
  required Function(String) onFail,
}) async {
  try {
    setIsLoading(value: true);

    // 🔹 VALIDATION (PROVIDER LEVEL 🔥)
    final validationError = validateGroup(
      group: newGroupModel,
      fileImage: fileImage,
    );

    if (validationError != null) {
      setIsLoading(value: false);
      onFail(validationError);
      return;
    }

    // 🔹 DUPLICATE CHECK
    final exists = await groupExists(newGroupModel.groupName);
    if (exists) {
      setIsLoading(value: false);
      onFail("Group already exists");
      return;
    }

    // 🔹 CREATE GROUP ID
    final groupID = const Uuid().v4();
    newGroupModel.groupID = groupID;

    // 🔹 UPLOAD IMAGE
    if (fileImage != null) {
      final imageUrl = await storeFileToStorage(
        file: fileImage,
        reference: '${Constants.groupImages}/$groupID',
      );
      newGroupModel.groupImage = imageUrl;
    }

    // 🔹 PREVENT DUPLICATES (SET)
    final membersSet = {
      newGroupModel.creatorUID,
      ...selectedGroupMembers,
    };

    final adminsSet = {
      newGroupModel.creatorUID,
    };

    newGroupModel.memberUIDs = membersSet.toList();
    newGroupModel.adminsUIDs = adminsSet.toList();

    // 🔹 SAVE LOCALLY
    setGroupModel(groupModel: newGroupModel);

    // 🔹 FIRESTORE SAVE
    await _firestore
        .collection(Constants.groupsCollection)
        .doc(groupID)
        .set(newGroupModel.toMap());

    // 🔹 UPDATE SPAM TIMER
    _lastGroupCreatedAt = DateTime.now();

    setIsLoading(value: false);
    onSuccess();
  } catch (e) {
    setIsLoading(value: false);
    onFail(e.toString());
  }
}




// Future<void> createGroup({
//   required GroupModel newGroupModel,
//   required File? fileImage,
//   required Function onSuccess,
//   required Function(String) onFail
// }) async{
//   setIsLoading(value: true);

//   try {
//     var groupID = const Uuid().v4();
//     newGroupModel.groupID = groupID;
//     if(fileImage != null){
//       //upload image to firebase storage

//       final String imageUrl = await storeFileToStorage(file: fileImage, reference: '${Constants.groupImages}/$groupID');
//       newGroupModel.groupImage =imageUrl;
      
//     }
//     //add the group admins
//     newGroupModel.adminsUIDs = [newGroupModel.creatorUID, ...getGroupAdminsUIDs()];

//     //add the group members
//     newGroupModel.memberUIDs = [newGroupModel.creatorUID, ...getGroupMembersUIDs()];

//     // update the global groupModel

//     setGroupModel(groupModel: newGroupModel);



//     // //add edit Settings
//     // groupModel.editSettings = editSettings;

//     // //approve new members
//     // groupModel.approveMembers = approveNewMembers;

//     // //add request to join
//     // groupModel.requestToJoin = requestToJoin;

//     // //add lock messages
//     // groupModel.lockMessages = lockMessages;

//     //add group to firebase
//     await _firestore
//     .collection(Constants.groupsCollection)
//     .doc(groupID)
//     .set(newGroupModel.toMap());

//     //set loading to true

//     setIsLoading(value: false);
//     onSuccess();
//   }catch(e){
//     setIsLoading(value: false);
//     onFail(e.toString());
//   }finally {
//   setIsLoading(value: false);
// }

// }

//get all private groups that contains the userID

Stream<List<GroupModel>> getPrivateGroupsStream({
  required String userID
}) {
  return 
   _firestore
    .collection(Constants.groupsCollection)
    .where(Constants.memberUIDs,arrayContains: userID)
    .where(Constants.isPrivate,isEqualTo: true)
    .snapshots()
    .asyncMap((event) {
      List<GroupModel> groups = [];
      for(var group in event.docs){
        groups.add(GroupModel.fromMap(group.data()));
      }
      return groups;  
    });
}

//get all public groups that contains the userID

Stream<List<GroupModel>> getPublicGroupsStream({
  required String userID
}) {
  return 
   _firestore
    .collection(Constants.groupsCollection)
    .where(Constants.isPrivate,isEqualTo: false)
    .snapshots()
    .asyncMap((event) {
      List<GroupModel> groups = [];
      for(var group in event.docs){
        groups.add(GroupModel.fromMap(group.data()));
      }
      return groups;  
    });
}

//Change Group Type

void changeGroupType(){
  _groupModel.isPrivate = !_groupModel.isPrivate;
  notifyListeners();
  updateGroupDataInFirestore();
  }

  //send request to join group

  Future <void> sendRequestToJoinGroup(
    {
      required String groupID,
      required String uid,
      required String groupName,
      required String groupImage,
    }
  ) async{
    await _firestore.collection(Constants.groupsCollection).doc(groupID).update({
      Constants.awaitingApprovalUIDs : FieldValue.arrayUnion([uid])
    });

    //ToDo Send notification to group admins
    
  }

  //Accept request to join group
  Future<void> acceptRequestToJoinGroup(
    {
      required String groupID,
      required String friendID
    }
  ) async{
    await _firestore.collection(Constants.groupsCollection).doc(groupID).update({
      Constants.memberUIDs : FieldValue.arrayUnion([friendID]),
      Constants.awaitingApprovalUIDs: FieldValue.arrayRemove([friendID])
    });

    _groupModel.awaitingApprovalUIDs.remove(friendID);
    _groupModel.memberUIDs.add(friendID);

    notifyListeners();

  }


  
}