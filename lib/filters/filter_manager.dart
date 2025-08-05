import 'camera_filter.dart';

class FilterManager {
  static final FilterManager _instance = FilterManager._internal();
  factory FilterManager() => _instance;
  FilterManager._internal();

  // 사용 가능한 모든 필터들
  final List<CameraFilter> _filters = [
    NoFilter(),
    BlackAndWhiteFilter(),
    SepiaFilter(),
    VintageFilter(),
    CoolFilter(),
    WarmFilter(),
    DramaticFilter(),
  ];

  // 현재 선택된 필터 인덱스
  int _currentFilterIndex = 0;

  // 모든 필터 목록 반환
  List<CameraFilter> get filters => _filters;

  // 현재 필터 반환
  CameraFilter get currentFilter => _filters[_currentFilterIndex];

  // 현재 필터 인덱스 반환
  int get currentFilterIndex => _currentFilterIndex;

  // 필터 선택
  void selectFilter(int index) {
    if (index >= 0 && index < _filters.length) {
      _currentFilterIndex = index;
    }
  }

  // 다음 필터로 이동
  void nextFilter() {
    _currentFilterIndex = (_currentFilterIndex + 1) % _filters.length;
  }

  // 이전 필터로 이동
  void previousFilter() {
    _currentFilterIndex = (_currentFilterIndex - 1 + _filters.length) % _filters.length;
  }
}