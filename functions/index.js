
const { onDocumentCreated } = require("firebase-functions/v2/firestore");
const functions = require("firebase-functions");
const admin = require("firebase-admin");

admin.initializeApp();


// 🔥 TEST FUNCTION (Postman)
exports.testNotification = functions.https.onRequest(async (req, res) => {
  try {
    const token = req.body.token;

    const message = {
      notification: {
        title: "Test 🔥",
        body: "This is a test notification",
      },
      token: token,
    };

    const response = await admin.messaging().send(message);

    res.send(response);
  } catch (e) {
    console.error(e);
    res.status(500).send(e);
  }
});


// 🔥 REAL CHAT NOTIFICATION FUNCTION
exports.sendMessageNotification = onDocumentCreated(
  "users/{userId}/chats/{contactUID}/messages/{messageId}",
  async (event) => {
    try {
      console.log("🔥 Function triggered");

      // const message = event.data.data();
      const snapshot = event.data;

if (!snapshot) {
  console.log("❌ No snapshot data");
  return;
}

const message = snapshot.data();

if (!message) {
  console.log("❌ No message data");
  return;
}

      const senderId = message.senderUID;
      const receiverId = event.params.userId;

      console.log("👤 senderId:", senderId);
      console.log("📥 receiverId:", receiverId);

      // ✅ Skip sender copy (VERY IMPORTANT)
      if (senderId === receiverId) {
        console.log("⛔ Skipping sender copy");
        return;
      }

      const senderName = message.senderName;
      const text = message.message;

      // 🔥 Get receiver token
      const userDoc = await admin.firestore()
        .collection("users")
        .doc(receiverId)
        .get();

      if (!userDoc.exists) {
        console.log("❌ User not found");
        return;
      }

      const token = userDoc.data().token;

      if (!token) {
        console.log("❌ No FCM token");
        return;
      }

      console.log("📲 Token found:", token);

      console.log("📦 FULL MESSAGE OBJECT:", JSON.stringify(message));
console.log("📝 message.message:", message.message);
console.log("🎯 messageType:", message.messageType);



const rawType = message.messageType;
const type = rawType?.toString().toLowerCase();

console.log("🎯 RAW:", rawType);
console.log("🧠 NORMALIZED:", type);

// normalize to clean value
let normalizedType = "unknown";

if (type?.includes("text")) normalizedType = "text";
else if (type?.includes("image")) normalizedType = "image";
else if (type?.includes("video")) normalizedType = "video";
else if (type?.includes("audio")) normalizedType = "audio";
else if (type?.includes("gif")) normalizedType = "gif";

let bodyText = "";

switch (normalizedType) {
  case "text":
    bodyText = message.message?.slice(0, 50) || "New message";
    break;

  case "image":
    bodyText = "📷 Photo";
    break;

  case "video":
    bodyText = "🎥 Video";
    break;

  case "audio":
    bodyText = "🎵 Audio";
    break;

  case "gif":
    bodyText = "GIF";
    break;

  default:
    bodyText = "New message";
}


//      let bodyText = "";

// const type = message.messageType?.toString().toLowerCase();

// console.log("🧠 processed type:", type);

// if (type?.includes("text")) {
//   bodyText = message.message?.slice(0, 50) || "New message";
// } else if (type?.includes("image")) {
//   bodyText = "📷 Photo";
// } else if (type?.includes("video")) {
//   bodyText = "🎥 Video";
// } else if (type?.includes("audio")) {
//   bodyText = "🎵 Audio";
// } else if (type?.includes("gif")) {
//   bodyText = "GIF";
// } else {
//   bodyText = "New message";
// }

      // 🔥 Final payload
      const payload = {
        notification: {
          title: senderName || "New Message",
          body: bodyText,
        },
        data: {
          senderId: senderId,
          chatId: event.params.contactUID,
        },
        token: token,
      };

      const response = await admin.messaging().send(payload);

      console.log("✅ Notification sent:", response);

    } catch (error) {
      console.error("❌ Notification error:", error);
    }
  }
);