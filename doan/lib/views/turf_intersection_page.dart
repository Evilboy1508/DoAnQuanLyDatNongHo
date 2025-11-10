import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'dart:convert';

class TurfIntersectionPage extends StatefulWidget {
  final Map<String, dynamic> userPolygonGeoJSON;
  final Map<String, dynamic> forestPolygonGeoJSON;

  const TurfIntersectionPage({
    super.key,
    required this.userPolygonGeoJSON,
    required this.forestPolygonGeoJSON,
  });

  @override
  State<TurfIntersectionPage> createState() => _TurfIntersectionPageState();
}

class _TurfIntersectionPageState extends State<TurfIntersectionPage> {
  late final WebViewController _controller;

  @override
  void initState() {
    super.initState();

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..addJavaScriptChannel(
        'onResult',
        onMessageReceived: (msg) {
          final result = jsonDecode(msg.message);
          Navigator.pop(context, result);
        },
      )
      ..loadFlutterAsset('assets/turf_intersection.html')
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (_) => _sendPolygonsToJs(),
        ),
      );
  }

  void _sendPolygonsToJs() {
    final data = {
      'userPolygon': widget.userPolygonGeoJSON['geometry']['coordinates'][0],
      'forestPolygon': widget.forestPolygonGeoJSON['geometry']['coordinates'][0],
    };

    final jsonData = jsonEncode(data);
    final js = 'window.postMessage($jsonData)';
    _controller.runJavaScript(js);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tính giao cắt với Turf.js')),
      body: WebViewWidget(controller: _controller),
    );
  }
}
