import 'package:flutter/material.dart';
import 'biometric_service.dart';
import 'pin_service.dart';

class LockScreen extends StatefulWidget {
  final Widget child;
  const LockScreen({super.key, required this.child});

  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  bool _unlocked = false;
  bool _checking = true;
  bool _showPinScreen = false; // Controls switching between Biometric and PIN views
  bool _biometricAvailable = false;

  String _enteredPin = '';
  String? _pinError;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkAndAuthenticate();
    });
  }

  Future<void> _checkAndAuthenticate() async {
    setState(() => _checking = true);

    // Safety fallback check (from previous step)
    final hasPin = await PinService.hasPin();
    if (!mounted) return;
    if (!hasPin) {
      setState(() {
        _unlocked = true;
        _checking = false;
      });
      return;
    }

    _biometricAvailable = await BiometricService.isAvailable();
    if (!mounted) return;

    setState(() {
      _checking = false;
      // If biometrics are available, show the biometric screen first. 
      // Otherwise, jump straight to PIN entry.
      _showPinScreen = !_biometricAvailable;
    });

    // Automatically trigger the native biometric scanner prompt on startup
    if (_biometricAvailable) {
      _tryBiometric();
    }
  }

  Future<void> _tryBiometric() async {
    final success = await BiometricService.authenticate();
    if (!mounted) return;

    if (success) {
      setState(() => _unlocked = true);
    } {
      // If native authentication fails or is canceled, we do nothing here.
      // The user stays on the Biometric Screen and can choose to click "Use PIN".
    }
  }

  void _onPinDigit(String digit) {
    if (_enteredPin.length >= 4 || _checking) return;
    setState(() {
      _enteredPin += digit;
      _pinError = null;
    });

    if (_enteredPin.length == 4) {
      _verifyPin();
    }
  }

  void _onPinDelete() {
    if (_enteredPin.isEmpty || _checking) return;
    setState(() {
      _enteredPin = _enteredPin.substring(0, _enteredPin.length - 1);
      _pinError = null;
    });
  }

  Future<void> _verifyPin() async {
    setState(() => _checking = true);

    final correct = await PinService.verifyPin(_enteredPin);
    if (!mounted) return;

    if (correct) {
      setState(() => _unlocked = true);
    } else {
      setState(() {
        _checking = false;
        _enteredPin = '';
        _pinError = 'Incorrect PIN. Please try again.';
      });
    }
  }

  // FIRST OPTION SCREEN: Dedicated Biometric Screen
  Widget _buildBiometricScreen() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.fingerprint, size: 80, color: Colors.white),
        const SizedBox(height: 24),
        const Text(
          'App Locked',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Unlock using your device biometrics',
          style: TextStyle(color: Colors.white70, fontSize: 14),
        ),
        const SizedBox(height: 40),
        // Button to manually prompt biometric scanning again if they canceled it
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.white24,
            foregroundColor: Colors.white,
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          ),
          onPressed: _tryBiometric,
          child: const Text('Scan Again'),
        ),
        const SizedBox(height: 16),
        // SECOND OPTION LINK: Switch to PIN screen manually
        TextButton(
          onPressed: () {
            setState(() {
              _showPinScreen = true;
            });
          },
          child: const Text(
            'Use PIN',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w600,
              decoration: TextDecoration.underline,
            ),
          ),
        ),
      ],
    );
  }

  // SECOND OPTION SCREEN: Standard Keypad View
  Widget _buildPinScreen() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.lock, size: 56, color: Colors.white),
        const SizedBox(height: 16),
        const Text(
          'Enter PIN',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Enter your 4-digit PIN to unlock',
          style: TextStyle(color: Colors.white70, fontSize: 13),
        ),
        const SizedBox(height: 32),
        _buildDots(),
        if (_pinError != null) ...[
          const SizedBox(height: 12),
          Text(
            _pinError!,
            style: const TextStyle(color: Colors.redAccent, fontSize: 13),
          ),
        ],
        const SizedBox(height: 28),
        _buildKeypad(),
        if (_biometricAvailable) ...[
          const SizedBox(height: 24),
          // Allows user to go back to the biometric view if desired
          TextButton.icon(
            onPressed: () {
              setState(() {
                _showPinScreen = false;
              });
              _tryBiometric();
            },
            icon: const Icon(Icons.arrow_back, size: 16, color: Colors.white70),
            label: const Text(
              'Back to Biometrics',
              style: TextStyle(color: Colors.white70),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildDots() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(4, (i) {
        final filled = i < _enteredPin.length;
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 10),
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: filled ? Colors.white : Colors.white30,
            border: Border.all(color: Colors.white54),
          ),
        );
      }),
    );
  }

  Widget _buildKeypad() {
    final keys = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
      ['', '0', '⌫'],
    ];

    return Column(
      children: keys.map((row) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: row.map((key) {
            if (key.isEmpty) return const SizedBox(width: 80, height: 64);

            return GestureDetector(
              onTap: () {
                if (key == '⌫') {
                  _onPinDelete();
                } else {
                  _onPinDigit(key);
                }
              },
              child: Container(
                width: 80,
                height: 64,
                margin: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.white12,
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Text(
                  key,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            );
          }).toList(),
        );
      }).toList(),
    );
  }

  Widget _buildCheckingScreen() {
    return const Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        CircularProgressIndicator(color: Colors.white),
        SizedBox(height: 16),
        Text('Verifying...', style: TextStyle(color: Colors.white70)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_unlocked) return widget.child;

    return Scaffold(
      backgroundColor: Colors.amber[700],
      body: SafeArea(
        child: Center(
          child: _checking
              ? _buildCheckingScreen()
              : _showPinScreen
                  ? _buildPinScreen()
                  : _buildBiometricScreen(),
        ),
      ),
    );
  }
}