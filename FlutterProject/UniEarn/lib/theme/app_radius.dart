import 'package:flutter/material.dart';

/// Border radius tokens. Default = 12.
class Rad {
  Rad._();

  static const double r4 = 4;
  static const double r8 = 8;
  static const double r12 = 12;
  static const double r16 = 16;
  static const double r24 = 24;
  static const double pill = 9999;

  static const BorderRadius br4 = BorderRadius.all(Radius.circular(r4));
  static const BorderRadius br8 = BorderRadius.all(Radius.circular(r8));
  static const BorderRadius br12 = BorderRadius.all(Radius.circular(r12));
  static const BorderRadius br16 = BorderRadius.all(Radius.circular(r16));
  static const BorderRadius br24 = BorderRadius.all(Radius.circular(r24));
  static const BorderRadius brPill = BorderRadius.all(Radius.circular(pill));
}
