@Tags(['slow'])
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../ui_harness.dart';
import 'shoot.dart';

void main() => shootAll('small', smallPhone, Brightness.light);
