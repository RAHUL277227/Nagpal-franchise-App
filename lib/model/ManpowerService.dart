class ManpowerService {
  final int serviceId;
  final String serviceName;
  final String serviceDescription;
  final String servicePrice;
  final String serviceDeliveryTime;

  ManpowerService({
    required this.serviceId,
    required this.serviceName,
    required this.serviceDescription,
    required this.servicePrice,
    required this.serviceDeliveryTime,
  });

  factory ManpowerService.fromJson(Map<String, dynamic> json) {
    return ManpowerService(
      serviceId: int.parse(json["service_id"].toString()),
      serviceName: json["service_name"] ?? "",
      serviceDescription: json["service_description"] ?? "",
      servicePrice: json["service_price"] ?? "",
      serviceDeliveryTime: json["service_delivery_time"] ?? "",
    );
  }
}
