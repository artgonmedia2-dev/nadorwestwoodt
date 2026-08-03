import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:nador_mobile/domain/entities/cart_item_entity.dart';
import 'package:nador_mobile/domain/entities/product_entity.dart';
import 'package:nador_mobile/domain/repositories/cart_repository.dart';
import 'package:nador_mobile/presentation/blocs/cart/cart_bloc.dart';

class MockCartRepository extends Mock implements CartRepository {}

void main() {
  late CartBloc cartBloc;
  late MockCartRepository mockCartRepository;

  setUp(() {
    mockCartRepository = MockCartRepository();
    cartBloc = CartBloc(mockCartRepository);
  });

  tearDown(() {
    cartBloc.close();
  });

  group('CartBloc Tests', () {
    final tProduct = const ProductEntity(
      id: 1,
      name: 'Porte Moderne',
      description: 'Porte en bois massif',
      price: 1500.0,
      sku: 'PM-001',
      category: 'Portes',
    );

    final tCartItems = [
      CartItemEntity(
        id: 'cart_item_1',
        product: tProduct,
        quantity: 2,
      ),
    ];

    test('initial state should be CartInitial', () {
      expect(cartBloc.state, isA<CartInitial>());
    });

    blocTest<CartBloc, CartState>(
      'emits [CartLoading, CartLoaded] when CartFetchRequested is successful',
      build: () {
        when(() => mockCartRepository.getCart())
            .thenAnswer((_) async => tCartItems);
        return cartBloc;
      },
      act: (bloc) => bloc.add(CartFetchRequested()),
      expect: () => [
        isA<CartLoading>(),
        isA<CartLoaded>().having((s) => s.items, 'items', tCartItems)
                         .having((s) => s.totalAmount, 'totalAmount', 3000.0),
      ],
      verify: (_) {
        verify(() => mockCartRepository.getCart()).called(1);
      },
    );

    blocTest<CartBloc, CartState>(
      'emits [CartLoading, CartFailure] when CartFetchRequested fails',
      build: () {
        when(() => mockCartRepository.getCart())
            .thenThrow(Exception('Failed to fetch cart'));
        return cartBloc;
      },
      act: (bloc) => bloc.add(CartFetchRequested()),
      expect: () => [
        isA<CartLoading>(),
        isA<CartFailure>().having((s) => s.message, 'message', contains('Failed to fetch cart')),
      ],
    );

    blocTest<CartBloc, CartState>(
      'emits updated CartLoaded when CartAddItemRequested is successful',
      build: () {
        when(() => mockCartRepository.addToCart(any(), any(), note: any(named: 'note')))
            .thenAnswer((_) async => Future.value());
        when(() => mockCartRepository.getCart())
            .thenAnswer((_) async => tCartItems);
        return cartBloc;
      },
      act: (bloc) => bloc.add(const CartAddItemRequested(1, 2)),
      expect: () => [
        isA<CartLoaded>().having((s) => s.items, 'items', tCartItems),
      ],
      verify: (_) {
        verify(() => mockCartRepository.addToCart(1, 2)).called(1);
        verify(() => mockCartRepository.getCart()).called(1);
      },
    );
  });
}
