/// Cents are not enough: one question costs less than one.
String inDollars(double dollars) =>
    'US\$ ${dollars.toStringAsFixed(4).replaceFirst('.', ',')}';
