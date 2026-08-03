import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nador_mobile/presentation/blocs/order/order_bloc.dart';
import 'package:nador_mobile/domain/entities/address_entity.dart';
import 'package:nador_mobile/presentation/widgets/custom_text_field.dart';
import 'package:nador_mobile/presentation/widgets/primary_button.dart';

class AddEditAddressScreen extends StatefulWidget {
  final AddressEntity? address;
  const AddEditAddressScreen({super.key, this.address});

  @override
  State<AddEditAddressScreen> createState() => _AddEditAddressScreenState();
}

class _AddEditAddressScreenState extends State<AddEditAddressScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _firstNameController;
  late TextEditingController _lastNameController;
  late TextEditingController _phoneController;
  late TextEditingController _addressController;
  late TextEditingController _cityController;
  late TextEditingController _stateController;
  late TextEditingController _postalCodeController;
  late TextEditingController _countryController;
  late bool _isDefault;
  late String _type;

  @override
  void initState() {
    super.initState();
    final a = widget.address;
    _firstNameController = TextEditingController(text: a?.firstName ?? '');
    _lastNameController = TextEditingController(text: a?.lastName ?? '');
    _phoneController = TextEditingController(text: a?.phone ?? '');
    _addressController = TextEditingController(text: a?.address ?? '');
    _cityController = TextEditingController(text: a?.city ?? '');
    _stateController = TextEditingController(text: a?.state ?? '');
    _postalCodeController = TextEditingController(text: a?.postalCode ?? '');
    _countryController = TextEditingController(text: a?.country ?? 'Morocco');
    _isDefault = a?.isDefault ?? false;
    _type = a?.type ?? 'shipping';
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _postalCodeController.dispose();
    _countryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.address == null ? 'Add Address' : 'Edit Address'),
      ),
      body: BlocListener<OrderBloc, OrderState>(
        listener: (context, state) {
          if (state is AddressLoaded) {
            context.pop();
          } else if (state is OrderFailure) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.message)));
          }
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        label: 'First Name',
                        hint: 'John',
                        controller: _firstNameController,
                        validator: (v) => v!.isEmpty ? 'Required' : null,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: CustomTextField(
                        label: 'Last Name',
                        hint: 'Doe',
                        controller: _lastNameController,
                        validator: (v) => v!.isEmpty ? 'Required' : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                CustomTextField(
                  label: 'Phone Number',
                  hint: '+212 600-000000',
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  validator: (v) => v!.isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 20),
                CustomTextField(
                  label: 'Street Address',
                  hint: 'Street name, Apartment, Suite, etc.',
                  controller: _addressController,
                  validator: (v) => v!.isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        label: 'City',
                        hint: 'Casablanca',
                        controller: _cityController,
                        validator: (v) => v!.isEmpty ? 'Required' : null,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: CustomTextField(
                        label: 'Postal Code',
                        hint: '20000',
                        controller: _postalCodeController,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                CustomTextField(
                  label: 'Country',
                  hint: 'Morocco',
                  controller: _countryController,
                  enabled: false,
                ),
                const SizedBox(height: 20),
                SwitchListTile(
                  title: const Text('Set as default address'),
                  value: _isDefault,
                  onChanged: (v) => setState(() => _isDefault = v),
                  activeThumbColor: Theme.of(context).primaryColor,
                  contentPadding: EdgeInsets.zero,
                ),
                const SizedBox(height: 40),
                PrimaryButton(
                  text: widget.address == null ? 'Save Address' : 'Update Address',
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      final address = AddressEntity(
                        id: widget.address?.id ?? 0,
                        type: _type,
                        firstName: _firstNameController.text,
                        lastName: _lastNameController.text,
                        phone: _phoneController.text,
                        address: _addressController.text,
                        city: _cityController.text,
                        state: _stateController.text,
                        postalCode: _postalCodeController.text,
                        country: _countryController.text,
                        isDefault: _isDefault,
                      );
                      context.read<OrderBloc>().add(AddressCreateRequested(address));
                    }
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
