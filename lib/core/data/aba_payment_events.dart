import 'aba_payment_events_stub.dart'
    if (dart.library.html) 'aba_payment_events_web.dart'
    as platform;

Stream<Map<String, dynamic>> listenForAbaPaymentEvents(String url) =>
    platform.listenForAbaPaymentEvents(url);
