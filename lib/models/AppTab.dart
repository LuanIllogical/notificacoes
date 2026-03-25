import 'package:flutter/material.dart';

class AppTab {
  final String title;
  final IconData icon;

  AppTab({required this.title, required this.icon});

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'icon': icon.codePoint,
    };
  }

  factory AppTab.fromJson(Map<String, dynamic> json) {
    return AppTab(
      title: json['title'],
      icon: IconData(json['icon'], fontFamily: 'MaterialIcons'),
    );
  }
}
