import 'package:flutter/services.dart';
import 'models.dart';

class NativeStorage {
  static const MethodChannel _channel = MethodChannel('com.doinikhisab/native');

  static Future<AppData> load() async {
    try {
      final raw = await _channel.invokeMethod<String>('loadData');
      if (raw == null || raw.trim().isEmpty) {
        return AppData.initial();
      }
      return AppData.fromJsonString(raw);
    } on MissingPluginException {
      return AppData.initial();
    } catch (_) {
      return AppData.initial();
    }
  }

  static Future<bool> save(AppData data) async {
    try {
      final res = await _channel.invokeMethod<bool>(
        'saveData',
        {'json': data.toJsonString()},
      );
      return res ?? false;
    } on MissingPluginException {
      return false;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> shareText(String text, String subject) async {
    try {
      final res = await _channel.invokeMethod<bool>(
        'shareText',
        {'text': text, 'subject': subject},
      );
      return res ?? false;
    } on MissingPluginException {
      await Clipboard.setData(ClipboardData(text: text));
      return false;
    } catch (_) {
      await Clipboard.setData(ClipboardData(text: text));
      return false;
    }
  }
}
