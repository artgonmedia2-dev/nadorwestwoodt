import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nador_mobile/presentation/blocs/order/order_bloc.dart';
import 'package:nador_mobile/presentation/widgets/order_status_chip.dart';
import 'package:intl/intl.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:nador_mobile/domain/entities/order_entity.dart';
import 'package:nador_mobile/domain/entities/address_entity.dart';
import 'package:nador_mobile/domain/repositories/order_repository.dart';
import 'package:open_file/open_file.dart';
import 'package:nador_mobile/l10n/app_localizations.dart';

class OrderDetailScreen extends StatelessWidget {
  final int orderId;
  const OrderDetailScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => OrderBloc(context.read<OrderRepository>())
        ..add(OrderDetailRequested(orderId)),
      child: OrderDetailView(orderId: orderId),
    );
  }
}

class OrderDetailView extends StatefulWidget {
  final int orderId;
  const OrderDetailView({super.key, required this.orderId});

  @override
  State<OrderDetailView> createState() => _OrderDetailViewState();
}

class _OrderDetailViewState extends State<OrderDetailView> {
  String? _safeImageUrl(String? raw) {
    final value = raw?.trim();
    if (value == null || value.isEmpty) return null;
    final uri = Uri.tryParse(value);
    if (uri == null || !uri.hasScheme || !uri.hasAuthority) return null;
    return value;
  }

  Future<void> _downloadPdf(OrderEntity order) async {
    try {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Téléchargement du devis PDF en cours...')),
      );
      
      final repo = context.read<OrderRepository>();
      final filePath = await repo.downloadOrderPdf(order.id);
      
      await OpenFile.open(filePath);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur lors du téléchargement : $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<OrderBloc, OrderState>(
      builder: (context, state) {
        OrderEntity? order;
        if (state is OrderDetailLoaded) {
          order = state.order;
        }
        
        return Scaffold(
          appBar: AppBar(
            title: Text(AppLocalizations.of(context)!.quote_details),
            actions: [
              if (order != null)
                IconButton(
                  icon: const Icon(Icons.picture_as_pdf_outlined),
                  onPressed: () => _downloadPdf(order!),
                ),
            ],
          ),
          body: () {
            if (state is OrderLoading) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is OrderDetailLoaded) {
              return SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildOrderInfo(order!),
                    const Divider(height: 32),
                    _buildTrackingTimeline(order.status),
                    const Divider(height: 32),
                    _buildShippingInfo(order.shippingAddress),
                    const Divider(height: 32),
                    _buildOrderItems(order.items),
                  ],
                ),
              );
            } else if (state is OrderFailure) {
              return Center(child: Text('Erreur: ${state.message}'));
            }
            return const SizedBox();
          }(),
        );
      },
    );
  }

  Widget _buildOrderInfo(OrderEntity order) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Devis #${order.orderNumber}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(DateFormat('dd MMM yyyy • HH:mm', Localizations.localeOf(context).languageCode).format(order.createdAt), style: TextStyle(color: Colors.grey.shade600)),
          ],
        ),
        OrderStatusChip(status: order.status),
      ],
    );
  }

  Widget _buildTrackingTimeline(String status) {
    final List<String> statusKeys = ['pending', 'processing', 'shipped', 'delivered'];
    final Map<String, String> statusLabels = {
      'pending': AppLocalizations.of(context)!.status_pending,
      'processing': AppLocalizations.of(context)!.status_processing,
      'shipped': AppLocalizations.of(context)!.status_shipped,
      'delivered': AppLocalizations.of(context)!.status_delivered,
    };
    int currentIdx = statusKeys.indexWhere((s) => s == status.toLowerCase());
    if (currentIdx == -1 && status.toLowerCase() == 'cancelled') {
      return Text(AppLocalizations.of(context)!.quote_cancelled, style: const TextStyle(color: Colors.red));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(AppLocalizations.of(context)!.quote_status, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        ...List.generate(statusKeys.length, (index) {
          final isCompleted = index <= currentIdx;
          final isLast = index == statusKeys.length - 1;
          
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: [
                  Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isCompleted ? Theme.of(context).primaryColor : Colors.grey.shade300,
                    ),
                    child: isCompleted ? const Icon(Icons.check, size: 12, color: Colors.white) : null,
                  ),
                  if (!isLast)
                    Container(
                      width: 2,
                      height: 30,
                      color: index < currentIdx ? Theme.of(context).primaryColor : Colors.grey.shade300,
                    ),
                ],
              ),
              const SizedBox(width: 16),
              Text(
                statusLabels[statusKeys[index]]!,
                style: TextStyle(
                  fontWeight: index == currentIdx ? FontWeight.bold : FontWeight.normal,
                  color: isCompleted ? Colors.black87 : Colors.grey.shade500,
                ),
              ),
            ],
          );
        }),
      ],
    );
  }

  Widget _buildShippingInfo(AddressEntity? address) {
    if (address == null) return const SizedBox();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(AppLocalizations.of(context)!.address, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Text(address.fullName, style: const TextStyle(fontWeight: FontWeight.w500)),
        const SizedBox(height: 4),
        Text(address.fullAddress, style: TextStyle(color: Colors.grey.shade600)),
        Text(address.phone, style: TextStyle(color: Colors.grey.shade600)),
      ],
    );
  }

  Widget _buildOrderItems(List<OrderItemEntity> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('${AppLocalizations.of(context)!.articles} (${items.length})', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        ...items.map((item) {
          final imageUrl = _safeImageUrl(item.product.primaryImageUrl);
          return Padding(
          padding: const EdgeInsets.only(bottom: 16.0),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: imageUrl == null
                    ? Container(
                        width: 60,
                        height: 60,
                        color: Colors.grey.shade100,
                        child: const Icon(Icons.image, color: Colors.grey),
                      )
                    : CachedNetworkImage(
                        imageUrl: imageUrl,
                        width: 60,
                        height: 60,
                        memCacheWidth: 240,
                        memCacheHeight: 240,
                        fit: BoxFit.cover,
                        placeholder: (context, url) =>
                            Container(color: Colors.grey.shade100),
                        errorWidget: (context, url, error) =>
                            Container(color: Colors.grey.shade100),
                      ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.product.name, style: const TextStyle(fontWeight: FontWeight.w500)),
                    const SizedBox(height: 4),
                    Text('${AppLocalizations.of(context)!.quantity} : ${item.quantity}', style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
                  ],
                ),
              ),
            ],
          ),
        );
        }),
      ],
    );
  }
}
