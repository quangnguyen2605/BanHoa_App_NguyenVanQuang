# 🔥 LẤY THÔNG TIN FIREBASE CONFIG

## Bước 1: Truy cập Firebase Console

Mở trình duyệt và truy cập:  
**https://console.firebase.google.com/u/0/project/banhoa-3f7cc**

## Bước 2: Lấy Firebase Configuration

1. **Đăng nhập** vào tài khoản Google của bạn
2. Trong project "banhoa-3f7cc", tìm **Project Settings** (biểu tượng bánh răng cưa ⚙️)
3. Chọn tab **General**
4. Cuộn xuống phần **Your apps**
5. Nếu chưa có app Web:
   - Nhấn **Add app** → **Web** (`</>`)
   - Nhập tên: "BanHoa Web"
   - Nhấn **Register app**
6. **Copy** toàn bộ đoạn mã trong mục **Firebase SDK snippet**

## Bước 3: Dán thông tin vào đây

Copy và dán đoạn mã `firebaseConfig` vào bên dưới:

```
// PASTE FIREBASE CONFIG HERE:
const firebaseConfig = {
  apiKey: "PASTE_YOUR_API_KEY_HERE",
  authDomain: "banhoa-3f7cc.firebaseapp.com",
  projectId: "banhoa-3f7cc",
  storageBucket: "banhoa-3f7cc.appspot.com", 
  messagingSenderId: "PASTE_YOUR_SENDER_ID_HERE",
  appId: "PASTE_YOUR_APP_ID_HERE"
};
```

## Bước 4: Gửi thông tin cho tôi

Sau khi có thông tin, hãy:
1. Copy 3 giá trị chính:
   - `apiKey: "..."` 
   - `messagingSenderId: "..."`
   - `appId: "..."`
2. Gửi cho tôi để cập nhật vào code

## 📸 Ví dụ format cần copy:

```
apiKey: "AIzaSyAbc123XYZ456def789ghi012jkl345mno"
messagingSenderId: "123456789012" 
appId: "1:123456789012:web:abc123def456ghi789"
```

## 🚨 Lưu ý quan trọng:

- **Không chia sẻ** thông tin config với người khác
- Đây là thông tin **nhạy cảm** của project
- Chỉ cần 3 giá trị trên là đủ để cấu hình

Sau khi bạn cung cấp thông tin, tôi sẽ:
1. Cập nhật file `web/index.html`
2. Kích hoạt Firebase trong code  
3. Test kết nối
4. Xác nhận dữ liệu lưu được lên Firestore

**Hãy lấy thông tin và gửi cho tôi nhé!** 🚀
