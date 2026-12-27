@Tags(['slow'])
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../ui_harness.dart';
import 'entry_shoot.dart';

void main() => shootEntry('small', smallPhone, Brightness.light);
