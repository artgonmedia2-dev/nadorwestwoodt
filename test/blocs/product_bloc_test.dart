import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:nador_mobile/domain/entities/product_entity.dart';
import 'package:nador_mobile/domain/repositories/product_repository.dart';
import 'package:nador_mobile/presentation/blocs/product/product_bloc.dart';

class MockProductRepository extends Mock implements ProductRepository {}

void main() {
  late ProductBloc productBloc;
  late MockProductRepository mockProductRepository;

  setUp(() {
    mockProductRepository = MockProductRepository();
    productBloc = ProductBloc(mockProductRepository);
  });

  tearDown(() {
    productBloc.close();
  });

  group('ProductBloc Tests', () {
    final tProductList = [
      const ProductEntity(
        id: 1,
        name: 'Porte Moderne',
        description: 'Porte en bois massif',
        price: 1500.0,
        sku: 'PM-001',
        category: 'Portes',
      ),
      const ProductEntity(
        id: 2,
        name: 'Panneau Décoratif',
        description: 'Panneau mural',
        price: 800.0,
        sku: 'PD-002',
        category: 'Panneaux',
      ),
    ];

    final tProductDetail = const ProductEntity(
      id: 1,
      name: 'Porte Moderne',
      description: 'Porte en bois massif',
      price: 1500.0,
      sku: 'PM-001',
      category: 'Portes',
    );

    test('initial state should be ProductInitial', () {
      expect(productBloc.state, isA<ProductInitial>());
    });

    blocTest<ProductBloc, ProductState>(
      'emits [ProductLoading, ProductLoaded] when ProductListRequested is successful',
      build: () {
        when(() => mockProductRepository.getProducts(
              categoryId: any(named: 'categoryId'),
              query: any(named: 'query'),
            )).thenAnswer((_) async => tProductList);
        return productBloc;
      },
      act: (bloc) => bloc.add(const ProductListRequested()),
      expect: () => [
        isA<ProductLoading>(),
        isA<ProductListLoaded>().having((s) => s.products, 'products', tProductList),
      ],
      verify: (_) {
        verify(() => mockProductRepository.getProducts(
              categoryId: any(named: 'categoryId'),
              query: any(named: 'query'),
            )).called(1);
      },
    );

    blocTest<ProductBloc, ProductState>(
      'emits [ProductLoading, ProductFailure] when ProductListRequested fails',
      build: () {
        when(() => mockProductRepository.getProducts(
              categoryId: any(named: 'categoryId'),
              query: any(named: 'query'),
            )).thenThrow(Exception('Failed to load products'));
        return productBloc;
      },
      act: (bloc) => bloc.add(const ProductListRequested()),
      expect: () => [
        isA<ProductLoading>(),
        isA<ProductFailure>().having((s) => s.message, 'message', contains('Failed to load products')),
      ],
    );

    blocTest<ProductBloc, ProductState>(
      'emits [ProductLoading, ProductDetailLoaded] when ProductDetailRequested is successful',
      build: () {
        when(() => mockProductRepository.getProductDetails(any()))
            .thenAnswer((_) async => tProductDetail);
        return productBloc;
      },
      act: (bloc) => bloc.add(const ProductDetailRequested(1)),
      expect: () => [
        isA<ProductLoading>(),
        isA<ProductDetailLoaded>().having((s) => s.product, 'product', tProductDetail),
      ],
      verify: (_) {
        verify(() => mockProductRepository.getProductDetails(1)).called(1);
      },
    );
  });
}
