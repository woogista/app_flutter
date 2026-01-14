import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:kakao_map_plugin/kakao_map_plugin.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:http/http.dart' as http;

void main() {
  // ⚠️ 카카오맵 네이티브 앱 키 입력!
  AuthRepository.initialize(appKey: 'e238ddf5eaad1477cc976647385cb4de');
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '주변 음식점 찾기',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const MapScreen(),
    );
  }
}

// 🍽️ 음식점 데이터 모델
class Restaurant {
  final String name;
  final String category;
  final String address;
  final String telephone;
  final double latitude;
  final double longitude;
  final double distance;

  Restaurant({
    required this.name,
    required this.category,
    required this.address,
    required this.telephone,
    required this.latitude,
    required this.longitude,
    required this.distance,
  });

  factory Restaurant.fromJson(Map<String, dynamic> json) {
    return Restaurant(
      name: json['name'] ?? '',
      category: json['category'] ?? '',
      address: json['address'] ?? '',
      telephone: json['telephone'] ?? '',
      latitude: json['latitude'] ?? 0.0,
      longitude: json['longitude'] ?? 0.0,
      distance: json['distance'] ?? 0.0,
    );
  }
}

// 🗺️ 지도 화면
class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  late KakaoMapController mapController;
  List<Restaurant> restaurants = [];
  bool isLoading = false;
  
  // 현재 위치 (기본값: 서울시청)
  double currentLat = 37.5665;
  double currentLng = 126.9780;

  @override
  void initState() {
    super.initState();
    _checkPermissionAndGetLocation();
  }

  // 📍 위치 권한 확인 및 현재 위치 가져오기
  Future<void> _checkPermissionAndGetLocation() async {
    final status = await Permission.location.request();
    
    if (status.isGranted) {
      _getCurrentLocation();
    } else {
      _showSnackBar('위치 권한이 필요합니다');
    }
  }

  // 📍 현재 위치 가져오기
  Future<void> _getCurrentLocation() async {
    try {
      setState(() => isLoading = true);
      
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      
      currentLat = position.latitude;
      currentLng = position.longitude;
      
      // 🗺️ 지도 이동
      mapController.setCenter(LatLng(currentLat, currentLng));
      
      // 🍽️ 주변 음식점 검색
      await _searchNearbyRestaurants();
      
      setState(() => isLoading = false);
    } catch (e) {
      setState(() => isLoading = false);
      _showSnackBar('위치를 가져올 수 없습니다: $e');
    }
  }

  // 🍽️ 주변 음식점 검색 (Spring Boot API 호출)
  Future<void> _searchNearbyRestaurants() async {
    try {
      setState(() => isLoading = true);
      
      // ⚠️ AWS 서버 주소
      final url = Uri.parse(
        'http://52.79.234.144:8080/api/restaurants/nearby'
        '?latitude=$currentLat&longitude=$currentLng&radius=1000'
      );
      
      final response = await http.get(url);
      
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(utf8.decode(response.bodyBytes));
        
        setState(() {
          restaurants = data.map((json) => Restaurant.fromJson(json)).toList();
          isLoading = false;
        });
        
        // 🗺️ 마커 표시
        _showMarkersOnMap();
        
        _showSnackBar('${restaurants.length}개 음식점 발견!');
      } else {
        throw Exception('API 호출 실패: ${response.statusCode}');
      }
    } catch (e) {
      setState(() => isLoading = false);
      _showSnackBar('음식점 검색 실패: $e');
    }
  }

  // 🗺️ 마커 표시
  void _showMarkersOnMap() {
    // 기존 마커 제거
    mapController.clearMarker();
    
    // 각 음식점마다 마커 추가
    for (var restaurant in restaurants) {
      mapController.addMarker(
        markers: [
          Marker(
            markerId: restaurant.name,
            latLng: LatLng(restaurant.latitude, restaurant.longitude),
            markerImageSrc: 'https://t1.daumcdn.net/localimg/localimages/07/mapapidoc/marker_red.png',
          ),
        ],
      );
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('주변 음식점 찾기'),
      ),
      body: Stack(
        children: [
          // 🗺️ 카카오맵
          KakaoMap(
            onMapCreated: (controller) {
              mapController = controller;
              // 초기 위치로 이동
              mapController.setCenter(LatLng(currentLat, currentLng));
            },
            center: LatLng(currentLat, currentLng),
          ),
          
          // ⏳ 로딩 표시
          if (isLoading)
            const Center(
              child: CircularProgressIndicator(),
            ),
        ],
      ),
      
      // 📍 내 위치로 이동 버튼
      floatingActionButton: FloatingActionButton(
        onPressed: _getCurrentLocation,
        tooltip: '내 위치',
        child: const Icon(Icons.my_location),
      ),
    );
  }
}
