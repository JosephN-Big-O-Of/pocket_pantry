import 'package:flutter/material.dart';
import 'rules.dart';

Color statusColor(ExpiryStatus s) {
  switch (s) {
    case ExpiryStatus.expired:
      return Colors.red;
    case ExpiryStatus.soon:
      return Colors.orange;
    case ExpiryStatus.ok:
      return Colors.green;
  }
}
