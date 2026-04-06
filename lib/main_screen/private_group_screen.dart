import 'package:date_format/date_format.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:provider/provider.dart';
import 'package:social/models/group_model.dart';
import 'package:social/providers/authentication_provider.dart';
import 'package:social/providers/group_provider.dart';
import 'package:social/utlities/Constants.dart';
import 'package:social/utlities/global_methods.dart';
import 'package:social/widgets/chat_message_widget.dart';

class PrivateGroupScreen extends StatefulWidget {
  const PrivateGroupScreen({super.key});

  @override
  State<PrivateGroupScreen> createState() => _PrivateGroupScreenState();
}

class _PrivateGroupScreenState extends State<PrivateGroupScreen> {
  @override
  Widget build(BuildContext context) {
    final uid = context.read<AuthenticationProvider>().userModel!.uid;
    return SafeArea(child: 
    Column(
      children: [
        Padding(padding: EdgeInsets.all(8.0),
        child: CupertinoSearchTextField(
          onChanged: (value){

          },

        ),
        
        ),
        StreamBuilder<List<GroupModel>>(
          stream: context.read<GroupProvider>().getPrivateGroupsStream(userID: uid),
           builder: (context,snapshot){
            if(snapshot.connectionState == ConnectionState.waiting){
              return Center(
                child: LoadingAnimationWidget.staggeredDotsWave(
                  color: Colors.blue, size: 20),

              );
            }
            if(snapshot.data!.isEmpty){

              return Center(
                child: Text("No Private groups"),
              );
            }

            return Expanded(
              child: ListView.builder(
                itemCount: snapshot.data!.length,
                itemBuilder: (context,index){
                  final groupModel = snapshot.data![index];
                   final dateTime = formatDate(groupModel.timeSent, [hh, ":", nn, ' ', am]);
                  return ChatMessageWidget(
                    group: groupModel, 
                    isGroup: true, 
                    onTap: (){
                  context.read<GroupProvider>().setGroupModel(groupModel: groupModel).whenComplete((){
                        Navigator.pushNamed(context, Constants.chatScreen,
        arguments: {
          Constants.contactUID : groupModel.groupID,
          Constants.contactName : groupModel.groupName,
          Constants.contactImage : groupModel.groupImage,
          Constants.groupID : groupModel.groupID
        }
        );
                  });

                    },
                    isMuted: false,
                    
                    );
                })
              );
           })
      ],
    )
    );
  }
}