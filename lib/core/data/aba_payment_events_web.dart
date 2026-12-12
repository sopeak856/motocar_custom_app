import 'dart:async';
import 'dart:convert';
import 'dart:html' as html;

Stream<Map<String, dynamic>> listenForAbaPaymentEvents(String url) {
  late html.EventSource source;
  late StreamController<Map<String, dynamic>> controller;
  StreamSubscription<html.Event>? statusSubscription;
  StreamSubscription<html.Event>? messageSubscription;

  void handleEvent(html.Event event) {
    if (event is! html.MessageEvent || event.data is! String) return;
    try {
      final decoded = jsonDecode(event.data as String);
      if (decoded is Map<String, dynamic>) controller.add(decoded);
    } on FormatException {
      // Ignore keep-alive/non-JSON frames and use status polling as fallback.
    }
  }

  controller = StreamController<Map<String, dynamic>>(
    onListen: () {
      source = html.EventSource(url);
      statusSubscription = source.on['status'].listen(handleEvent);
      messageSubscription = source.onMessage.listen(handleEvent);
    },
    onCancel: () {
      statusSubscription?.cancel();
      messageSubscription?.cancel();
      source.close();
    },
  );
  return controller.stream;
}
