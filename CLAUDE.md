# CLAUDE.md

이 파일은 Claude Code (claude.ai/code)가 이 저장소에서 코드 작업을 할 때 가이드를 제공합니다.

## 프로젝트 개요

필터 카메라 앱을 개발하는 Flutter 애플리케이션(`flutter_application_1`)입니다. 실시간 카메라 프리뷰, 다양한 이미지 필터, 사진 촬영 및 갤러리 기능을 제공합니다.

### 필터 카메라 앱 개발 계획

#### 핵심 기능
1. **실시간 카메라 프리뷰** - 카메라 화면 표시
2. **필터 적용** - 다양한 이미지 필터 (세피아, 흑백, 빈티지 등)
3. **사진 촬영** - 필터가 적용된 사진 저장
4. **갤러리** - 촬영한 사진 보기/관리

#### 필요한 패키지
- `camera: ^0.10.5+9` - 카메라 제어
- `image: ^4.1.7` - 이미지 처리 및 필터
- `photofilters: ^3.0.3` - 다양한 필터 효과
- `image_gallery_saver: ^2.0.3` - 갤러리에 저장
- `permission_handler: ^11.3.1` - 카메라/저장소 권한
- `path_provider: ^2.1.2` - 파일 경로 관리
- `provider: ^6.1.2` - 상태 관리

#### 개발 단계
1. **1단계: 기본 설정 (1-2일)** - 패키지 설치, 권한 설정, 기본 카메라 프리뷰
2. **2단계: 카메라 기능 (2-3일)** - 카메라 초기화, 전환, 촬영 기능
3. **3단계: 필터 시스템 (3-4일)** - 필터 구현, 실시간 적용
4. **4단계: UI 완성 (2-3일)** - 필터 선택 UI, 갤러리 화면
5. **5단계: 최적화 (1-2일)** - 성능 최적화, 버그 수정

## 개발 명령어

### 필수 Flutter 명령어
- `flutter run` - 디버그 모드로 앱 실행 (핫 리로드 지원)
- `flutter run --release` - 릴리스 모드로 앱 실행
- `flutter test` - 모든 테스트 실행
- `flutter analyze` - 정적 분석 및 린트 검사 실행
- `flutter pub get` - 의존성 설치/업데이트
- `flutter pub upgrade` - 의존성을 최신 버전으로 업그레이드
- `flutter clean` - 빌드 결과물 정리

### 플랫폼별 실행
- `flutter run -d chrome` - Chrome에서 실행 (웹)
- `flutter run -d ios` - iOS 시뮬레이터에서 실행
- `flutter run -d android` - Android 에뮬레이터에서 실행
- `flutter run -d macos` - macOS에서 실행
- `flutter run -d windows` - Windows에서 실행
- `flutter run -d linux` - Linux에서 실행

### 테스트
- `flutter test test/widget_test.dart` - 특정 테스트 파일 실행
- `flutter test --coverage` - 커버리지와 함께 테스트 실행

## 프로젝트 구조

- `lib/main.dart` - MyApp(루트 위젯)과 MyHomePage(카운터 데모)를 포함하는 진입점
- `test/widget_test.dart` - 카운터 기능에 대한 위젯 테스트
- `pubspec.yaml` - 의존성 및 프로젝트 설정
- `analysis_options.yaml` - flutter_lints를 사용한 Dart 분석기 설정

## 아키텍처

**주요 컴포넌트:**
- `MyApp` - 테마와 함께 MaterialApp을 설정하는 루트 StatelessWidget
- `MyHomePage` - setState 패턴으로 카운터 기능을 보여주는 StatefulWidget
- `colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple)`를 사용한 Material Design 적용

**의존성:**
- 코어: Flutter SDK (Dart ^3.8.1)
- UI: iOS 스타일 아이콘을 위한 cupertino_icons
- 테스트: 코드 품질을 위한 flutter_test, flutter_lints

**멀티플랫폼 지원:**
프로젝트는 적절한 네이티브 코드 브릿지와 매니페스트를 포함하여 Android, iOS, Web, Windows, macOS, Linux에 대한 플랫폼 설정을 포함합니다.