import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/exercise_page_scaffold.dart';
import '../../../../services/device_location_service.dart';
import '../../../../services/weather_api_service.dart';
import '../models/weather_data.dart';
import '../models/weather_location.dart';
import '../widgets/weather_content.dart';
import '../widgets/weather_search_bar.dart';
import '../widgets/weather_status_view.dart';

class WeatherPage extends StatefulWidget {
  const WeatherPage({this.weatherService, this.locationService, super.key});

  final WeatherApiService? weatherService;
  final DeviceLocationService? locationService;

  @override
  State<WeatherPage> createState() => _WeatherPageState();
}

class _WeatherPageState extends State<WeatherPage> {
  static const _searchDebounceDuration = Duration(milliseconds: 350);
  static const _quickLocations = <WeatherLocation>[
    WeatherLocation(
      name: 'Phnom Penh',
      latitude: 11.5564,
      longitude: 104.9282,
      country: 'Cambodia',
      countryCode: 'KH',
    ),
    WeatherLocation(
      name: 'Siem Reap',
      latitude: 13.3633,
      longitude: 103.8564,
      country: 'Cambodia',
      countryCode: 'KH',
    ),
    WeatherLocation(
      name: 'Sihanoukville',
      latitude: 10.6275,
      longitude: 103.5221,
      country: 'Cambodia',
      countryCode: 'KH',
    ),
    WeatherLocation(
      name: 'Battambang',
      latitude: 13.0957,
      longitude: 103.2022,
      country: 'Cambodia',
      countryCode: 'KH',
    ),
    WeatherLocation(
      name: 'Bangkok',
      latitude: 13.7563,
      longitude: 100.5018,
      country: 'Thailand',
      countryCode: 'TH',
    ),
    WeatherLocation(
      name: 'Singapore',
      latitude: 1.3521,
      longitude: 103.8198,
      country: 'Singapore',
      countryCode: 'SG',
    ),
    WeatherLocation(
      name: 'Seoul',
      latitude: 37.5665,
      longitude: 126.9780,
      country: 'South Korea',
      countryCode: 'KR',
    ),
    WeatherLocation(
      name: 'Sydney',
      latitude: -33.8688,
      longitude: 151.2093,
      country: 'Australia',
      countryCode: 'AU',
    ),
    WeatherLocation(
      name: 'San Francisco',
      latitude: 37.7749,
      longitude: -122.4194,
      country: 'United States',
      countryCode: 'US',
    ),
    WeatherLocation(
      name: 'Tokyo',
      latitude: 35.6762,
      longitude: 139.6503,
      country: 'Japan',
      countryCode: 'JP',
    ),
    WeatherLocation(
      name: 'Paris',
      latitude: 48.8566,
      longitude: 2.3522,
      country: 'France',
      countryCode: 'FR',
    ),
    WeatherLocation(
      name: 'London',
      latitude: 51.5074,
      longitude: -0.1278,
      country: 'United Kingdom',
      countryCode: 'GB',
    ),
    WeatherLocation(
      name: 'New York',
      latitude: 40.7128,
      longitude: -74.0060,
      country: 'United States',
      countryCode: 'US',
    ),
  ];

  late final WeatherApiService _weatherService;
  late final DeviceLocationService _locationService;
  late Future<WeatherData> _weatherFuture;
  final TextEditingController _searchController = TextEditingController();
  WeatherLocation? _selectedLocation;
  List<WeatherLocation> _searchResults = const [];
  String? _searchError;
  bool _isSearching = false;
  int _searchRequestId = 0;
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    _weatherService = widget.weatherService ?? Get.find<WeatherApiService>();
    _locationService =
        widget.locationService ?? Get.find<DeviceLocationService>();
    _weatherFuture = _loadCurrentLocationWeather();
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<WeatherData> _loadCurrentLocationWeather() async {
    final location = await _locationService.getCurrentLocation();
    final locationNameFuture = _locationService.resolveLocationName(location);
    final weatherFuture = _weatherService.fetchCurrentWeather(
      latitude: location.latitude,
      longitude: location.longitude,
      locationName: 'Current location',
    );
    final weather = await weatherFuture;
    final locationName = await locationNameFuture;
    return weather.copyWith(locationName: locationName);
  }

  Future<WeatherData> _loadLocationWeather(WeatherLocation location) {
    return _weatherService.fetchCurrentWeather(
      latitude: location.latitude,
      longitude: location.longitude,
      locationName: location.weatherLabel,
    );
  }

  Future<void> _refresh() async {
    final selectedLocation = _selectedLocation;
    final nextRequest = selectedLocation == null
        ? _loadCurrentLocationWeather()
        : _loadLocationWeather(selectedLocation);
    setState(() {
      _weatherFuture = nextRequest;
      _searchResults = const [];
      _searchError = null;
    });
    try {
      await nextRequest;
    } on Exception {
      // The FutureBuilder presents the request error in the page body.
    }
  }

  List<WeatherLocation> _quickMatches(String query) {
    final normalizedQuery = query.trim().toLowerCase();
    if (normalizedQuery.isEmpty) {
      return const [];
    }
    return _quickLocations
        .where(
          (location) => location.name.toLowerCase().startsWith(normalizedQuery),
        )
        .take(5)
        .toList();
  }

