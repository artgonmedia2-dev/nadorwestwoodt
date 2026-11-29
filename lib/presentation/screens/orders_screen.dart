import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:open_file/open_file.dart';
import 'package:nador_mobile/domain/repositories/order_repository.dart';
import 'package:nador_mobile/presentation/blocs/order/order_bloc.dart';
import 'package:nador_mobile/presentation/widgets/order_status_chip.dart';
import 'package:intl/intl.dart';
import 'package:nador_mobile/l10n/app_localizations.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  int? _downloadingOrderId;

  @override
  void initState() {
    super.initState();
    context.read<OrderBloc>().add(OrderFetchHistoryRequested());
  }

  Future<void> _downloadPdf(BuildContext context, int orderId) async {
    setState(() => _downloadingOrderId = orderId);
    try {
      final repo = context.read<OrderRepository>();
      final path = await repo.downloadOrderPdf(orderId);
      await OpenFile.open(path);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(this.context).showSnackBar(
          SnackBar(content: Text('Erreur: ${e.toString().replaceAll("Exception: ", "")}')),
        );
      }
    } finally {
      if (mounted) setState(() => _downloadingOrderId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context)!.my_quotes)),
      body: BlocBuilder<OrderBloc, OrderState>(
        builder: (context, state) {
          // We don't auto-fetch here to prevent state collisions with OrderDetailScreen.
          // The history will be refreshed when returning from the detail screen.
          if (state is OrderLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is OrderHistoryLoaded) {
            if (state.orders.isEmpty) {
              return _buildEmptyOrders();
            }
            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: state.orders.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final order = state.orders[index];
                return InkWell(
                  onTap: () => context.push('/orders/${order.id}'),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Devis #${order.orderNumber.isNotEmpty ? order.orderNumber : order.id}',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            OrderStatusChip(status: order.status),
                          ],
                        ),
                        const Divider(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              DateFormat('dd MMM yyyy', Localizations.localeOf(context).languageCode).format(order.createdAt),
                              style: TextStyle(color: Colors.grey.shade600),
                            ),
                            if (order.totalAmount > 0)
                              Text(
                                '${order.totalAmount.toStringAsFixed(0)} MAD',
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Text(
                              '${order.items.length} article${order.items.length > 1 ? 's' : ''}',
                              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                            ),
                            const Spacer(),
                            if (_downloadingOrderId == order.id)
                              const Padding(
                                padding: EdgeInsets.only(right: 12.0),
                                child: SizedBox(
                                  width: 20, height: 20,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                ),
                              )
                            else
                              IconButton(
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                                icon: const Icon(Icons.picture_as_pdf, color: Colors.red, size: 22),
                                tooltip: 'Télécharger le PDF',
                                onPressed: () {
                                  // Prevent tap propagation to the InkWell
                                  _downloadPdf(context, order.id);
                                },
                              ),
                            const SizedBox(width: 12),
                            Text(
                              AppLocalizations.of(context)!.view_details,
                              style: const TextStyle(fontSize: 12, color: Colors.blue, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          } else if (state is OrderFailure) {
            return Center(child: Text('${AppLocalizations.of(context)!.error_occurred}: ${state.message}'));
          }
          return const SizedBox();
        },
      ),
    );
  }

  Widget _buildEmptyOrders() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.shopping_bag_outlined, size: 80, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text(AppLocalizations.of(context)!.no_quotes, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => context.go('/catalog'),
            child: Text(AppLocalizations.of(context)!.browse_catalog),
          ),
        ],
      ),
    );
  }
}
