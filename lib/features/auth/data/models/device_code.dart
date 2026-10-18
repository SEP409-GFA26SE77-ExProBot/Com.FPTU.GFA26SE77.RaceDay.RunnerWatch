class DeviceCode {
  const DeviceCode({
    required this.deviceCode,
    required this.userCode,
    required this.verificationUrlComplete,
    required this.expiresIn,
    required this.interval,
  });

  factory DeviceCode.fromJson(Map<String, dynamic> json) {
    return DeviceCode(
      deviceCode: json['deviceCode'] as String,
      userCode: json['userCode'] as String,
      verificationUrlComplete: json['verificationUrlComplete'] as String,
      expiresIn: (json['expiresIn'] as num).toInt(),
      interval: (json['interval'] as num).toInt(),
    );
  }

  final String deviceCode;
  final String userCode;
  final String verificationUrlComplete;
  final int expiresIn;
  final int interval;
}
