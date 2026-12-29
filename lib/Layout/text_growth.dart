import 'package:flutter/widgets.dart';

/// How much larger than usual the reader's text is. Room for text grows by it: [TextScaler.scale] is made for font
/// sizes, and Android hardly enlarges large ones.
double textGrowth(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(14) / 14;
