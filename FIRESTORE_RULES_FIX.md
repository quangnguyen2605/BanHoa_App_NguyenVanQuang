# 🔥 FIRESTORE RULES - CẦN SỬA GÌ?

## 📋 **Rules hiện tại của bạn:**
```javascript
rules_version = '2';

service cloud.firestore {
  match /databases/{database}/documents {
    match /{document=**} {
      allow read, write: if request.time < timestamp.date(2026, 4, 5);
    }
  }
}
```

## ⚠️ **Vấn đề:**
- **Hạn chế thời gian:** Chỉ hoạt động đến **05/04/2026**
- **Sau ngày 05/04/2026:** Mọi request sẽ bị từ chối
- **Nguyên nhân:** Firebase tự động tạo rules có thời hạn cho security

## ✅ **CÁCH SỬA:**

### Option 1: Cho phép truy cập vĩnh viễn (Dễ nhất)
```javascript
rules_version = '2';

service cloud.firestore {
  match /databases/{database}/documents {
    match /{document=**} {
      allow read, write: if true;
    }
  }
}
```

### Option 2: Cho phép truy cập có giới hạn thời gian dài hơn
```javascript
rules_version = '2';

service cloud.firestore {
  match /databases/{database}/documents {
    match /{document=**} {
      allow read, write: if request.time < timestamp.date(2027, 12, 31);
    }
  }
}
```

### Option 3: Chỉ cho phép đọc (Public read, Private write)
```javascript
rules_version = '2';

service cloud.firestore {
  match /databases/{database}/documents {
    match /{document=**} {
      allow read: if true;
      allow write: if false;
    }
  }
}
```

## 🚨 **Lưu ý quan trọng:**

### ⚠️ **Security Warning:**
- **Option 1** (`if true`) cho phép **BẤT KỲ AI** đọc/ghi/xóa dữ liệu
- Chỉ dùng cho **development/testing**
- Không dùng cho **production**

### 🔒 **Production Rules (Khuyên dùng):**
```javascript
rules_version = '2';

service cloud.firestore {
  match /databases/{database}/documents {
    match /BanHoa/{document} {
      allow read: if true;
      allow write: if request.auth != null;
    }
  }
}
```

## 📝 **Các bước thực hiện:**

1. **Vào Firebase Console:** https://console.firebase.google.com/u/0/project/banhoa-3f7cc
2. **Firestore Database** → **Rules**
3. **Thay thế** nội dung rules bằng Option bạn chọn
4. **Nhấn Publish**

## 🎯 **Khuyên dùng cho bạn:**

**Để test nhanh:** Dùng **Option 1**
**Để an toàn hơn:** Dùng **Option 2** (hết hạn 2027)
**Để production:** Dùng **Production Rules**

**Bạn muốn dùng Option nào?** Tôi sẽ giúp cập nhật!
