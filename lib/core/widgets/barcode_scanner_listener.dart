import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class BarcodeScannerListener extends StatefulWidget {
  final Widget child;
  final ValueChanged<String> onBarcodeScanned;
  final Duration bufferDuration;

  const BarcodeScannerListener({
    super.key,
    required this.child,
    required this.onBarcodeScanned,
    this.bufferDuration = const Duration(milliseconds: 100),
  });

  @override
  State<BarcodeScannerListener> createState() => _BarcodeScannerListenerState();
}

class _BarcodeScannerListenerState extends State<BarcodeScannerListener> {
  final StringBuffer _buffer = StringBuffer();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_handleKeyEvent);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_handleKeyEvent);
    _timer?.cancel();
    super.dispose();
  }

  bool _handleKeyEvent(KeyEvent event) {
    if (event is KeyDownEvent) {
      final LogicalKeyboardKey key = event.logicalKey;

      if (key == LogicalKeyboardKey.enter || key == LogicalKeyboardKey.numpadEnter) {
        if (_buffer.isNotEmpty) {
          final barcode = _buffer.toString().trim();
          _buffer.clear();
          _timer?.cancel();
          if (barcode.isNotEmpty) {
            widget.onBarcodeScanned(barcode);
            return true;
          }
        }
      } else if (event.character != null && event.character!.isNotEmpty) {
        _buffer.write(event.character);
        _resetTimer();
      }
    }
    return false;
  }

  void _resetTimer() {
    _timer?.cancel();
    _timer = Timer(widget.bufferDuration, () {
      _buffer.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
