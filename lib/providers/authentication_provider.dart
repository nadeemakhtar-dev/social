  import 'dart:convert';
import 'dart:io';

  import 'package:cloud_firestore/cloud_firestore.dart';
  import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
  import 'package:firebase_storage/firebase_storage.dart';
  import 'package:flutter/material.dart';
  import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
  import 'package:shared_preferences/shared_preferences.dart';
  import 'package:social/models/user_model.dart';
import 'package:social/services/hive_service.dart';
  import 'package:social/utlities/Constants.dart';
  import 'package:social/utlities/global_methods.dart';

  class AuthenticationProvider extends ChangeNotifier{

    bool _fcmListenerInitialized = false;

//  void initFCMTokenListener() {
//   if (_fcmListenerInitialized) return;
//   _fcmListenerInitialized = true;

//   FirebaseMessaging.instance.onTokenRefresh.listen((newToken) async {
//     if (_uid == null) return;

//     await _firestore
//         .collection(Constants.usersCollection)
//         .doc(_uid)
//         .set({
//       "fcmToken": newToken,
//     }, SetOptions(merge: true));
//   });
// }

void initFCMTokenListener() {
  if (_fcmListenerInitialized) return;
  _fcmListenerInitialized = true;

  FirebaseMessaging.instance.onTokenRefresh.listen((newToken) async {
    if (_uid == null) return;

    await _firestore
        .collection(Constants.usersCollection)
        .doc(_uid)
        .set({
      Constants.token: newToken,
    }, SetOptions(merge: true));
  });
}

    bool _isLoading = false;
    bool _isSuccessful = false;

    String? _uid;
    String? _phoneNumber;
    UserModel? _userModel;

    


    bool get isLoading => _isLoading;
    bool get isSuccessful => _isSuccessful;
    String? get uid => _uid;
    String? get phoneNumber => _phoneNumber;
    UserModel? get userModel => _userModel;


    void setLoading(bool value) {
      _isLoading = value;
      notifyListeners();
    }

    

    //Instances initialisation
    final FirebaseAuth _auth = FirebaseAuth.instance;
    final FirebaseFirestore _firestore = FirebaseFirestore.instance;
    final FirebaseStorage _storage = FirebaseStorage.instance;
    final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
    String? imageLocalPath;

    List<UserModel> _friendsCache = [];
bool _friendsLoaded = false;

List<UserModel> get friends => _friendsCache;
bool get isFriendsLoaded => _friendsLoaded;
Future<List<UserModel>>? _friendsFuture;

    //Check Authentication State

    Future<bool> checkAuthenticationState() async {
  if (_auth.currentUser == null) return false;

  _uid = _auth.currentUser!.uid;

  // ✅ FIRST load local user (instant UI)
  await getUserDataFromSharedPreferences();


  // ✅ THEN silently sync from Firestore (background)
  // getUserDataFromFirestore();

  // Future.delayed(Duration(milliseconds: 500), () async {
  //   getUserDataFromFirestore();
  //   await saveFCMToken();
  //   initFCMTokenListener();
  // });
  await getUserDataFromFirestore();
// await saveFCMToken();
// initFCMTokenListener();


  return true;
}

// Future<void> saveFCMToken() async {
//   try {
//     final token = await _firebaseMessaging.getToken();

//     if (token == null) return;

//     await _firestore
//         .collection(Constants.usersCollection)
//         .doc(_uid)
//         .set({
//     Constants.token: token,
//     }, SetOptions(merge: true));

//   } catch (e) {
//     debugPrint("FCM TOKEN SAVE ERROR: $e");
//   }
// }

Future<void> saveFCMToken() async {
  try {
    final token = await _firebaseMessaging.getToken();

    if (token == null) return;

    // ✅ Send to backend
    // await sendTokenToBackend(token);

    // (optional) keep firestore if you want
    await _firestore
        .collection(Constants.usersCollection)
        .doc(_uid)
        .set({
      Constants.token: token,
    }, SetOptions(merge: true));

  } catch (e) {
    debugPrint("FCM TOKEN SAVE ERROR: $e");
  }
}


Future<void> sendTokenToBackend(String token) async {
  try {
    final url = Uri.parse("http://YOUR_SERVER_IP:5000/api/notifications/save-token");

    await http.post(
      url,
      headers: {
        "Content-Type": "application/json",
      },
      body: jsonEncode({
        Constants.uid: _uid,
        Constants.phoneNumber: _phoneNumber,
        Constants.token: token,
      }),
    );
  } catch (e) {
    debugPrint("BACKEND TOKEN ERROR: $e");
  }
}



Future<List<UserModel>> getFriendsOnce(List<String> ids) {
  _friendsFuture ??= Future.wait(
    ids.map((id) => _firestore
        .collection(Constants.usersCollection)
        .doc(id)
        .get()
        .then((doc) => UserModel.fromMap(doc.data()!))),
  );

  return _friendsFuture!;
}

//Friends list for hive 

Future<List<UserModel>> getFriendsSmart(List<String> ids) async {
  final hive = HiveService();

  // 🔥 LOCAL
  final localData = hive.getFriends(ids);

  if (localData.isNotEmpty) {
    print("⚡ Loaded from Hive");
  } else {
    print("🌐 No cache, fetching from Firestore");
  }

  // 🔥 REMOTE
  final remoteFriends = await getFriends(ids);

  print("🌐 Fetched from Firestore: ${remoteFriends.length}");

  // 🔥 CACHE UPDATE
  hive.cacheFriends(
    remoteFriends.map((e) => e.toMap()).toList(),
  );

  return remoteFriends.isNotEmpty
      ? remoteFriends
      : localData.map((e) => UserModel.fromMap(e)).toList();
}


Future<List<UserModel>> getFriends(List<String> ids) async {
  final users = await Future.wait(
    ids.map((id) => FirebaseFirestore.instance
        .collection(Constants.usersCollection)
        .doc(id)
        .get()),
  );

  return users
      .map((doc) => UserModel.fromMap(doc.data()!))
      .toList();
}

Future<void> updateAvatar(String svg) async {
  try {
    await _firestore
        .collection(Constants.usersCollection)
        .doc(_uid)
        .update({
      Constants.avatar: svg,
    });

    // ✅ update local model
    _userModel!.avatar = svg;

    await saveUserDataToSharedPreferences();

    notifyListeners();
  } catch (e) {
    print("Avatar update error: $e");
  }
}

Future<void> saveLogoutFeedback({
  required String reason,
  required String feedback,
}) async {
  try {
    await _firestore.collection("logout_feedback").add({
      "uid": _uid,
      "reason": reason,
      "feedback": feedback,
      "timestamp": DateTime.now().millisecondsSinceEpoch,
    });
  } catch (e) {
    print("Logout feedback error: $e");
  }
}

    // Future<bool> checkAuthenticationState() async {

    //   bool isSignedIn = false;
    //   await Future.delayed(Duration(seconds: 2));

    //   if(_auth.currentUser != null){
    //     _uid = _auth.currentUser!.uid;
     

    //     //get user data from firestore
    //     await getUserDataFromFirestore();

    //     //save user data to shared preferences

    //     await saveUserDataToSharedPreferences();

    //     notifyListeners();
    //     isSignedIn = true;
    //   }else {
    //     isSignedIn = false;
    //   }

    //   return isSignedIn;
    // }


     // ================= SAVE IMAGE LOCALLY =================

 Future<String> _saveImageLocally(File file, String uid) async {
  final dir = await getApplicationDocumentsDirectory();
  final localPath = '${dir.path}/profile_$uid.jpg';

  final localFile = File(localPath);

  if (await localFile.exists()) {
    await localFile.delete();
  }

  await file.copy(localPath);
  return localPath;
}

    //Set Last Time user was seen online
    Future<void> updateUserStatus({
      required bool value
    }) async {
      try {
        await _firestore.collection(
          Constants.usersCollection)
          .doc(_auth.currentUser!.uid)
          .update({
            Constants.isOnline: value,
          
        });
      } catch (e) {
        print("Error setting last seen: $e");
      }
    }


    //Check if user is logged in
    Future<bool> checkUserExists() async {
      DocumentSnapshot documentSnapshot = await _firestore.collection(Constants.usersCollection).doc(_uid).get();

      if (documentSnapshot.exists) {
        // User exists
        return true;
      } else {
        // User does not exist
        return false;
      }
    }


    Future<void> getUserDataFromFirestore() async {
  try {
    final documentSnapshot = await _firestore
        .collection(Constants.usersCollection)
        .doc(_uid)
        .get();

    if (!documentSnapshot.exists) return;

    final firestoreUser =
        UserModel.fromMap(documentSnapshot.data() as Map<String, dynamic>);

    // ✅ Preserve local cache path
    String? localPath;

    if (_userModel != null) {
      localPath = _userModel!.imageLocalPath;
    } else {
      final prefs = await SharedPreferences.getInstance();
      final userString = prefs.getString(Constants.userModel);

      if (userString != null) {
        final cachedUser =
            UserModel.fromMap(jsonDecode(userString));
        localPath = cachedUser.imageLocalPath;
      }
    }

    firestoreUser.imageLocalPath = localPath;

    _userModel = firestoreUser;

    await saveUserDataToSharedPreferences();

    notifyListeners();
  } catch (e) {
    print("Error fetching user data: $e");
  }
}

    //get user data from firestore old method below

    // Future<void> getUserDataFromFirestore() async {
    //   try {
    //     DocumentSnapshot documentSnapshot = await _firestore.collection(Constants.usersCollection).doc(_uid).get();

    //     if (documentSnapshot.exists) {
    //       _userModel = UserModel.fromMap(documentSnapshot.data() as Map<String, dynamic>);
    //       notifyListeners();
    //     }
    //   } catch (e) {
    //     print("Error fetching user data: $e");
    //   }
    // }

    //Save user data to firestore

    Future<void> saveUserData({
      required UserModel userModel,
    }) async {
      try {
        await _firestore.collection(Constants.usersCollection).doc(_uid).set(userModel.toMap());
      } catch (e) {
        print("Error saving user data: $e");
      }
    }

    //Save user data to Shared Preferences

    Future<void> saveUserDataToSharedPreferences() async {
      // Implement Shared Preferences saving logic here
      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString(Constants.userModel, jsonEncode(_userModel!.toMap()));
      
    }


    //get data from shared preferences

    Future<void> getUserDataFromSharedPreferences() async {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? userModelString = prefs.getString(Constants.userModel) ?? "";

        _userModel = UserModel.fromMap(jsonDecode(userModelString));
        _uid = _userModel!.uid;
        notifyListeners();
      
    }   
    //Sign In with Phone Number
    // Future<void> signInWithPhoneNumber({
    //   required String phoneNumber,
    //   required BuildContext context,
     

    // }) async {
    //   setLoading(true);
    //   try {
    //     await _auth.verifyPhoneNumber(
    //       phoneNumber: phoneNumber,
    //       verificationCompleted: (PhoneAuthCredential credential) async {
    //         await _auth.signInWithCredential(credential).then((value) async {
    //         _uid = value.user!.uid;
    //         _phoneNumber = value.user!.phoneNumber;
    //         _isSuccessful = true;
    //         setLoading(false);
    //         }
    //         );
            
    //       },
    //       verificationFailed: (FirebaseAuthException e) {
    //         _isSuccessful = false;
    //         setLoading(false);
    //         showSnackBar(context, e.toString());
    //       },
    //       codeSent: (String verificationId, int? resendToken) {
    //         setLoading(false);
    //         //navigate to OTP Screen
    //         // Handle code sent
    //         print("debug: Navigate to OTP Screen");
    //         Navigator.of(context).pushNamed(
    //           Constants.otpScreen,
    //           arguments: {
    //             Constants.verificationID: verificationId,
    //             Constants.phoneNumber: phoneNumber,
    //           },
    //         );
    //       },
    //       codeAutoRetrievalTimeout: (String verificationId) {
    //         // Handle timeout
    //       },
    //     );
    //   } catch (e) {
    //     _isSuccessful = false;
    //     setLoading(false);
        
    //   } 
    // }

    Future<void> updateProfile({
  required String name,
  required String aboutMe,
  File? imageFile,
}) async {
  try {
    setLoading(true);

    String imageUrl = _userModel!.image;
    String? localPath = _userModel!.imageLocalPath;

    if (imageFile != null) {
      // Upload new image
      imageUrl = await storeFileToStorage(
        file: imageFile,
        reference: '${Constants.userImages}/${_uid}.jpg',
      );

      // Overwrite local file
      localPath = await _saveImageLocally(imageFile, _uid!);
    }

    await _firestore
        .collection(Constants.usersCollection)
        .doc(_uid)
        .update({
      Constants.name: name,
      Constants.aboutMe: aboutMe,
      Constants.image: imageUrl,
    });

    _userModel!
      ..name = name
      ..aboutMe = aboutMe
      ..image = imageUrl
      ..imageLocalPath = localPath;

    await saveUserDataToSharedPreferences();

    setLoading(false);
    notifyListeners();
  } catch (e) {
    setLoading(false);
  }
}


    //Update Profile old function without local save below


// Future<void> updateProfile({
//   required String name,
//   required String aboutMe,
//   File? imageFile,
// }) async {
//   try {
//     setLoading(true);

//     String imageUrl = _userModel!.image;

//     if (imageFile != null) {
//       imageUrl = await storeFileToStorage(
//         file: imageFile,
//         reference: '${Constants.userImages}/${_uid}.jpg',
//       );
//     }

//     await _firestore.collection(Constants.usersCollection).doc(_uid).update({
//       Constants.name: name,
//       Constants.aboutMe: aboutMe,
//       Constants.image: imageUrl,
//     });

//     await getUserDataFromFirestore();

//     setLoading(false);
//     notifyListeners();
//   } catch (e) {
//     setLoading(false);
//   }
// }

Future<void> signInWithPhoneNumber({
  required String phoneNumber,
  required BuildContext context,
}) async {
  setLoading(true);

  try {
    await _auth.verifyPhoneNumber(
      phoneNumber: phoneNumber,

      verificationCompleted: (PhoneAuthCredential credential) async {
        try {
          final value = await _auth.signInWithCredential(credential);
          _uid = value.user!.uid;
          _phoneNumber = value.user!.phoneNumber;
          _isSuccessful = true;
        } catch (_) {
          _isSuccessful = false;
        } finally {
          setLoading(false);
        }
      },

      verificationFailed: (FirebaseAuthException e) {
        _isSuccessful = false;
        setLoading(false);
        showSnackBar(context, e.message ?? 'Auth failed');
      },

      codeSent: (String verificationId, int? resendToken) {
        setLoading(false);

        Navigator.of(context).pushNamed(
          Constants.otpScreen,
          arguments: {
            Constants.verificationID: verificationId,
            Constants.phoneNumber: phoneNumber,
          },
        );
      },

      codeAutoRetrievalTimeout: (_) {
        setLoading(false);
      },
    );
  } catch (e) {
    _isSuccessful = false;
    setLoading(false);
  }
}

//Logout User


    //verify OTP Code

  Future<void> verifyOTPCode({
    required String verificationId,
    required String otpCode,
    required BuildContext context,
    required Future<void> Function() onSuccess,
    required Function(String error) onError,
  }) async {
    setLoading(true);

    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: otpCode,
      );

      final value = await _auth.signInWithCredential(credential);

      _uid = value.user!.uid;
      _phoneNumber = value.user!.phoneNumber;
      _isSuccessful = true;

      setLoading(false);
      await onSuccess();
      await saveFCMToken();
      initFCMTokenListener();
    } on FirebaseAuthException catch (e) {
      _isSuccessful = false;
      setLoading(false);

      String message = 'Something went wrong';

      if (e.code == 'invalid-verification-code') {
        message = 'Invalid OTP. Please try again.';
      } else if (e.code == 'session-expired') {
        message = 'OTP expired. Please resend OTP.';
      }

      onError(message);
    } catch (e) {
      _isSuccessful = false;
      setLoading(false);
      onError('Verification failed. Try again.');
    }
  }

  //Save user data to firestore

  Future<void> saveUserDataToFirestore({
  required UserModel userModel,
  required File? fileImage,
  required Function onSuccess,
  required Function onFail,
}) async {
  setLoading(true);

  try {
    if (fileImage != null) {
      // Upload to Firebase
      String imageUrl = await storeFileToStorage(
        file: fileImage,
        reference: '${Constants.userImages}/${userModel.uid}.jpg',
      );

      userModel.image = imageUrl;

      // Save Locally
      String localPath = await _saveImageLocally(fileImage, userModel.uid);
      userModel.imageLocalPath = localPath;
    }

    userModel.lastSeen =
        DateTime.now().millisecondsSinceEpoch.toString();
    userModel.createdAt = userModel.lastSeen;

    _userModel = userModel;
    _uid = userModel.uid;

    await _firestore
        .collection(Constants.usersCollection)
        .doc(userModel.uid)
        .set(userModel.toMap());

    await saveUserDataToSharedPreferences();

    setLoading(false);
    // await saveFCMToken();
    // initFCMTokenListener();
    onSuccess();
    notifyListeners();
  } catch (e) {
    setLoading(false);
    onFail(e.toString());
  }
}

  // void saveUserDataToFirestore({
  //   required UserModel userModel,
  //   required File? fileImage,
  //   required Function onSuccess,
  //   required Function onFail
  // })  async {
  //   setLoading(true);

  //   try{

  //     if(fileImage != null){
  //       //Upload image to storage 

  //       String imageUrl = await  storeFileToStorage(
  //         file: fileImage, reference: '${Constants.userImages}/${userModel.uid}.jpg');
  //       userModel.image = imageUrl;
  //     }

  //     userModel.lastSeen = DateTime.now().microsecondsSinceEpoch.toString();
  //     userModel.createdAt = DateTime.now().microsecondsSinceEpoch.toString();

  //     _userModel = userModel;
  //     _uid = userModel.uid;

  //     //save user Data to firestore

  //   await _firestore
  //   .collection(Constants.usersCollection)
  //   .doc(userModel.uid)
  //   .set(userModel.toMap()
  //   );

  //   _isLoading = false;
  //   onSuccess();
  //   notifyListeners();
  //   } on FirebaseException catch (e) {
  //     setLoading(false);
  //     onFail(e.toString());
  //   }
   
  // }

  //store file to storage and return file url

 

  /// Sign out the current user, clear local user data and shared preferences.
  ///
  /// The optional [onComplete] callback is invoked after sign-out succeeds so
  /// the UI can navigate (e.g. to the login screen).
  // Future<void> logout({
  //   required BuildContext context,
  //   VoidCallback? onComplete,
  // }) async {
  //   setLoading(true);
  //   try {
  //     await _auth.signOut();

  //     // Clear local state
  //     _userModel = null;
  //     _uid = null;
  //     _phoneNumber = null;
  //     _isSuccessful = false;

  //     // Clear stored user model from shared preferences
  //     try {
  //       SharedPreferences prefs = await SharedPreferences.getInstance();
  //       await prefs.remove(Constants.userModel);
  //     } catch (_) {}

  //     notifyListeners();
  //     setLoading(false);

  //     if (onComplete != null) onComplete();
  //   } catch (e) {
  //     setLoading(false);
  //     showSnackBar(context, e.toString());
  //   }
  // }

  //get user Stream

  Stream<DocumentSnapshot> userStream({
    required String userID
  }){
    return _firestore.collection(Constants.usersCollection).doc(userID).snapshots();
  }



  //Stream to get People's List

  Stream<QuerySnapshot> getAllUsersStream(
    {
      required String userID
    }
  ) {
    return _firestore.collection(Constants.usersCollection)
    .where(
      Constants.uid,
      isNotEqualTo: userID,
    ).snapshots();

  }

  //Send Friend Request
  Future<void> sendFriendRequest({
    required String friendID
  }) async{
    try{
     //add our uid to friends requests list
     _firestore
     .collection(Constants.usersCollection)
     .doc(friendID)
     .update({
      Constants.friendRequestsUIDs: FieldValue.arrayUnion([_uid])
     });

     //add friend UID to our friend Request Sent List
     await _firestore.collection(Constants.usersCollection)
     .doc(_uid)
     .update({
      Constants.sentFriendRequestsUIDs: FieldValue.arrayUnion([friendID])
     });

    } on FirebaseAuthException catch(e){
      print("ERROR IS : $e");

    }

  }

  void resetSuccess() {
  _isSuccessful = false;
  notifyListeners();
}


  //Logout button Functionality

