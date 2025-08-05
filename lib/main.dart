import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:image/image.dart' as img;
import 'dart:io';
import 'filters/filter_manager.dart';

late List<CameraDescription> cameras;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  cameras = await availableCameras();
  runApp(const FilterCameraApp());
}

class FilterCameraApp extends StatelessWidget {
  const FilterCameraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '필터 카메라',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const CameraScreen(),
    );
  }
}

class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  CameraController? _controller;
  bool _isInitialized = false;
  bool _hasPermission = false;
  final FilterManager _filterManager = FilterManager();

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    try {
      await _requestPermissions();
      if (_hasPermission && cameras.isNotEmpty) {
        print('Initializing camera...');
        _controller = CameraController(
          cameras[0],
          ResolutionPreset.medium, // high에서 medium으로 변경
        );
        await _controller!.initialize();
        print('Camera initialized successfully');
        if (mounted) {
          setState(() {
            _isInitialized = true;
          });
        }
      } else {
        print('No permission or no cameras available');
      }
    } catch (e) {
      print('Camera initialization error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('카메라 초기화 실패: $e')),
        );
      }
    }
  }

  Future<void> _requestPermissions() async {
    try {
      // 현재 권한 상태 확인
      var cameraStatus = await Permission.camera.status;
      print('Initial camera permission: $cameraStatus');
      
      // 카메라 권한 요청
      if (!cameraStatus.isGranted) {
        cameraStatus = await Permission.camera.request();
        print('Camera permission after request: $cameraStatus');
      }
      
      // Android API 33 이상에서는 저장소 권한 방식이 변경됨
      var storagePermission = true; // 일단 저장소 권한은 무시
      
      if (await Permission.storage.isPermanentlyDenied ||
          await Permission.camera.isPermanentlyDenied) {
        print('Permission permanently denied');
        // 설정으로 안내
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('설정에서 카메라 권한을 허용해주세요'),
              duration: Duration(seconds: 3),
            ),
          );
        }
      }
      
      final hasRequiredPermissions = cameraStatus.isGranted;
      print('Has required permissions: $hasRequiredPermissions');
      
      if (mounted) {
        setState(() {
          _hasPermission = hasRequiredPermissions;
        });
      }
    } catch (e) {
      print('Permission error: $e');
      if (mounted) {
        setState(() {
          _hasPermission = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_hasPermission) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.camera_alt,
                color: Colors.white,
                size: 80,
              ),
              const SizedBox(height: 20),
              const Text(
                '카메라 권한이 필요합니다',
                style: TextStyle(color: Colors.white, fontSize: 18),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _initializeCamera,
                child: const Text('권한 요청'),
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: () async {
                  await openAppSettings();
                },
                child: const Text(
                  '설정에서 권한 허용하기',
                  style: TextStyle(color: Colors.white70),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (!_isInitialized) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // 카메라 프리뷰 - 화면 전체 채우기
          SizedBox.expand(
            child: ColorFiltered(
              colorFilter: _filterManager.currentFilter.colorFilter ?? 
                           const ColorFilter.mode(Colors.transparent, BlendMode.multiply),
              child: CameraPreview(_controller!),
            ),
          ),
          
          // 상단 바
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Container(
                height: 60,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.7),
                      Colors.transparent,
                    ],
                  ),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      onPressed: () {},
                      icon: const Icon(Icons.flash_off, color: Colors.white, size: 28),
                    ),
                    IconButton(
                      onPressed: _switchCamera,
                      icon: const Icon(Icons.flip_camera_ios, color: Colors.white, size: 28),
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          // 필터 선택 바
          Positioned(
            bottom: 120,
            left: 0,
            right: 0,
            child: SizedBox(
              height: 80,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _filterManager.filters.length,
                itemBuilder: (context, index) {
                  final filter = _filterManager.filters[index];
                  final isSelected = index == _filterManager.currentFilterIndex;
                  
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _filterManager.selectFilter(index);
                      });
                    },
                    child: Container(
                      width: 60,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        color: isSelected ? Colors.white : Colors.white.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(8),
                        border: isSelected ? Border.all(color: Colors.blue, width: 2) : null,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            filter.icon,
                            color: isSelected ? Colors.blue : Colors.black,
                            size: 24,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            filter.name,
                            style: TextStyle(
                              color: isSelected ? Colors.blue : Colors.black,
                              fontSize: 10,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          
          // 하단 컨트롤
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Container(
                height: 100,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.7),
                      Colors.transparent,
                    ],
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    IconButton(
                      onPressed: () {},
                      icon: const Icon(Icons.photo_library, 
                          color: Colors.white, size: 32),
                    ),
                    GestureDetector(
                      onTap: _takePicture,
                      child: Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 4),
                        ),
                        child: Container(
                          margin: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 60),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _switchCamera() async {
    final currentCamera = _controller!.description;
    final newCamera = cameras.firstWhere(
      (camera) => camera != currentCamera,
      orElse: () => cameras[0],
    );

    await _controller!.dispose();
    _controller = CameraController(newCamera, ResolutionPreset.high);
    await _controller!.initialize();
    setState(() {});
  }

  Future<void> _takePicture() async {
    if (!_controller!.value.isInitialized) return;
    
    try {
      // 원본 사진 촬영
      final imageFile = await _controller!.takePicture();
      
      // 현재 선택된 필터가 원본이 아닌 경우에만 필터 적용
      if (_filterManager.currentFilterIndex != 0) {
        // 이미지 파일을 읽어서 필터 적용
        final bytes = await File(imageFile.path).readAsBytes();
        final originalImage = img.decodeImage(bytes);
        
        if (originalImage != null) {
          // 필터 적용
          final filteredImage = _filterManager.currentFilter.applyFilter(originalImage);
          
          // 필터가 적용된 이미지를 같은 경로에 저장
          final filteredBytes = img.encodeJpg(filteredImage);
          await File(imageFile.path).writeAsBytes(filteredBytes);
        }
      }
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${_filterManager.currentFilter.name} 필터가 적용된 사진이 저장되었습니다!',
            ),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('사진 촬영에 실패했습니다: $e')),
        );
      }
    }
  }
}
