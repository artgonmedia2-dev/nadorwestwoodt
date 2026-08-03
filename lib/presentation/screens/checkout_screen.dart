import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nador_mobile/presentation/blocs/order/order_bloc.dart';
import 'package:nador_mobile/presentation/blocs/cart/cart_bloc.dart';
import 'package:nador_mobile/presentation/widgets/primary_button.dart';
import 'package:nador_mobile/presentation/widgets/progress_steps.dart';
import 'package:nador_mobile/domain/entities/address_entity.dart';
import 'package:lottie/lottie.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  int _currentStep = 0;
  AddressEntity? _selectedAddress;
  String _selectedPayment = 'COD'; // Cash on Delivery default

  final List<String> _steps = ['Address', 'Payment', 'Review'];

  @override
  void initState() {
    super.initState();
    context.read<OrderBloc>().add(AddressFetchRequested());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Paiement')),
      body: BlocListener<OrderBloc, OrderState>(
        listener: (context, state) {
          if (state is OrderSuccess) {
            context.read<CartBloc>().add(CartClearRequested());
            _showSuccessDialog(state.order.orderNumber);
          } else if (state is OrderFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message), backgroundColor: Colors.red),
            );
          }
        },
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: ProgressSteps(steps: _steps, currentStep: _currentStep),
            ),
            Expanded(
              child: _buildStepContent(),
            ),
            _buildBottomAction(),
          ],
        ),
      ),
    );
  }

  Widget _buildStepContent() {
    switch (_currentStep) {
      case 0:
        return _buildAddressStep();
      case 1:
        return _buildPaymentStep();
      case 2:
        return _buildReviewStep();
      default:
        return const SizedBox();
    }
  }

  Widget _buildAddressStep() {
    return BlocBuilder<OrderBloc, OrderState>(
      builder: (context, state) {
        if (state is OrderLoading) {
          return const Center(child: CircularProgressIndicator());
        } else if (state is AddressLoaded) {
          if (state.addresses.isEmpty) {
            return _buildEmptyAddress();
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: state.addresses.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final address = state.addresses[index];
              final isSelected = _selectedAddress?.id == address.id;
              return InkWell(
                onTap: () => setState(() => _selectedAddress = address),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected ? Theme.of(context).primaryColor : Colors.grey.shade200,
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
                        color: isSelected ? Theme.of(context).primaryColor : Colors.grey,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(address.fullName, style: const TextStyle(fontWeight: FontWeight.bold)),
                            const SizedBox(height: 4),
                            Text(address.fullAddress, style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
                            Text(address.phone, style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        }
        return const SizedBox();
      },
    );
  }

  Widget _buildEmptyAddress() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('No addresses found'),
          TextButton(onPressed: () {}, child: const Text('Add New Address')),
        ],
      ),
    );
  }

  Widget _buildPaymentStep() {
    final payments = [
      {'id': 'COD', 'name': 'Cash on Delivery', 'icon': Icons.money},
      {'id': 'CMI', 'name': 'Credit Card (CMI)', 'icon': Icons.credit_card},
    ];

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: payments.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final payment = payments[index];
        final isSelected = _selectedPayment == payment['id'];
        return InkWell(
          onTap: () => setState(() => _selectedPayment = payment['id'] as String),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected ? Theme.of(context).primaryColor : Colors.grey.shade200,
                width: isSelected ? 2 : 1,
              ),
            ),
            child: Row(
              children: [
                Icon(payment['icon'] as IconData, color: isSelected ? Theme.of(context).primaryColor : Colors.grey),
                const SizedBox(width: 16),
                Text(payment['name'] as String, style: const TextStyle(fontWeight: FontWeight.bold)),
                const Spacer(),
                if (isSelected) Icon(Icons.check_circle, color: Theme.of(context).primaryColor),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildReviewStep() {
    return BlocBuilder<CartBloc, CartState>(
      builder: (context, state) {
        if (state is CartLoaded) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Review Your Order', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                ...state.items.map((item) => const Padding(
                  padding: EdgeInsets.only(bottom: 12.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('\${item.quantity}x \${item.product.name}'),
                      Text('\${item.totalPrice.toStringAsFixed(0)} MAD'),
                    ],
                  ),
                )),
                const Divider(height: 32),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Shipping to:', style: TextStyle(fontWeight: FontWeight.bold)),
                    Text(_selectedAddress?.city ?? ''),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Payment Method:', style: TextStyle(fontWeight: FontWeight.bold)),
                    Text(_selectedPayment),
                  ],
                ),
              ],
            ),
          );
        }
        return const SizedBox();
      },
    );
  }

  Widget _buildBottomAction() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, -5))],
      ),
      child: SafeArea(
        top: false,
        child: PrimaryButton(
          text: _currentStep == 2 ? 'Passer la commande' : 'Continuer',
          onPressed: () {
            if (_currentStep == 0 && _selectedAddress == null) {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select an address')));
              return;
            }
            if (_currentStep < 2) {
              setState(() => _currentStep++);
            } else {
              final address = _selectedAddress;
              if (address != null) {
                context.read<OrderBloc>().add(OrderPlaceRequested(
                  addressId: address.id,
                  paymentMethod: _selectedPayment,
                ));
              }
            }
          },
        ),
      ),
    );
  }

  void _showSuccessDialog(String orderNum) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Stack(
        children: [
          AlertDialog(
            title: const Icon(Icons.check_circle, color: Colors.green, size: 64),
            content: const Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Order Placed!', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                SizedBox(height: 8),
                Text('Your order #\$orderNum has been placed successfully.'),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  context.go('/home');
                },
                child: const Text('Back to Home'),
              ),
            ],
          ),
          IgnorePointer(
            child: Lottie.network(
              'https://assets9.lottiefiles.com/packages/lf20_u4yrau.json', // Confetti animation
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
              repeat: false,
            ),
          ),
        ],
      ),
    );
  }
}
