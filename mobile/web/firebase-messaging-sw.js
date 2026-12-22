importScripts(
  'https://www.gstatic.com/firebasejs/10.13.2/firebase-app-compat.js'
);

importScripts(
  'https://www.gstatic.com/firebasejs/10.13.2/firebase-messaging-compat.js'
);

firebase.initializeApp({
  apiKey: "AIzaSyBYQ3tU3UvBxPp4GSQigI2pJ11CGAqXnsw",
  authDomain: "mycsd-cat301.firebaseapp.com",
  projectId: "mycsd-cat301",
  storageBucket: "mycsd-cat301.firebasestorage.app",
  messagingSenderId: "646491628621",
  appId: "1:646491628621:web:759e0c45b0d0d077a52804"
});

const messaging = firebase.messaging();

messaging.onBackgroundMessage(function(payload) {
  console.log('Background notification received:', payload);
});