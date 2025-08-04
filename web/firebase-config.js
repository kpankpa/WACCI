import 'firebase_options.dart';

// For Firebase JS SDK v9+
const firebaseConfig = {
  apiKey: "your-api-key",
  authDomain: "wacci-marketplace.firebaseapp.com",
  projectId: "wacci-marketplace",
  storageBucket: "wacci-marketplace.appspot.com",
  messagingSenderId: "your-sender-id",
  appId: "your-app-id"
};

// Initialize Firebase
import { initializeApp } from 'firebase/app';
import { getAuth } from 'firebase/auth';
import { getFirestore } from 'firebase/firestore';
import { getStorage } from 'firebase/storage';

const app = initializeApp(firebaseConfig);
export const auth = getAuth(app);
export const db = getFirestore(app);
export const storage = getStorage(app);
