import 'package:image/image.dart' as img;
import 'package:flutter/material.dart';

// 필터의 기본 인터페이스
abstract class CameraFilter {
  String get name;
  IconData get icon;
  
  // 이미지에 필터를 적용하는 메서드
  img.Image applyFilter(img.Image image);
  
  // ColorFilter를 반환하여 실시간 프리뷰에 적용
  ColorFilter? get colorFilter;
}

// 원본 필터 (필터 없음)
class NoFilter extends CameraFilter {
  @override
  String get name => '원본';
  
  @override
  IconData get icon => Icons.camera_alt;
  
  @override
  img.Image applyFilter(img.Image image) {
    return image;
  }
  
  @override
  ColorFilter? get colorFilter => null;
}

// 흑백 필터
class BlackAndWhiteFilter extends CameraFilter {
  @override
  String get name => '흑백';
  
  @override
  IconData get icon => Icons.monochrome_photos;
  
  @override
  img.Image applyFilter(img.Image image) {
    return img.grayscale(image);
  }
  
  @override
  ColorFilter? get colorFilter => const ColorFilter.matrix([
    0.2126, 0.7152, 0.0722, 0, 0,
    0.2126, 0.7152, 0.0722, 0, 0,
    0.2126, 0.7152, 0.0722, 0, 0,
    0, 0, 0, 1, 0,
  ]);
}

// 세피아 필터
class SepiaFilter extends CameraFilter {
  @override
  String get name => '세피아';
  
  @override
  IconData get icon => Icons.filter_vintage;
  
  @override
  img.Image applyFilter(img.Image image) {
    return img.sepia(image);
  }
  
  @override
  ColorFilter? get colorFilter => const ColorFilter.matrix([
    0.393, 0.769, 0.189, 0, 0,
    0.349, 0.686, 0.168, 0, 0,
    0.272, 0.534, 0.131, 0, 0,
    0, 0, 0, 1, 0,
  ]);
}

// 빈티지 필터
class VintageFilter extends CameraFilter {
  @override
  String get name => '빈티지';
  
  @override
  IconData get icon => Icons.filter;
  
  @override
  img.Image applyFilter(img.Image image) {
    // 빈티지 효과: 약간의 세피아 + 대비 조정
    var filtered = img.sepia(image, amount: 0.6);
    filtered = img.adjustColor(filtered, 
      contrast: 1.1, 
      brightness: 1.1,
      saturation: 0.8
    );
    return filtered;
  }
  
  @override
  ColorFilter? get colorFilter => const ColorFilter.matrix([
    0.6, 0.4, 0.2, 0, 0,
    0.2, 0.8, 0.2, 0, 0,
    0.1, 0.4, 0.6, 0, 20,
    0, 0, 0, 1, 0,
  ]);
}

// 쿨톤 필터
class CoolFilter extends CameraFilter {
  @override
  String get name => '쿨톤';
  
  @override
  IconData get icon => Icons.ac_unit;
  
  @override
  img.Image applyFilter(img.Image image) {
    return img.adjustColor(image, 
      hue: 0.1, 
      saturation: 1.2,
      brightness: 1.05
    );
  }
  
  @override
  ColorFilter? get colorFilter => const ColorFilter.matrix([
    0.8, 0.1, 0.2, 0, 0,
    0.1, 1.0, 0.1, 0, 0,
    0.2, 0.2, 1.2, 0, 0,
    0, 0, 0, 1, 0,
  ]);
}

// 웜톤 필터
class WarmFilter extends CameraFilter {
  @override
  String get name => '웜톤';
  
  @override
  IconData get icon => Icons.wb_sunny;
  
  @override
  img.Image applyFilter(img.Image image) {
    return img.adjustColor(image, 
      hue: -0.1, 
      saturation: 1.1,
      brightness: 1.1
    );
  }
  
  @override
  ColorFilter? get colorFilter => const ColorFilter.matrix([
    1.2, 0.1, 0.0, 0, 0,
    0.1, 1.1, 0.0, 0, 0,
    0.0, 0.1, 0.8, 0, 0,
    0, 0, 0, 1, 0,
  ]);
}

// 드라마틱 필터
class DramaticFilter extends CameraFilter {
  @override
  String get name => '드라마틱';
  
  @override
  IconData get icon => Icons.flash_on;
  
  @override
  img.Image applyFilter(img.Image image) {
    return img.adjustColor(image, 
      contrast: 1.4, 
      saturation: 1.3,
      brightness: 0.95
    );
  }
  
  @override
  ColorFilter? get colorFilter => const ColorFilter.matrix([
    1.4, 0.0, 0.0, 0, -20,
    0.0, 1.4, 0.0, 0, -20,
    0.0, 0.0, 1.4, 0, -20,
    0, 0, 0, 1, 0,
  ]);
}