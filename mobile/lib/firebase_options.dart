// Firebase is used only for push notifications (firebase_messaging). Values come from the Firebase
// project snow-village-mkideabox (apps registered 2026-11-17); they identify the app and are not secrets.
// Set in code instead of google-services.json / GoogleService-Info.plist so no native build files change.
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

FirebaseOptions get firebaseOptions =>
    defaultTargetPlatform == TargetPlatform.iOS ? _ios : _android;

const _android = FirebaseOptions(
  apiKey: 'AIzaSyA4RQdRkBJHQQPlUGqw6UzcDfYHkQdG1pk',
  appId: '1:326320694955:android:66ea311e260d73ab0079ee',
  messagingSenderId: '326320694955',
  projectId: 'snow-village-mkideabox',
  storageBucket: 'snow-village-mkideabox.firebasestorage.app',
);

const _ios = FirebaseOptions(
  apiKey: 'AIzaSyAgrxWSDLez_dKHttZat4GjBmdYVzxvrIc',
  appId: '1:326320694955:ios:619c60c074fd30f60079ee',
  messagingSenderId: '326320694955',
  projectId: 'snow-village-mkideabox',
  storageBucket: 'snow-village-mkideabox.firebasestorage.app',
  iosBundleId: 'com.mkideabox.snowvillage',
);
