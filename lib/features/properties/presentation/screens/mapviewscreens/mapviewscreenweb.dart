import 'dart:ui_web' as ui;
import 'dart:html' as html;

import 'package:flutter/material.dart';

class MapViewScreen extends StatefulWidget {
  final String propertyTitle;
  final String propertyLocation;
  final double? latitude;
  final double? longitude;

  const MapViewScreen({
    super.key,
    required this.propertyTitle,
    required this.propertyLocation,
    this.latitude,
    this.longitude,
  });

  @override
  State<MapViewScreen> createState() => _MapViewScreenState();
}

class _MapViewScreenState extends State<MapViewScreen> {
  late final String _viewId;

  double get _lat => widget.latitude ?? 32.5838;
  double get _lng => widget.longitude ?? 71.5431;

  @override
  void initState() {
    super.initState();
    _viewId = 'leaflet-map-${DateTime.now().millisecondsSinceEpoch}';

    ui.platformViewRegistry.registerViewFactory(
      _viewId,
      (int viewId) {
        final safeTitle = widget.propertyTitle
            .replaceAll("'", "\\'")
            .replaceAll('"', '&quot;');
        final safeLocation = widget.propertyLocation
            .replaceAll("'", "\\'")
            .replaceAll('"', '&quot;');

        final iframe = html.IFrameElement()
          ..style.border = 'none'
          ..style.width = '100%'
          ..style.height = '100%'
          ..allowFullscreen = true
          ..setAttribute('srcdoc', '''
<!DOCTYPE html>
<html>
<head>
  <meta charset="utf-8"/>
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <link rel="stylesheet" href="https://unpkg.com/leaflet@1.9.4/dist/leaflet.css" crossorigin=""/>
  <style>
    * { margin: 0; padding: 0; box-sizing: border-box; }
    html, body, #map { width: 100%; height: 100%; }
  </style>
</head>
<body>
  <div id="map"></div>
  <script src="https://unpkg.com/leaflet@1.9.4/dist/leaflet.js" crossorigin=""></script>
  <script>
    var map = L.map("map").setView([$_lat, $_lng], 15);
    L.tileLayer("https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png", {
      maxZoom: 19,
      attribution: "© OpenStreetMap contributors"
    }).addTo(map);
    var marker = L.marker([$_lat, $_lng]).addTo(map);
    marker.bindPopup("<b>$safeTitle</b><br/>$safeLocation").openPopup();
  </script>
</body>
</html>
''');
        return iframe;
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          Positioned.fill(child: HtmlElementView(viewType: _viewId)),
          _backButton(context),
          _bottomCard(),
        ],
      ),
    );
  }

  Widget _backButton(BuildContext context) => Positioned(
        top: MediaQuery.of(context).padding.top + 10,
        left: 16,
        child: Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                  color: Colors.black12, blurRadius: 6, offset: Offset(0, 2)),
            ],
          ),
          child: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black87),
            onPressed: () => Navigator.pop(context),
          ),
        ),
      );

  Widget _bottomCard() => Positioned(
        bottom: 0,
        left: 0,
        right: 0,
        child: Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 20,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child:
                    const Icon(Icons.location_on, color: Colors.blue, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      widget.propertyTitle,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 15),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.propertyLocation,
                      style: const TextStyle(color: Colors.grey, fontSize: 13),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (widget.latitude != null &&
                        widget.longitude != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        '${widget.latitude!.toStringAsFixed(4)}, '
                        '${widget.longitude!.toStringAsFixed(4)}',
                        style:
                            const TextStyle(color: Colors.blue, fontSize: 11),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      );
}
