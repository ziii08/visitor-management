import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/pin_provider.dart';

class PinEntryPage extends ConsumerStatefulWidget {
  final String title;
  final String subtitle;
  final bool isSetup; // true = setup new PIN, false = verify existing PIN

  const PinEntryPage({
    super.key,
    required this.title,
    required this.subtitle,
    this.isSetup = false,
  });

  @override
  ConsumerState<PinEntryPage> createState() => _PinEntryPageState();
}

class _PinEntryPageState extends ConsumerState<PinEntryPage> {
  final TextEditingController _pinController = TextEditingController();
  final TextEditingController _confirmPinController = TextEditingController();
  bool _obscurePin = true;
  String? _errorMessage;

  @override
  void dispose() {
    _pinController.dispose();
    _confirmPinController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    setState(() => _errorMessage = null);

    final pin = _pinController.text;

    // Validate PIN format
    final pinService = ref.read(pinServiceProvider);
    if (!pinService.isValidPinFormat(pin)) {
      setState(() => _errorMessage = 'PIN harus 4-6 digit angka');
      return;
    }

    if (widget.isSetup) {
      // Setup mode: need confirmation
      final confirmPin = _confirmPinController.text;
      
      if (pin != confirmPin) {
        setState(() => _errorMessage = 'PIN tidak cocok');
        return;
      }

      final success = await ref.read(pinProvider.notifier).setupPin(pin);
      
      if (success && mounted) {
        Navigator.pop(context, true);
      }
    } else {
      // Verify mode
      final isCorrect = await ref.read(pinProvider.notifier).verifyPin(pin);
      
      if (isCorrect && mounted) {
        Navigator.pop(context, true);
      } else {
        setState(() => _errorMessage = 'PIN salah');
        _pinController.clear();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Lock icon
              Icon(
                Icons.lock_outline,
                size: 80,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 24),

              // Subtitle
              Text(
                widget.subtitle,
                style: const TextStyle(fontSize: 16),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),

              // PIN input
              TextField(
                controller: _pinController,
                keyboardType: TextInputType.number,
                obscureText: _obscurePin,
                maxLength: 6,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 32,
                  letterSpacing: 16,
                  fontWeight: FontWeight.bold,
                ),
                decoration: InputDecoration(
                  labelText: 'PIN',
                  hintText: '••••',
                  suffixIcon: IconButton(
                    icon: Icon(_obscurePin ? Icons.visibility : Icons.visibility_off),
                    onPressed: () {
                      setState(() => _obscurePin = !_obscurePin);
                    },
                  ),
                ),
                onSubmitted: widget.isSetup ? null : (_) => _handleSubmit(),
              ),
              const SizedBox(height: 16),

              // Confirm PIN (only in setup mode)
              if (widget.isSetup) ...[
                TextField(
                  controller: _confirmPinController,
                  keyboardType: TextInputType.number,
                  obscureText: _obscurePin,
                  maxLength: 6,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 32,
                    letterSpacing: 16,
                    fontWeight: FontWeight.bold,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Konfirmasi PIN',
                    hintText: '••••',
                  ),
                  onSubmitted: (_) => _handleSubmit(),
                ),
                const SizedBox(height: 16),
              ],

              // Error message
              if (_errorMessage != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Text(
                    _errorMessage!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                      fontSize: 16,
                    ),
                  ),
                ),

              // Submit button
              SizedBox(
                width: double.infinity,
                height: 60,
                child: ElevatedButton(
                  onPressed: _handleSubmit,
                  child: Text(widget.isSetup ? 'BUAT PIN' : 'MASUK'),
                ),
              ),

              // Info text
              const SizedBox(height: 24),
              Text(
                'PIN harus 4-6 digit angka',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