//Logut Button from Tutorial
  Future logout() async {
    await _auth.signOut();

    SharedPreferences sharedPreferences = await SharedPreferences.getInstance();

    await sharedPreferences.clear();

    notifyListeners();
  }

  Future <void> cancelFriendRequest({
    required String friendID
    }) async{

      try {
        await _firestore
        .collection(Constants.usersCollection)
        .doc(friendID)
        .update({
          Constants.friendRequestsUIDs : FieldValue.arrayRemove([_uid]),
        });

        await _firestore
        .collection(Constants.usersCollection)
        .doc(friendID)
        .update({
          Constants.sentFriendRequestsUIDs : FieldValue.arrayRemove([friendID])
        });
      } on FirebaseException catch(e){
        print(e);
      }

    }

  Future<void> acceptFriendRequest(
    {
    required String friendID
    }
    ) async {

      //add our uid to friends list
      await _firestore
      .collection(Constants.usersCollection)
      .doc(friendID)
      .update({
        Constants.friendsUIDs: FieldValue.arrayUnion([_uid])
      });

      //add friend uid to our friends list

       await _firestore
      .collection(Constants.usersCollection)
      .doc(_uid)
      .update({
        Constants.friendsUIDs: FieldValue.arrayUnion([friendID])
      });

      //remove our uid from friends request list

      await _firestore
      .collection(Constants.usersCollection)
      .doc(friendID)
      .update({
        Constants.sentFriendRequestsUIDs: FieldValue.arrayRemove([_uid])
      });
      
      //remove friend uid from our friend requests sent list

      await _firestore
      .collection(Constants.usersCollection)
      .doc(_uid)
      .update({
        Constants.friendRequestsUIDs: FieldValue.arrayRemove([friendID])
      });

  }

  //Remove Friend
  Future<void> removeFriend({
    required String friendId
  }) async {

    //remove our uid from friends list
    await _firestore
    .collection(Constants.usersCollection)
    .doc(friendId)
    .update({
      Constants.friendsUIDs: FieldValue.arrayRemove([_uid])
    });

    //remove friend uid from our friends list

    await _firestore
    .collection(Constants.usersCollection)
    .doc(_uid)
    .update({
      Constants.friendsUIDs: FieldValue.arrayRemove([friendId])
    });


  }

  //Get a list of Friends

