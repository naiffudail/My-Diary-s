import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'theme_manager.dart';
import 'pin_service.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  String? _imagePath;
  bool _isAppLockEnabled = false; // Persistent state for the app lock toggle
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  // Load persistently stored profile data on startup
  Future<void> _loadProfileData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _imagePath = prefs.getString('profile_image_path');
      _isAppLockEnabled = prefs.getBool('app_lock_enabled') ?? false;
    });
  }

  // Pick an image from gallery or camera and save its path
  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        imageQuality: 80, // Compress slightly to optimize memory
      );

      if (pickedFile != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('profile_image_path', pickedFile.path);

        setState(() {
          _imagePath = pickedFile.path;
        });
      }
    } catch (e) {
      debugPrint("Error picking image: $e");
    }
  }

  // Shows a clean bottom option panel for Camera or Gallery selection
  void _showImageSourceOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Choose from Gallery'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Take a New Photo'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
            if (_imagePath != null)
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: const Text('Remove Photo', style: TextStyle(color: Colors.red)),
                onTap: () async {
                  Navigator.pop(context);
                  final prefs = await SharedPreferences.getInstance();
                  await prefs.remove('profile_image_path');
                  setState(() {
                    _imagePath = null;
                  });
                },
              ),
          ],
        ),
      ),
    );
  }

  // Displays the Privacy & App Lock options menu
  void _showPrivacyBottomSheet() {
  showModalBottomSheet(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) {
      return StatefulBuilder(
        builder: (BuildContext context, StateSetter setModalState) {
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'App Lock & Privacy',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.fingerprint, size: 28),
                    title: const Text('Require Biometrics / PIN'),
                    subtitle: const Text('Lock app on next launch'),
                    trailing: Switch(
                      value: _isAppLockEnabled,
                      activeColor: Colors.amber[700],
                      onChanged: (bool value) async {
                        if (value) {
                          // Ask user to set a PIN before enabling
                          Navigator.pop(context);
                          await _showSetPinDialog();
                        } else {
                          final prefs = await SharedPreferences.getInstance();
                          await prefs.setBool('app_lock_enabled', false);
                          await PinService.removePin();
                          setModalState(() => _isAppLockEnabled = false);
                          setState(() => _isAppLockEnabled = false);
                        }
                      },
                    ),
                  ),
                  if (_isAppLockEnabled) ...[
                    const Divider(),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.pin, size: 28, color: Colors.amber[700]),
                      title: const Text('Change PIN'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        Navigator.pop(context);
                        _showSetPinDialog(isChanging: true);
                      },
                    ),
                  ],
                  const Divider(),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.privacy_tip_outlined, size: 28),
                    title: const Text('Privacy Policy'),
                    subtitle: const Text('Read how we manage your data'),
                    trailing: const Icon(Icons.open_in_new, size: 20),
                    onTap: () {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Opening Privacy Policy...')),
                      );
                    },
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

