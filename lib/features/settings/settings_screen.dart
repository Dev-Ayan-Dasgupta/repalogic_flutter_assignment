import 'dart:io';

import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:core_storage/core_storage.dart';
import 'package:core_localization/core_localization.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.email,
    required this.role,
    required this.onLogout,
    required this.locale,
    required this.themeMode,
    required this.onLocaleChanged,
    required this.onThemeModeChanged,
    required this.settingsStore,
  });
  final String email;
  final String role;
  final Future<void> Function() onLogout;
  final Locale locale;
  final ThemeMode themeMode;
  final ValueChanged<Locale> onLocaleChanged;
  final ValueChanged<ThemeMode> onThemeModeChanged;
  final SettingsLocalStore settingsStore;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  static const _deviceChannel = MethodChannel('com.tyrios.sales/device_info');
  final _picker = ImagePicker();
  String _name = '';
  String _phone = '';
  Uint8List? _photoBytes;
  String _deviceSummary = '';
  bool _notifications = true;
  bool _biometrics = false;
  late bool _darkMode = widget.themeMode == ThemeMode.dark;
  late Locale _locale = widget.locale;

  @override
  void initState() {
    super.initState();
    _name = widget.email
        .split('@')
        .first
        .replaceAll(RegExp(r'[._-]+'), ' ')
        .split(' ')
        .where((part) => part.isNotEmpty)
        .map((part) => '${part[0].toUpperCase()}${part.substring(1)}')
        .join(' ');
    _loadDeviceInfo();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final name = widget.settingsStore.readString('profile.name');
    final phone = widget.settingsStore.readString('profile.phone');
    final photo = widget.settingsStore.readBytes('profile.photoBytes');
    if (!mounted) return;
    setState(() {
      if (name != null) _name = name;
      _phone = phone ?? '';
      _photoBytes = photo;
    });
  }

  Future<void> _loadDeviceInfo() async {
    try {
      final info = await _deviceChannel.invokeMapMethod<String, dynamic>(
        'getDeviceInfo',
      );
      if (!mounted) return;
      setState(
        () => _deviceSummary =
            '${info?['model'] ?? 'Device'} · ${info?['osVersion'] ?? 'Unknown OS'} · App ${info?['appVersion'] ?? 'Unknown'}',
      );
    } on PlatformException {
      if (mounted) {
        setState(() {
          _deviceSummary =
              AppLocalizations.of(context)?.deviceInfoUnavailable ?? '';
        });
      }
    }
  }

  Future<void> _choosePhoto() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from gallery'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('Take a photo'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
          ],
        ),
      ),
    );
    if (source == null) return;
    final image = await _picker.pickImage(
      source: source,
      maxWidth: 1200,
      imageQuality: 85,
    );
    if (image != null && mounted) {
      final bytes = await File(image.path).readAsBytes();
      setState(() => _photoBytes = bytes);
      await widget.settingsStore.write('profile.photoBytes', bytes);
    }
  }

  Future<void> _editField({
    required String title,
    required String value,
    required ValueChanged<String> onSave,
    TextInputType keyboardType = TextInputType.text,
  }) async {
    final result = await showDialog<String>(
      context: context,
      builder: (context) => _EditFieldDialog(
        title: title,
        value: value,
        keyboardType: keyboardType,
      ),
    );
    if (result != null && result.isNotEmpty) onSave(result);
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(strings.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 32),
        children: [
          _section(strings.profile),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      CircleAvatar(
                        radius: 42,
                        backgroundColor: Theme.of(context)
                            .colorScheme
                            .primaryContainer,
                        foregroundImage: _photoBytes == null
                            ? null
                            : MemoryImage(_photoBytes!),
                        child: _photoBytes == null
                            ? Text(
                                _initials(_name),
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w700,
                                ),
                              )
                            : null,
                      ),
                      Material(
                        color: Theme.of(context).colorScheme.primary,
                        shape: const CircleBorder(),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: _choosePhoto,
                          child: const Padding(
                            padding: EdgeInsets.all(7),
                            child: Icon(
                              Icons.edit,
                              size: 16,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  TextButton.icon(
                    onPressed: _photoBytes == null
                        ? _choosePhoto
                        : () {
                            setState(() => _photoBytes = null);
                            widget.settingsStore.write(
                              'profile.photoBytes',
                              null,
                            );
                          },
                    icon: Icon(
                      _photoBytes == null
                          ? Icons.add_a_photo_outlined
                          : Icons.delete_outline,
                    ),
                    label: Text(
                      _photoBytes == null
                          ? strings.addProfilePhoto
                          : strings.removePhoto,
                    ),
                  ),
                  const Divider(height: 24),
                  _profileLine(
                    strings.name,
                    _name,
                    Icons.person_outline,
                    () => _editField(
                      title: strings.yourName,
                      value: _name,
                      onSave: (value) {
                        setState(() => _name = value);
                        widget.settingsStore.write('profile.name', value);
                      },
                    ),
                  ),
                  _profileLine(
                    strings.email,
                    widget.email,
                    Icons.mail_outline,
                    null,
                  ),
                  _profileLine(
                    strings.phoneNumber,
                    _phone.isEmpty ? strings.addPhoneNumber : _phone,
                    Icons.phone_outlined,
                    () => _editField(
                      title: strings.phoneNumber,
                      value: _phone,
                      keyboardType: TextInputType.phone,
                      onSave: (value) {
                        setState(() => _phone = value);
                        widget.settingsStore.write('profile.phone', value);
                      },
                    ),
                  ),
                  _profileLine(
                    strings.memberSince,
                    strings.notProvided,
                    Icons.calendar_month_outlined,
                    null,
                  ),
                ],
              ),
            ),
          ),
          _section(strings.preferences),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  value: _darkMode,
                  onChanged: (value) {
                    setState(() => _darkMode = value);
                    widget.onThemeModeChanged(
                      value ? ThemeMode.dark : ThemeMode.light,
                    );
                  },
                  secondary: Icon(
                    _darkMode
                        ? Icons.dark_mode_outlined
                        : Icons.light_mode_outlined,
                  ),
                  title: Text(strings.darkMode),
                  subtitle: Text(
                    _darkMode
                        ? strings.darkAppearance
                        : strings.lightAppearance,
                  ),
                ),
                const Divider(height: 1, indent: 56),
                SwitchListTile(
                  value: _notifications,
                  onChanged: (value) => setState(() => _notifications = value),
                  secondary: const Icon(Icons.notifications_outlined),
                  title: Text(strings.notifications),
                  subtitle: Text(strings.notificationsSubtitle),
                ),
                const Divider(height: 1, indent: 56),
                SwitchListTile(
                  value: _biometrics,
                  onChanged: (value) => setState(() => _biometrics = value),
                  secondary: const Icon(Icons.fingerprint),
                  title: Text(strings.biometricSignIn),
                  subtitle: Text(strings.biometricSubtitle),
                ),
                const Divider(height: 1, indent: 56),
                ListTile(
                  leading: const Icon(Icons.language_outlined),
                  title: Text(strings.language),
                  subtitle: Text(_languageName(_locale)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: _openLanguageScreen,
                ),
              ],
            ),
          ),
          _section(strings.about),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: Text(strings.deviceAndApp),
                  subtitle: Text(
                    _deviceSummary.isEmpty
                        ? strings.deviceInfoLoading
                        : _deviceSummary,
                  ),
                ),
                const Divider(height: 1, indent: 56),
                ListTile(
                  leading: const Icon(Icons.badge_outlined),
                  title: Text(strings.accountType),
                  subtitle: Text(
                    widget.role == 'manager'
                        ? strings.manager
                        : strings.salesRepresentative,
                  ),
                ),
                const Divider(height: 1, indent: 56),
                ListTile(
                  leading: const Icon(Icons.privacy_tip_outlined),
                  title: Text(strings.privacyPolicy),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => _InformationPage(
                        title: strings.privacyPolicy,
                        icon: Icons.privacy_tip_outlined,
                        message: strings.privacyPlaceholder,
                      ),
                    ),
                  ),
                ),
                const Divider(height: 1, indent: 56),
                ListTile(
                  leading: const Icon(Icons.description_outlined),
                  title: Text(strings.termsOfService),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => _InformationPage(
                        title: strings.termsOfService,
                        icon: Icons.description_outlined,
                        message: strings.termsPlaceholder,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (kDebugMode) ...[
            _section('Developer diagnostics'),
            Card(
              child: ListTile(
                leading: const Icon(Icons.bug_report_outlined),
                title: const Text('Trigger Crashlytics test crash'),
                subtitle: const Text('Closes the app to send a test report'),
                onTap: _triggerCrashlyticsTest,
              ),
            ),
          ],
          OutlinedButton.icon(
            onPressed: _confirmSignOut,
            icon: const Icon(Icons.logout),
            label: Text(strings.logout),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.red.shade700,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _section(String label) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
    child: Text(
      label,
      style: TextStyle(
        fontSize: 12,
        letterSpacing: 1.1,
        fontWeight: FontWeight.w700,
        color: Theme.of(context).colorScheme.primary,
      ),
    ),
  );
  Widget _profileLine(
    String label,
    String value,
    IconData icon,
    VoidCallback? onTap,
  ) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: Icon(icon),
    title: Text(
      label,
      style: TextStyle(
        fontSize: 12,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    ),
    subtitle: Text(
      value,
      style: TextStyle(
        fontSize: 15,
        color: Theme.of(context).colorScheme.onSurface,
      ),
    ),
    trailing: onTap == null ? null : const Icon(Icons.edit_outlined, size: 18),
    onTap: onTap,
  );
  String _initials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    return parts.take(2).map((part) => part[0].toUpperCase()).join();
  }

  String _languageName(Locale locale) => switch (locale.languageCode) {
    'de' => 'Deutsch',
    'ar' => 'العربية',
    'hi' => 'हिन्दी',
    'kn' => 'ಕನ್ನಡ',
    'bn' => 'বাংলা',
    _ => 'English',
  };

  Future<void> _openLanguageScreen() async {
    final locale = await Navigator.of(context).push<Locale>(
      MaterialPageRoute(builder: (_) => _LanguageScreen(selected: _locale)),
    );
    if (locale != null && mounted) {
      setState(() => _locale = locale);
      widget.onLocaleChanged(locale);
    }
  }

  Future<void> _confirmSignOut() async {
    final strings = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(strings.confirmLogoutTitle),
        content: Text(strings.confirmLogoutMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(strings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(strings.confirmLogout),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) await widget.onLogout();
  }

  Future<void> _triggerCrashlyticsTest() async {
    final shouldCrash = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Send a test crash?'),
        content: const Text(
          'The app will close. Reopen it to upload the Crashlytics report.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Crash app'),
          ),
        ],
      ),
    );
    if (shouldCrash == true) FirebaseCrashlytics.instance.crash();
  }
}

