enum FriendViewType {
  friends,
  friendRequests,
  groupView,
  allUsers
}

enum MessageEnum {
  text,
  image,
  video,
  audio,
  textSticker,
  location,
  document,
  
}


enum ChatFilter {
  all,
  unread,
  muted,
  archived,
}

enum CallStatus { 
  calling,
  accepted,
  ringing
}

enum MessageStatus {
  sending,
  sent,
  seen,
}

enum GroupType {

  private,
  public
}

//extension convert Message Enum To String on String

extension MessageEnumExtension on String {
  MessageEnum toMessageEnum(){
    switch(this) {
      case 'text':
        return MessageEnum.text;
      case 'image':
      return MessageEnum.image;
      case 'video':
      return MessageEnum.video;
      case 'audio':
      return MessageEnum.audio;
      case 'textSticker':
        return MessageEnum.textSticker; // 👈 ADD THIS
      default:
      return MessageEnum.text;
    }
  }
}