/// Reports connectivity state for the few things that legitimately need
/// it (audio download, an eventual optional sync) — NOT for core
/// religious content, which must work fully offline per the product
/// spec and must never gate its availability on this service.
abstract interface class ConnectivityService {
  Stream<bool> get isOnline;
}