class _LanguageScreen extends StatelessWidget {
  const _LanguageScreen({required this.selected});
  final Locale selected;
  static const _languages = <(String, String, String)>[
    ('en', 'English', 'English'),
    ('de', 'German', 'Deutsch'),
    ('ar', 'Arabic', 'العربية'),
    ('hi', 'Hindi', 'हिन्दी'),
    ('kn', 'Kannada', 'ಕನ್ನಡ'),
    ('bn', 'Bengali', 'বাংলা'),
  ];

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(strings.language)),
      body: ListView(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(20, 20, 20, 8),
            child: Text(strings.chooseLanguage),
          ),
          RadioGroup<Locale>(
            groupValue: selected,
            onChanged: (value) => Navigator.of(context).pop(value),
            child: Column(
              children: _languages.map((entry) {
                final locale = Locale(entry.$1);
                return RadioListTile<Locale>(
                  value: locale,
                  title: Text(entry.$2),
                  subtitle: entry.$1 == 'en' ? null : Text(entry.$3),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _EditFieldDialog extends StatefulWidget {
  const _EditFieldDialog({
    required this.title,
    required this.value,
    required this.keyboardType,
  });

  final String title;
  final String value;
  final TextInputType keyboardType;

  @override
  State<_EditFieldDialog> createState() => _EditFieldDialogState();
}

class _EditFieldDialogState extends State<_EditFieldDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        autofocus: true,
        keyboardType: widget.keyboardType,
        onSubmitted: (value) => Navigator.pop(context, value.trim()),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(strings.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _controller.text.trim()),
          child: Text(strings.save),
        ),
      ],
    );
  }
}

class _InformationPage extends StatelessWidget {
  const _InformationPage({
    required this.title,
    required this.icon,
    required this.message,
  });

  final String title;
  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title)),
    body: Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 52, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 20),
            Text(
              title,
              style: Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              message,
              style: Theme.of(context).textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    ),
  );
}
