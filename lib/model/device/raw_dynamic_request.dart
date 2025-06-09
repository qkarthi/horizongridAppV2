class RawDynamic {
  Map<String, dynamic> data;

  RawDynamic({required this.data});

  factory RawDynamic.fromJson(Map<String, dynamic> json) {
    return RawDynamic(data: json);
  }

  Map<String, dynamic> toJson() {
    return data;
  }

  // Optional: Getter for accessing fields like a map
  dynamic operator [](String key) => data[key];

  void operator []=(String key, dynamic value) => data[key] = value;
}