Future<void> loadFriends() async {
  if (_friendsLoaded) return;

  try {
    _isLoading = true;
    notifyListeners();

    final doc = await _firestore
        .collection(Constants.usersCollection)
        .doc(_uid)
        .get();

    List<dynamic> friendsUIDs = doc.get(Constants.friendsUIDs);

    if (friendsUIDs.isEmpty) {
      _friendsCache = [];
    } else {
      final query = await _firestore
          .collection(Constants.usersCollection)
          .where(FieldPath.documentId, whereIn: friendsUIDs)
          .get();

      _friendsCache = query.docs
          .map((e) => UserModel.fromMap(e.data()))
          .toList();
    }

    _friendsLoaded = true;

  } catch (e) {
    print("Friends load error: $e");
  }

  _isLoading = false;
  notifyListeners();
}

// Future<List<UserModel>> getFriendsList(String uid) async {

//   List<UserModel> friendsList = [];

//   DocumentSnapshot documentSnapshot = await _firestore
//   .collection(Constants.usersCollection)
//   .doc(_uid)
//   .get();

//   List<dynamic> friendsUIDs = documentSnapshot.get(Constants.friendsUIDs);

//   for(String friendUID in friendsUIDs){
//     DocumentSnapshot documentSnapshot = await _firestore
//     .collection(Constants.usersCollection)
//     .doc(friendUID)
//     .get();
//     UserModel friend = UserModel.fromMap(
//       documentSnapshot.data() as Map<String,dynamic>
//     );
//     friendsList.add(friend);

