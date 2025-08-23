# Firebase Authentication Setup Guide

## Step 1: Enable Firebase Authentication

1. **Open Firebase Console**: https://console.firebase.google.com/project/wacci-seeds-marketplace-2025/authentication
2. **Click "Get Started"** button to enable Authentication
3. **Go to "Sign-in method" tab**
4. **Enable "Email/Password" provider:**
   - Click on "Email/Password"
   - Toggle "Enable" to ON
   - Click "Save"

## Step 2: Enable Cloud Firestore

1. **Open Firestore Console**: https://console.firebase.google.com/project/wacci-seeds-marketplace-2025/firestore
2. **Click "Create database"**
3. **Choose "Start in test mode"** (for development)
4. **Select a location** (preferably closest to your users)
5. **Click "Done"**

## Step 3: Enable Firebase Storage (Optional but recommended)

1. **Open Storage Console**: https://console.firebase.google.com/project/wacci-seeds-marketplace-2025/storage
2. **Click "Get started"**
3. **Choose "Start in test mode"**
4. **Select same location as Firestore**
5. **Click "Done"**

## Step 4: Verify Setup

After completing the above steps, run these commands to verify:

```bash
# Test Firebase Auth (should not give CONFIGURATION_NOT_FOUND error)
firebase auth:export test.json --project wacci-seeds-marketplace-2025

# Test Firestore (should list indexes)
firebase firestore:indexes --project wacci-seeds-marketplace-2025
```

## Step 5: Test Authentication in App

1. **Restart your Flutter app**: `flutter run`
2. **Try to register a new user**
3. **Try to sign in with the created user**

## Common Issues & Solutions

### Issue: "Authentication failed. Please try again."
- **Solution**: Check if Authentication is properly enabled in Firebase Console
- **Verify**: Email/Password provider is enabled

### Issue: "Network error. Please check your connection."
- **Solution**: Check if APIs are enabled in Google Cloud Console
- **Links**: 
  - https://console.developers.google.com/apis/api/identitytoolkit.googleapis.com/overview?project=wacci-seeds-marketplace-2025
  - https://console.developers.google.com/apis/api/firestore.googleapis.com/overview?project=wacci-seeds-marketplace-2025

### Issue: CORS errors in web browser
- **Solution**: Add your domain to Firebase Auth authorized domains
- **Location**: Firebase Console > Authentication > Settings > Authorized domains

## Security Rules (Important!)

### Firestore Rules (Updated for Admin Access):
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users can only read/write their own data
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Products are readable by all, writable by admins only
    match /products/{productId} {
      allow read: if true;
      allow write: if request.auth != null && 
                      get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin';
    }
    
    // Orders - allow users to read their own orders, admins to read all
    match /orders/{orderId} {
      allow read: if request.auth != null && 
                     (resource.data.userId == request.auth.uid || 
                      get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin');
      allow write: if request.auth != null && 
                      (resource.data.userId == request.auth.uid || 
                       get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin');
    }
    
    // Categories are readable by all, writable by admins
    match /categories/{categoryId} {
      allow read: if true;
      allow write: if request.auth != null && 
                      get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin';
    }
    
    // Reviews are readable by all, writable by authenticated users
    match /reviews/{reviewId} {
      allow read: if true;
      allow write: if request.auth != null;
    }
    
    // Cart items are private to users
    match /cart/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
  }
}
```

### Firebase Storage Rules:
```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    // Product images - readable by all, writable by admins and authenticated users
    match /product_images/{imageId} {
      allow read: if true;
      allow write: if request.auth != null;
      allow delete: if request.auth != null && 
                       get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin';
    }
    
    // User profile images - readable by all, writable by owner
    match /user_profiles/{userId} {
      allow read: if true;
      allow write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Category images - readable by all, writable by admins
    match /category_images/{categoryId} {
      allow read: if true;
      allow write: if request.auth != null && 
                      get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin';
    }
    
    // Default rule for other paths
    match /{allPaths=**} {
      allow read: if true;
      allow write: if request.auth != null;
    }
  }
}
```

## Storage Configuration

Your Firebase Storage URL: `gs://wacci-seeds-marketplace-2025.firebasestorage.app`

### Storage Structure:
```
gs://wacci-seeds-marketplace-2025.firebasestorage.app/
├── product_images/
│   ├── product_001.jpg
│   ├── product_002_0.jpg
│   └── product_002_1.jpg
├── user_profiles/
│   ├── user123.jpg
│   └── admin_001.jpg
├── category_images/
│   ├── grains.jpg
│   ├── vegetables.jpg
│   └── legumes.jpg
└── temp/
    └── uploads/
```

## Next Steps After Setup

1. **Create test user account** in your app
2. **Verify user appears** in Firebase Console > Authentication > Users
3. **Test Firestore data** by creating some documents
4. **Update security rules** for production

---

**Note**: Make sure to complete Step 1 and Step 2 before testing the app again!
