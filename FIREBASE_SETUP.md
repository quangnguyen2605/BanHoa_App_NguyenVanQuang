# Hướng dẫn cấu hình Firebase cho ứng dụng BanHoa

## Bước 1: Cấu hình Firebase Console

1. Truy cập: https://console.firebase.google.com/u/0/project/banhoa-3f7cc
2. Đảm bảo bạn đã tạo project "banhoa-3f7cc"
3. Trong project, vào Firestore Database và tạo collection "BanHoa"

## Bước 2: Thêm ứng dụng Flutter vào Firebase

### Cấu hình cho Android:

1. Trong Firebase Console, vào Project Settings > General
2. Nhấn vào biểu tượng Android để thêm ứng dụng
3. Nhập package name: `com.example.banhoa`
4. Tải file `google-services.json` và đặt vào `android/app/google-services.json`
5. Mở file `android/build.gradle` và thêm:
   ```gradle
   buildscript {
     dependencies {
       classpath 'com.google.gms:google-services:4.3.15'
     }
   }
   ```
6. Mở file `android/app/build.gradle` và thêm:
   ```gradle
   apply plugin: 'com.google.gms.google-services'
   ```

### Cấu hình cho iOS:

1. Trong Firebase Console, nhấn vào biểu tượng iOS
2. Nhập bundle identifier: `com.example.banhoa`
3. Tải file `GoogleService-Info.plist` và đặt vào `ios/Runner/GoogleService-Info.plist`
4. Mở file `ios/Runner/Runner.xcodeproj` trong Xcode
5. Thêm file `GoogleService-Info.plist` vào project

### Cấu hình cho Web:

1. Trong Firebase Console, nhấn vào biểu tượng Web (`</>`)
2. Nhập tên ứng dụng: "BanHoa Web"
3. Nhấn "Register app"
4. Copy đoạn mã Firebase configuration (firebaseConfig)
5. Dán vào file `web/index.html` trong thẻ `<body>` trước script khác

Ví dụ cấu hình trong `web/index.html`:
```html
<body>
  <script src="https://www.gstatic.com/firebasejs/9.6.1/firebase-app-compat.js"></script>
  <script src="https://www.gstatic.com/firebasejs/9.6.1/firebase-firestore-compat.js"></script>
  <script>
    // Your web app's Firebase configuration
    const firebaseConfig = {
      apiKey: "your-api-key",
      authDomain: "banhoa-3f7cc.firebaseapp.com",
      projectId: "banhoa-3f7cc",
      storageBucket: "banhoa-3f7cc.appspot.com",
      messagingSenderId: "your-sender-id",
      appId: "your-app-id"
    };
    // Initialize Firebase
    firebase.initializeApp(firebaseConfig);
  </script>
  <script src="main.dart.js" type="application/javascript"></script>
</body>
```

## Bước 3: Cấu hình Firestore Rules

Trong Firebase Console, vào Firestore Database > Rules và đặt:

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /{document=**} {
      allow read, write: if true;
    }
  }
}
```

## Bước 4: Cài đặt dependencies

Chạy lệnh:
```bash
flutter pub get
```

## Bước 5: Chạy ứng dụng

```bash
flutter run
```

## Cấu trúc dữ liệu Firestore

Collection: `BanHoa`

Mỗi document có cấu trúc:
```json
{
  "name": "Tên hoa",
  "description": "Mô tả chi tiết",
  "imageUrl": "URL hình ảnh",
  "price": 150000,
  "advantages": ["Ưu điểm 1", "Ưu điểm 2"],
  "disadvantages": ["Nhược điểm 1", "Nhược điểm 2"]
}
```

## Chức năng đã triển khai:

✅ **Thêm hoa mới** - Nút + ở góc phải màn hình
✅ **Sửa thông tin hoa** - Nút edit (biểu tượng bút) trên mỗi card
✅ **Xóa hoa** - Nút delete (biểu tượng thùng rác) trên mỗi card  
✅ **Mua hoa** - Nút "Mua" trên mỗi card (hiển thị thông báo)
✅ **Hiển thị đầy đủ thông tin** - Tên, mô tả, giá, ưu điểm, nhược điểm
✅ **Refresh dữ liệu** - Kéo xuống để làm mới

## Lưu ý quan trọng:

- Đảm bảo Firebase project đã được cấu hình đúng
- Kiểm tra kết nối mạng khi chạy ứng dụng
- Nếu có lỗi về kết nối, kiểm tra lại file cấu hình JSON/Plist
- Rules của Firestore cần cho phép read/write để test
