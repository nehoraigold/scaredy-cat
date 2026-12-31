import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/components/logo/logo_expression.dart';
import 'package:scaredy_cat/ui/components/logo/scaredy_cat_logo.dart';

/// Finds every [ScaredyCatLogo] showing [expression], at [size] if given.
Finder findLogo(LogoExpression expression, {double? size}) =>
    find.byWidgetPredicate(
      (widget) =>
          widget is ScaredyCatLogo &&
          widget.expression == expression &&
          (size == null || widget.size == size),
      description: 'ScaredyCatLogo(${expression.name})',
    );
