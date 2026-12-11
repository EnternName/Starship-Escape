{{flutter_js}}
{{flutter_build_config}}

// No service worker: Flutter's is deprecated and only unregisters itself,
// so registering it costs an extra request on every visit.
_flutter.loader.load();
