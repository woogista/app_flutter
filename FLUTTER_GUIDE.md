# 🚀 Flutter 카카오맵 앱 설치 가이드

## 📦 생성된 파일 3개

### 1️⃣ pubspec.yaml
**위치:** 프로젝트 루트 (app_flutter/)
**역할:** 라이브러리 설정

### 2️⃣ main.dart  
**위치:** `lib/main.dart`
**역할:** 메인 앱 코드

### 3️⃣ AndroidManifest.xml
**위치:** `android/app/src/main/AndroidManifest.xml`
**역할:** Android 권한 및 카카오 앱 키

---

## 🔧 설치 방법

### 1️⃣ 파일 복사

```bash
# 프로젝트 폴더로 이동
cd C:\Users\jwyeo\StudioProjects\app_flutter

# 파일들 복사
# pubspec.yaml → 루트 (기존 파일 덮어쓰기)
# main.dart → lib/main.dart (기존 파일 덮어쓰기)
# AndroidManifest.xml → android/app/src/main/AndroidManifest.xml (기존 파일 덮어쓰기)
```

### 2️⃣ 카카오 네이티브 앱 키 입력

#### main.dart 수정:
```dart
AuthRepository.initialize(appKey: 'YOUR_KAKAO_APP_KEY');
//                                 ↑ 여기에 실제 키 입력!
```

#### AndroidManifest.xml 수정:
```xml
<meta-data
    android:name="com.kakao.sdk.AppKey"
    android:value="YOUR_KAKAO_APP_KEY"/>
<!--            ↑ 여기에 실제 키 입력! -->
```

### 3️⃣ 라이브러리 설치

```bash
flutter pub get
```

### 4️⃣ 실행!

```bash
# 에뮬레이터 or 실제 폰 연결 후
flutter run
```

또는 **VS Code에서 F5**

---

## 🎯 작동 방식

### 1️⃣ 앱 실행
- 카카오맵 표시
- 위치 권한 요청 → **허용**

### 2️⃣ 현재 위치 가져오기
- GPS로 내 위치 확인
- 지도 이동

### 3️⃣ 주변 음식점 검색
- Spring Boot API 호출
- `http://52.79.234.144:8080/api/restaurants/nearby`

### 4️⃣ 마커 표시
- 음식점마다 빨간 마커 표시

---

## 🔍 주요 기능

### ✅ 카카오맵 표시
```dart
KakaoMap(
  onMapCreated: (controller) {
    mapController = controller;
  },
)
```

### ✅ GPS 위치
```dart
Position position = await Geolocator.getCurrentPosition();
```

### ✅ API 호출
```dart
final response = await http.get(
  Uri.parse('http://52.79.234.144:8080/api/restaurants/nearby')
);
```

### ✅ 마커 표시
```dart
mapController.addMarker(
  markers: [Marker(...)],
);
```

---

## 📱 테스트 방법

### 1️⃣ 에뮬레이터
```bash
# 에뮬레이터 실행
flutter emulators --launch Pixel_7_API_34

# 앱 실행
flutter run
```

### 2️⃣ VS Code
```
1. 에뮬레이터 실행
2. VS Code에서 F5
3. 디바이스 선택
```

### 3️⃣ 실제 폰
```
1. USB 연결
2. 개발자 옵션 활성화
3. USB 디버깅 허용
4. flutter run
```

---

## ⚙️ 설정 변경

### AWS 서버 주소
`main.dart` 85번째 줄:
```dart
final url = Uri.parse(
  'http://52.79.234.144:8080/api/restaurants/nearby'
);
```

### 검색 반경
```dart
'?latitude=$currentLat&longitude=$currentLng&radius=1000'
//                                            ↑ 1000m (1km)
```

### 기본 위치
`main.dart` 66-67번째 줄:
```dart
double currentLat = 37.5665;  // 서울시청
double currentLng = 126.9780;
```

---

## 🐛 문제 해결

### 1️⃣ 카카오맵이 안 보여요
- 카카오 네이티브 앱 키 확인
- main.dart와 AndroidManifest.xml 둘 다 입력했는지

### 2️⃣ 음식점이 안 나와요
- AWS 서버 실행 중인지 확인
- 브라우저에서 API 테스트:
  ```
  http://52.79.234.144:8080/api/restaurants/nearby?latitude=37.5665&longitude=126.9780
  ```

### 3️⃣ 위치 권한이 안 나와요
- AndroidManifest.xml 권한 확인
- 에뮬레이터 설정 → 위치 허용

### 4️⃣ 빌드 에러
```bash
flutter clean
flutter pub get
flutter run
```

---

## 📋 파일 구조

```
app_flutter/
├── lib/
│   └── main.dart  ← 메인 코드
├── android/
│   └── app/
│       └── src/
│           └── main/
│               └── AndroidManifest.xml  ← 권한 설정
└── pubspec.yaml  ← 라이브러리
```

---

## 🎉 완성!

### Android:
```bash
flutter build apk
```

### iOS (Mac 필요):
```bash
flutter build ios
```

---

## 💡 참고

- 카카오맵 Flutter 플러그인: https://pub.dev/packages/kakao_map_plugin
- Geolocator: https://pub.dev/packages/geolocator
- HTTP: https://pub.dev/packages/http

---

**이제 Android + iOS 동시에 작동하는 앱이에요!** 🚀

문제 있으면 알려주세요! 😊
