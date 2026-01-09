// web/firebase-messaging-sw.js
importScripts("https://www.gstatic.com/firebasejs/9.22.0/firebase-app-compat.js");
importScripts("https://www.gstatic.com/firebasejs/9.22.0/firebase-messaging-compat.js");

firebase.initializeApp({
    apiKey: 'AIzaSyCa2b3A05MmsAjTQh9lJM9imat5ipqPyi4',
    appId: '1:245183640143:web:150d1c31c410cd2bdbf03a',
    messagingSenderId: '245183640143',
    projectId: 'cetym-db960',
    authDomain: 'cetym-db960.firebaseapp.com',
    storageBucket: 'cetym-db960.firebasestorage.app',
});

const messaging = firebase.messaging();

// Opcional: Manejar mensajes en segundo plano
messaging.onBackgroundMessage((payload) => {
  console.log('Mensaje recibido en segundo plano:', payload);
  
  const notificationTitle = payload.notification.title;
  const notificationOptions = {
    body: payload.notification.body,
    icon: '/icons/Icon-192.png'
  };

  self.registration.showNotification(notificationTitle, notificationOptions);
});
