enum RequestStatus {
  idle,
  loading,
  success,
  failure;

  bool get isLoading => this == RequestStatus.loading;
}
