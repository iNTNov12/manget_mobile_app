import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../cart/providers/simple_graphql_cart_provider.dart';

class CheckoutPage extends ConsumerStatefulWidget {
  const CheckoutPage({super.key});

  @override
  ConsumerState<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends ConsumerState<CheckoutPage> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _streetController = TextEditingController();
  final _cityController = TextEditingController();
  final _postcodeController = TextEditingController();
  final _telephoneController = TextEditingController();

  String _selectedCountry = 'US';
  int _selectedRegionId = 12; // Default to California
  String _selectedPaymentMethod = 'checkmo';
  bool _sameAsShipping = true;
  bool _isProcessing = false;
  bool _loadingPaymentMethods = true;
  List<Map<String, String>> _paymentMethods = [];

  final List<Map<String, String>> _countries = [
    {'code': 'US', 'name': 'United States'},
    {'code': 'GB', 'name': 'United Kingdom'},
    {'code': 'CA', 'name': 'Canada'},
    {'code': 'AU', 'name': 'Australia'},
    {'code': 'DE', 'name': 'Germany'},
    {'code': 'FR', 'name': 'France'},
  ];

  // US State region IDs (common ones)
  final List<Map<String, dynamic>> _usRegions = [
    {'id': 1, 'code': 'AL', 'name': 'Alabama'},
    {'id': 2, 'code': 'AK', 'name': 'Alaska'},
    {'id': 3, 'code': 'AZ', 'name': 'Arizona'},
    {'id': 4, 'code': 'AR', 'name': 'Arkansas'},
    {'id': 12, 'code': 'CA', 'name': 'California'},
    {'id': 13, 'code': 'CO', 'name': 'Colorado'},
    {'id': 14, 'code': 'CT', 'name': 'Connecticut'},
    {'id': 15, 'code': 'DE', 'name': 'Delaware'},
    {'id': 18, 'code': 'FL', 'name': 'Florida'},
    {'id': 19, 'code': 'GA', 'name': 'Georgia'},
    {'id': 21, 'code': 'HI', 'name': 'Hawaii'},
    {'id': 22, 'code': 'ID', 'name': 'Idaho'},
    {'id': 23, 'code': 'IL', 'name': 'Illinois'},
    {'id': 24, 'code': 'IN', 'name': 'Indiana'},
    {'id': 43, 'code': 'NY', 'name': 'New York'},
    {'id': 57, 'code': 'TX', 'name': 'Texas'},
    {'id': 62, 'code': 'WA', 'name': 'Washington'},
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadPaymentMethods());
  }

  Future<void> _loadPaymentMethods() async {
    final methods = await ref
        .read(simpleGraphQLCartProvider.notifier)
        .getAvailablePaymentMethods();
    if (mounted) {
      setState(() {
        _paymentMethods = methods
            .map((m) => {'code': m['code']!, 'name': m['title']!})
            .toList();
        if (_paymentMethods.isNotEmpty) {
          _selectedPaymentMethod = _paymentMethods.first['code']!;
        }
        _loadingPaymentMethods = false;
      });
    }
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _streetController.dispose();
    _cityController.dispose();
    _postcodeController.dispose();
    _telephoneController.dispose();
    super.dispose();
  }

  Future<void> _placeOrder() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isProcessing = true;
    });

    try {
      // Get cart total before checkout
      final cart = ref.read(simpleGraphQLCartProvider).value;
      final cartTotal = cart?.grandTotal ?? 0.0;

      final orderId = await ref
          .read(simpleGraphQLCartProvider.notifier)
          .checkoutWithAddress(
            firstname: _firstNameController.text,
            lastname: _lastNameController.text,
            street: _streetController.text,
            city: _cityController.text,
            regionId: _selectedRegionId,
            postcode: _postcodeController.text,
            countryCode: _selectedCountry,
            telephone: _telephoneController.text,
            paymentMethod: _selectedPaymentMethod,
            sameAsShipping: _sameAsShipping,
          );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Order placed successfully! Order #$orderId'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 3),
          ),
        );

        // Navigate to thank you page with order details
        context.go(
            '/thank-you?orderId=$orderId&total=${cartTotal.toStringAsFixed(2)}');
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to place order: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cartAsync = ref.watch(simpleGraphQLCartProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Checkout'),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: cartAsync.when(
        data: (cart) {
          if (cart.isEmpty) {
            return const Center(
              child: Text('Your cart is empty'),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Order Summary
                  _buildOrderSummary(cart, theme),
                  const SizedBox(height: 24),

                  // Shipping Address Section
                  Text(
                    'Shipping Address',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildAddressForm(),
                  const SizedBox(height: 24),

                  // Billing Address Section
                  CheckboxListTile(
                    title: const Text('Billing address same as shipping'),
                    value: _sameAsShipping,
                    onChanged: (value) {
                      setState(() {
                        _sameAsShipping = value ?? true;
                      });
                    },
                    controlAffinity: ListTileControlAffinity.leading,
                    contentPadding: EdgeInsets.zero,
                  ),
                  const SizedBox(height: 24),

                  // Payment Method Section
                  Text(
                    'Payment Method',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildPaymentMethodSelection(theme),
                  const SizedBox(height: 32),

                  // Place Order Button
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _isProcessing ? null : _placeOrder,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: theme.colorScheme.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _isProcessing
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              'Place Order - \$${cart.grandTotal.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Text('Error: $error'),
        ),
      ),
    );
  }

  Widget _buildOrderSummary(cart, ThemeData theme) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Order Summary',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Items (${cart.itemsCount})'),
                Text('\$${cart.subtotal.toStringAsFixed(2)}'),
              ],
            ),
            const SizedBox(height: 8),
            const Divider(),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '\$${cart.grandTotal.toStringAsFixed(2)}',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddressForm() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _firstNameController,
                decoration: const InputDecoration(
                  labelText: 'First Name',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Required';
                  }
                  return null;
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                controller: _lastNameController,
                decoration: const InputDecoration(
                  labelText: 'Last Name',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Required';
                  }
                  return null;
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _streetController,
          decoration: const InputDecoration(
            labelText: 'Street Address',
            border: OutlineInputBorder(),
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Required';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _cityController,
          decoration: const InputDecoration(
            labelText: 'City',
            border: OutlineInputBorder(),
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Required';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<int>(
                value: _selectedRegionId,
                decoration: const InputDecoration(
                  labelText: 'State/Region',
                  border: OutlineInputBorder(),
                ),
                items: _usRegions.map((region) {
                  return DropdownMenuItem<int>(
                    value: region['id'] as int,
                    child: Text(region['name'] as String),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedRegionId = value!;
                  });
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                controller: _postcodeController,
                decoration: const InputDecoration(
                  labelText: 'Postal Code',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Required';
                  }
                  return null;
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          value: _selectedCountry,
          decoration: const InputDecoration(
            labelText: 'Country',
            border: OutlineInputBorder(),
          ),
          items: _countries.map((country) {
            return DropdownMenuItem(
              value: country['code'],
              child: Text(country['name']!),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              _selectedCountry = value!;
            });
          },
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _telephoneController,
          decoration: const InputDecoration(
            labelText: 'Phone Number',
            border: OutlineInputBorder(),
          ),
          keyboardType: TextInputType.phone,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Required';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildPaymentMethodSelection(ThemeData theme) {
    if (_loadingPaymentMethods) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Row(
          children: [
            SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2)),
            SizedBox(width: 12),
            Text('Loading payment methods...'),
          ],
        ),
      );
    }
    if (_paymentMethods.isEmpty) {
      return const Text('No payment methods available.');
    }
    return Column(
      children: _paymentMethods.map((method) {
        return RadioListTile<String>(
          title: Text(method['name']!),
          value: method['code']!,
          groupValue: _selectedPaymentMethod,
          onChanged: (value) {
            setState(() {
              _selectedPaymentMethod = value!;
            });
          },
          contentPadding: EdgeInsets.zero,
        );
      }).toList(),
    );
  }
}