  List<WeatherLocation> _mergeLocations(
    String query,
    List<WeatherLocation> remoteResults,
  ) {
    final normalizedQuery = query.toLowerCase();
    final merged = <WeatherLocation>[];
    final seen = <String>{};

    void addLocation(WeatherLocation location) {
      final key = location.weatherLabel.toLowerCase();
      if (seen.add(key)) {
        merged.add(location);
      }
    }

    for (final location in _quickMatches(query)) {
      addLocation(location);
    }
    for (final location in remoteResults.where(
      (location) => location.name.toLowerCase().startsWith(normalizedQuery),
    )) {
      addLocation(location);
    }
    for (final location in remoteResults) {
      addLocation(location);
    }
    return merged.take(5).toList();
  }

  void _onSearchChanged(String query) {
    _searchDebounce?.cancel();
    final requestId = ++_searchRequestId;
    final normalizedQuery = query.trim();
    final quickMatches = _quickMatches(normalizedQuery);

    setState(() {
      _isSearching = false;
      _searchResults = quickMatches;
      _searchError = null;
    });

    if (normalizedQuery.length < 2) {
      return;
    }

    _searchDebounce = Timer(_searchDebounceDuration, () {
      if (!mounted || requestId != _searchRequestId) {
        return;
      }
      _searchLocations(normalizedQuery);
    });
  }

  Future<void> _searchLocations(String query) async {
    _searchDebounce?.cancel();
    final normalizedQuery = query.trim();
    if (normalizedQuery.length < 2) {
      final quickMatches = _quickMatches(normalizedQuery);
      setState(() {
        _searchResults = quickMatches;
        _searchError = quickMatches.isEmpty
            ? 'Type one more character for global results.'
            : null;
      });
      return;
    }

    final requestId = ++_searchRequestId;
    setState(() {
      _isSearching = true;
      _searchResults = _quickMatches(normalizedQuery);
      _searchError = null;
    });

    try {
      final results = await _weatherService.searchLocations(normalizedQuery);
      if (!mounted || requestId != _searchRequestId) {
        return;
      }
      final mergedResults = _mergeLocations(normalizedQuery, results);
      setState(() {
        _isSearching = false;
        _searchResults = mergedResults;
        _searchError = mergedResults.isEmpty
            ? 'No locations found for “$normalizedQuery”.'
            : null;
      });
    } on WeatherApiException catch (error) {
      if (!mounted || requestId != _searchRequestId) {
        return;
      }
      setState(() {
        _isSearching = false;
        _searchResults = const [];
        _searchError = error.message;
      });
    }
  }

  void _selectLocation(WeatherLocation location) {
    _searchDebounce?.cancel();
    _searchRequestId++;
    _searchController.text = location.name;
    FocusScope.of(context).unfocus();
    final nextRequest = _loadLocationWeather(location);
    setState(() {
      _selectedLocation = location;
      _searchResults = const [];
      _searchError = null;
      _isSearching = false;
      _weatherFuture = nextRequest;
    });
  }

  void _clearSearch() {
    _searchDebounce?.cancel();
    _searchRequestId++;
    _searchController.clear();
    setState(() {
      _searchResults = const [];
      _searchError = null;
      _isSearching = false;
    });
  }

  void _useCurrentLocation() {
    _searchDebounce?.cancel();
    _searchRequestId++;
    _searchController.clear();
    FocusScope.of(context).unfocus();
    final nextRequest = _loadCurrentLocationWeather();
    setState(() {
      _selectedLocation = null;
      _searchResults = const [];
      _searchError = null;
      _isSearching = false;
      _weatherFuture = nextRequest;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ExercisePageScaffold(
      title: 'Weather App',
      actions: [
        IconButton(
          tooltip: 'Refresh weather',
          onPressed: _refresh,
          icon: const Icon(Icons.refresh_rounded),
        ),
      ],
      body: LayoutBuilder(
        builder: (context, constraints) {
          final contentWidth = math.min(constraints.maxWidth, 680.0);

          return Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: contentWidth,
              height: constraints.maxHeight,
              child: Column(
                children: [
                  WeatherSearchBar(
                    controller: _searchController,
                    isSearching: _isSearching,
                    results: _searchResults,
                    errorMessage: _searchError,
                    onChanged: _onSearchChanged,
                    onSearch: _searchLocations,
                    onClear: _clearSearch,
                    onUseCurrentLocation: _useCurrentLocation,
                    onLocationSelected: _selectLocation,
                  ),
                  const SizedBox(height: AppSpacing.medium),
                  Expanded(
                    child: FutureBuilder<WeatherData>(
                      future: _weatherFuture,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const WeatherStatusView.loading();
                        }
                        if (snapshot.hasError || !snapshot.hasData) {
                          final message =
                              snapshot.error?.toString() ??
                              'No weather data was returned. Please try again.';
                          return WeatherStatusView.error(
                            message: message,
                            onRetry: _refresh,
                          );
                        }
                        return WeatherContent(
                          weather: snapshot.data!,
                          onRefresh: _refresh,
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
