import 'package:flutter_test/flutter_test.dart';
import 'package:module2/models/cart.dart';

void main() {
  group('Cart', () {
    test('starts empty', () {
      expect(Cart().count, 0);
    });

    test('adds one item by default', () {
      final cart = Cart()..add('book');

      expect(cart.count, 1);
    });

    test('accumulates quantities for the same item', () {
      final cart = Cart()
        ..add('book', 2)
        ..add('book', 3);

      expect(cart.count, 5);
    });

    test('removes all quantity for an item', () {
      final cart = Cart()
        ..add('book', 2)
        ..add('pen', 1);
      cart.remove('book');

      expect(cart.count, 1);
    });

    test('rejects a zero or negative quantity', () {
      final cart = Cart();

      expect(() => cart.add('book', 0), throwsArgumentError);
      expect(() => cart.add('book', -1), throwsArgumentError);
      expect(cart.count, 0);
    });
  });
}