//   }

//   return friendsList;
// }

Future<void> setUserOnline(bool isOnline) async {
  await FirebaseFirestore.instance
      .collection(Constants.usersCollection)
      .doc(userModel!.uid)
      .update({
    Constants.isOnline: isOnline,
    "lastSeen": DateTime.now().millisecondsSinceEpoch.toString(),
  });
}

//get a list of Friend Requests

Future<List<UserModel>> getFriendRequestsList({
  required String uid,
  required String groupID
}) async {

  List<UserModel> friendRequestsList = [];

  if(groupID.isNotEmpty){
    DocumentSnapshot documentSnapshot = await _firestore.collection(Constants.groupsCollection).doc(groupID).get();
      List<dynamic> groupJoinRequests = documentSnapshot.get(Constants.awaitingApprovalUIDs);
     
      for(String groupJoinrequestUserUID in groupJoinRequests){
        DocumentSnapshot documentSnapshot = await _firestore
        .collection(Constants.usersCollection)
        .doc(groupJoinrequestUserUID)
        .get();
        UserModel friendRequest = UserModel.fromMap(documentSnapshot.data() as Map<String,dynamic>);
        friendRequestsList.add(friendRequest);
      }
  }

  DocumentSnapshot documentSnapshot = await _firestore
  .collection(Constants.usersCollection)
  .doc(_uid)
  .get();

  List<dynamic> friendRequestUIDs = documentSnapshot.get(Constants.friendRequestsUIDs);

  for(String friendRequestUID in friendRequestUIDs){
    DocumentSnapshot documentSnapshot = await _firestore
    .collection(Constants.usersCollection)
    .doc(friendRequestUID)
    .get();
    UserModel friendRequest = UserModel.fromMap(
      documentSnapshot.data() as Map<String,dynamic>
    );
    friendRequestsList.add(friendRequest);

  }

  return friendRequestsList;
}
  


  }