Future<void> _showSetPinDialog({bool isChanging = false}) async {
  String firstPin = '';
  String confirmPin = '';
  bool confirmStep = false;
  String? errorMsg;

  await showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setDialogState) {
          void onDigit(String digit) {
            if (!confirmStep) {
              if (firstPin.length < 4) {
                setDialogState(() => firstPin += digit);
                if (firstPin.length == 4) {
                  setDialogState(() => confirmStep = true);
                }
              }
            } else {
              if (confirmPin.length < 4) {
                setDialogState(() => confirmPin += digit);
                if (confirmPin.length == 4) {
                  if (confirmPin == firstPin) {
                    PinService.savePin(confirmPin).then((_) async {
                      final prefs = await SharedPreferences.getInstance();
                      await prefs.setBool('app_lock_enabled', true);
                      setState(() => _isAppLockEnabled = true);
                      if (context.mounted) Navigator.pop(context);
                    });
                  } else {
                    setDialogState(() {
                      errorMsg = 'PINs do not match. Try again.';
                      firstPin = '';
                      confirmPin = '';
                      confirmStep = false;
                    });
                  }
                }
              }
            }
          }

          void onDelete() {
            if (!confirmStep && firstPin.isNotEmpty) {
              setDialogState(() => firstPin = firstPin.substring(0, firstPin.length - 1));
            } else if (confirmStep && confirmPin.isNotEmpty) {
              setDialogState(() => confirmPin = confirmPin.substring(0, confirmPin.length - 1));
            }
          }

          final currentInput = confirmStep ? confirmPin : firstPin;
          final keys = [
            ['1', '2', '3'],
            ['4', '5', '6'],
            ['7', '8', '9'],
            ['', '0', '⌫'],
          ];

          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: Text(
              isChanging
                  ? 'Change PIN'
                  : confirmStep
                      ? 'Confirm PIN'
                      : 'Set a PIN',
              style: const TextStyle(fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  confirmStep ? 'Re-enter your PIN' : 'Choose a 4-digit PIN',
                  style: const TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(4, (i) {
                    final filled = i < currentInput.length;
                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 8),
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: filled ? Colors.amber[700] : Colors.grey[300],
                      ),
                    );
                  }),
                ),
                if (errorMsg != null) ...[
                  const SizedBox(height: 10),
                  Text(errorMsg!, style: const TextStyle(color: Colors.red, fontSize: 12)),
                ],
                const SizedBox(height: 20),
                ...keys.map((row) => Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: row.map((key) {
                    if (key.isEmpty) return const SizedBox(width: 72, height: 52);
                    return GestureDetector(
                      onTap: () => key == '⌫' ? onDelete() : onDigit(key),
                      child: Container(
                        width: 72,
                        height: 52,
                        margin: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.amber[50],
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.amber.shade200),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          key,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.amber[900],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                )),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
              ),
            ],
          );
        },
      );
    },
  );
}

  // Displays a simple custom dialog with your personal app description
  void _showAboutAppDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text(
            'About App', 
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: const Text(
            "I built this Diary App simple, secure, and distraction free space to capture my daily thoughts, moods, and memories. My goal was to create a private digital sanctuary where documenting my personal journey feels completely effortless and intuitive. By keeping the interface clean and minimalist, I wanted to strip away the noise so I can focus entirely on what matters most reflecting on my day, preserving my favorite moments, and keeping my private thoughts beautifully organized in one safe place.",
            style: TextStyle(fontSize: 14, height: 1.5),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Close', 
                style: TextStyle(color: Colors.amber[700], fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = themeNotifier.value == ThemeMode.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile Settings', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.amber[700],
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 16),
          
          // --- CHANGEABLE INTERACTIVE PROFILE AVATAR ---
          Center(
            child: Stack(
              children: [
                CircleAvatar(
                  radius: 55,
                  backgroundColor: isDarkMode ? Colors.grey[800] : Colors.amber[100],
                  backgroundImage: _imagePath != null && File(_imagePath!).existsSync()
                      ? FileImage(File(_imagePath!))
                      : null,
                  child: _imagePath == null || !File(_imagePath!).existsSync()
                      ? Icon(
                          Icons.person, 
                          size: 55, 
                          color: isDarkMode ? Colors.amber[400] : Colors.amber[800],
                        )
                      : null,
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: GestureDetector(
                    onTap: _showImageSourceOptions,
                    child: CircleAvatar(
                      radius: 18,
                      backgroundColor: Colors.amber[700],
                      child: const Icon(
                        Icons.camera_alt,
                        size: 18,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const Center(
            child: Text(
              'Fudail',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 24),
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Column(
              children: [
                ListTile(
                  leading: Icon(
                    isDarkMode ? Icons.dark_mode : Icons.light_mode,
                    color: isDarkMode ? Colors.amber[400] : Colors.amber[800],
                  ),
                  title: const Text('Dark Mode'),
                  trailing: Switch(
                    value: isDarkMode,
                    activeColor: Colors.amber[700],
                    onChanged: (bool value) {
                      setState(() {
                        themeNotifier.value = value ? ThemeMode.dark : ThemeMode.light;
                      });
                    },
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.security),
                  title: const Text('App Lock & Privacy'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_isAppLockEnabled)
                        Icon(Icons.lock, size: 16, color: Colors.amber[700]),
                      const Icon(Icons.chevron_right),
                    ],
                  ),
                  onTap: _showPrivacyBottomSheet,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: const Text('About App'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: _showAboutAppDialog,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}