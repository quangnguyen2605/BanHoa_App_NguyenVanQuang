# 🚀 HƯỚNG DẪN KẾT NỐI FIREBASE THẬT

## Hiện tại trạng thái:
✅ UI và chức năng đã hoàn chỉnh  
✅ Đang sử dụng **MockFirebaseService** (dữ liệu giả)  
❌ Chưa kết nối Firebase thật  

## Các bước để kết nối Firebase thật:

### Bước 1: Lấy thông tin cấu hình Firebase

1. Truy cập: https://console.firebase.google.com/u/0/project/banhoa-3f7cc
2. Vào **Project Settings** (biểu tượng bánh răng cưa)
3. Chọn tab **General**
4. Cuộn xuống phần **Your apps**
5. Nếu chưa có app Web, nhấn **Add app** → **Web** (`</>`)
6. Nhập tên app: "BanHoa Web" → **Register app**
7. **Copy** đoạn mã `firebaseConfig` (dạng object JavaScript)

### Bước 2: Cập nhật Firebase Configuration

Mở file `web/index.html` và tìm đoạn:

```javascript
// TODO: CẬP NHẬT THÔNG TIN NÀY TỪ FIREBASE CONSOLE
const firebaseConfig = {
  apiKey: "AIzaSyXXXXXXXXXXXXXXXXXXXXXXXXXXX", // ← THAY THỬ CÁI NÀY
  authDomain: "banhoa-3f7cc.firebaseapp.com",
  projectId: "banhoa-3f7cc",
  storageBucket: "banhoa-3f7cc.appspot.com",
  messagingSenderId: "123456789", // ← THAY THỬ CÁI NÀY
  appId: "1:123456789:web:abcdef123456" // ← THAY THỬ CÁI NÀY
};
```

**Thay thế** các giá trị `apiKey`, `messagingSenderId`, `appId` bằng thông tin thật từ Firebase Console.

### Bước 3: Cấu hình Firestore Rules

1. Trong Firebase Console, vào **Firestore Database**
2. Chọn tab **Rules**
3. Thay thế nội dung bằng:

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
4. Nhấn **Publish**

### Bước 4: Kích hoạt Firebase trong code

Mở file `lib/services/database_service.dart` và thay đổi:

```dart
static bool useFirebase = false; // Đổi thành true
```

Thành:

```dart
static bool useFirebase = true; // Kích hoạt Firebase thật
```

### Bước 5: Kích hoạt Firebase initialization

Mở file `lib/main.dart` và bỏ comment:

```dart
import 'package:firebase_core/firebase_core.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(); // ← BỎ COMMENT DÒNG NÀY
  runApp(const FlowerApp());
}
```

### Bước 6: Chạy lại ứng dụng

```bash
flutter run -d chrome --web-port=8083
```

## 🔍 Kiểm tra kết nối

Sau khi cấu hình xong:

1. **Mở ứng dụng** - Nếu không có lỗi Firebase, kết nối thành công
2. **Thêm hoa mới** - Dữ liệu sẽ xuất hiện trong Firestore Console
3. **Kiểm tra Firestore Console** → Collection "BanHoa" → Xem dữ liệu

## 🚨 Lỗi thường gặp:

### Lỗi "Firebase initialization failed"
- Kiểm tra lại `firebaseConfig` trong `index.html`
- Đảm bảo các giá trị được copy đúng từ Firebase Console

### Lỗi "Missing or insufficient permissions"
- Kiểm tra Firestore Rules đã được publish chưa
- Đảm bảo rules cho phép `read, write: if true`

### Lỗi "Network error"
- Kiểm tra kết nối internet
- Đảm bảo project ID trong config đúng

## 📞 Hỗ trợ:

Nếu gặp lỗi, vui lòng:
1. Chụp ảnh lỗi
2. Copy nội dung lỗi
3. Kiểm tra lại các bước cấu hình

**Sau khi hoàn thành, dữ liệu sẽ được lưu thật trên Firebase và có thể truy cập tại:**  
https://console.firebase.google.com/u/0/project/banhoa-3f7cc/firestore/databases/-default-/data/~2FBanHoa
