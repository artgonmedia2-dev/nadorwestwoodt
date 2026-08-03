import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nador_mobile/presentation/blocs/auth/auth_bloc.dart';
import 'package:nador_mobile/presentation/blocs/product/product_bloc.dart';
import 'package:nador_mobile/presentation/blocs/language/language_bloc.dart';
import 'package:nador_mobile/core/utils/biometric_auth_service.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:nador_mobile/core/constants/app_constants.dart';
import 'package:nador_mobile/l10n/app_localizations.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isBiometricEnabled = false;
  final _biometricService = BiometricAuthService();
  final _secureStorage = const FlutterSecureStorage();

  @override
  void initState() {
    super.initState();
    _checkBiometricStatus();
  }

  Future<void> _checkBiometricStatus() async {
    final value = await _secureStorage.read(key: 'biometric_enabled');
    setState(() {
      _isBiometricEnabled = value == 'true';
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (GoRouter.of(context).canPop()) {
          context.pop();
        } else {
          context.go('/home');
        }
      },
      child: Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context)!.my_profile)),
      body: BlocConsumer<AuthBloc, AuthState>(
          listener: (context, state) {
            // If user becomes unauthenticated, redirect to login
            if (state is AuthUnauthenticated) {
              context.go('/login');
            }
          },
          builder: (context, state) {
            // ── Authenticated: show profile ──
            if (state is AuthAuthenticated) {
            final user = state.user;
            return SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const Center(
                    child: CircleAvatar(
                      radius: 50,
                      backgroundColor: Color(0xFF4B3621),
                      child: Icon(Icons.person, size: 50, color: Colors.white),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(user.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  Text(user.email, style: TextStyle(color: Colors.grey.shade600)),
                  const SizedBox(height: 40),
                  _buildProfileItem(Icons.picture_as_pdf_outlined, AppLocalizations.of(context)!.my_quotes, () => context.push('/orders')),
                  _buildProfileItem(Icons.favorite_outline, AppLocalizations.of(context)!.my_favorites, () => context.push('/wishlist')),
                  _buildProfileItem(Icons.article_outlined, AppLocalizations.of(context)!.our_blogs, () => context.push('/blogs')),
                  const Divider(height: 32),
                  SwitchListTile(
                    title: Text(AppLocalizations.of(context)!.biometric_auth, style: const TextStyle(fontWeight: FontWeight.w500)),
                    subtitle: Text(AppLocalizations.of(context)!.biometric_subtitle, style: const TextStyle(fontSize: 12)),
                    secondary: const Icon(Icons.fingerprint),
                    value: _isBiometricEnabled,
                    activeThumbColor: const Color(0xFF4B3621),
                    onChanged: (val) async {
                      final messenger = ScaffoldMessenger.of(context);
                      if (val) {
                        // Check if device supports biometrics first
                        final canAuth = await _biometricService.isBiometricAvailable();
                        if (!canAuth && mounted) {
                          messenger.showSnackBar(
                            const SnackBar(content: Text('Le matériel biométrique n\'est pas disponible sur cet appareil.')),
                          );
                          return;
                        }

                        // Authenticate before enabling
                        final success = await _biometricService.authenticate();
                        if (success) {
                          await _secureStorage.write(key: 'biometric_enabled', value: 'true');
                          setState(() => _isBiometricEnabled = true);
                        }
                      } else {
                        await _secureStorage.write(key: 'biometric_enabled', value: 'false');
                        setState(() => _isBiometricEnabled = false);
                      }
                    },
                  ),
                  _buildProfileItem(Icons.notifications_none, AppLocalizations.of(context)!.notifications, () => context.push('/notifications')),
                  _buildProfileItem(Icons.language, AppLocalizations.of(context)!.language, () => _showLanguagePicker(context)),
                  _buildProfileItem(Icons.help_outline, AppLocalizations.of(context)!.help_center, _launchHelpCenter),

                  const Divider(height: 32),
                  Padding(
                    padding: const EdgeInsets.only(left: 16, bottom: 8),
                    child: Align(
                      alignment: Alignment.centerLeft,
                    child: Text(AppLocalizations.of(context)!.our_company, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.grey)),
                    ),
                  ),
                  _buildProfileItem(
                    Icons.location_on_outlined,
                    'Nador Westwood',
                    () async {
                      final Uri googleMapsUrl = Uri.parse('https://www.google.com/maps/search/?api=1&query=parc+industriel+Selouane+D10+Lot+1,2+et+3+Nador+62700');
                      if (await canLaunchUrl(googleMapsUrl)) {
                        await launchUrl(googleMapsUrl, mode: LaunchMode.externalApplication);
                      } else {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Impossible d\'ouvrir Google Maps')),
                          );
                        }
                      }
                    },
                    subtitle: 'Parc industriel Selouane D10 Lot 1,2 et 3 Nador 62700',
                  ),
                  const SizedBox(height: 24),
                  _buildProfileItem(Icons.logout, AppLocalizations.of(context)!.logout, () {
                    context.read<AuthBloc>().add(AuthLogoutRequested());
                    context.go('/login');
                  }, isDestructive: true),
                ],
              ),
            );
          }

          // ── Loading: show spinner (but with timeout protection) ──
          if (state is AuthLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          // ── Error or Unauthenticated: show message with action ──
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.account_circle_outlined, size: 80, color: Colors.grey.shade400),
                  const SizedBox(height: 24),
                  Text(
                    state is AuthFailure
                        ? 'Erreur de chargement du profil'
                        : 'Veuillez vous connecter',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    state is AuthFailure
                        ? state.message
                        : 'Connectez-vous pour accéder à votre profil.',
                    style: TextStyle(color: Colors.grey.shade600),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 32),
                  if (state is AuthFailure)
                    OutlinedButton.icon(
                      onPressed: () => context.read<AuthBloc>().add(AuthCheckRequested()),
                      icon: const Icon(Icons.refresh),
                      label: const Text('Réessayer'),
                    ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () async {
                      // Purge token to ensure AuthGuard allows accessing the /login route
                      const storage = FlutterSecureStorage();
                      await storage.delete(key: AppConstants.tokenKey);
                      if (context.mounted) {
                        context.go('/login');
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4B3621),
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Se connecter'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
      ),
    );
  }

  Widget _buildProfileItem(IconData icon, String title, VoidCallback onTap, {bool isDestructive = false, String? subtitle}) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: isDestructive ? Colors.red : Colors.black87),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: FontWeight.w500,
          color: isDestructive ? Colors.red : Colors.black87,
        ),
      ),
      subtitle: subtitle != null ? Text(subtitle, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)) : null,
      trailing: const Icon(Icons.chevron_right, size: 20),
      contentPadding: const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
    );
  }



  Future<void> _launchHelpCenter() async {
    final Uri emailLaunchUri = Uri(
      scheme: 'mailto',
      path: 'contact@nadorwestwood.com',
      query: 'subject=Demande d\'assistance depuis l\'application mobile',
    );
    try {
      if (await canLaunchUrl(emailLaunchUri)) {
        await launchUrl(emailLaunchUri);
      } else {
        await launchUrl(Uri.parse('https://nadorwestwood.com'), mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Impossible d\'ouvrir l\'application de messagerie.')),
        );
      }
    }
  }

  void _showLanguagePicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (bottomSheetContext) {
        return BlocBuilder<LanguageBloc, LanguageState>(
          builder: (context, state) {
            final currentCode = state.locale.languageCode;
            return Container(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Choisir la langue', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 24),
                  ListTile(
                    title: const Text('Français'),
                    trailing: currentCode == 'fr' ? const Icon(Icons.check, color: Color(0xFF4B3621)) : null,
                    onTap: () {
                      context.read<LanguageBloc>().add(ChangeLanguage('fr'));
                      Navigator.pop(bottomSheetContext);
                    },
                  ),
                  ListTile(
                    title: const Text('العربية'),
                    trailing: currentCode == 'ar' ? const Icon(Icons.check, color: Color(0xFF4B3621)) : null,
                    onTap: () {
                      context.read<LanguageBloc>().add(ChangeLanguage('ar'));
                      Navigator.pop(bottomSheetContext);
                    },
                  ),
                  ListTile(
                    title: const Text('English'),
                    trailing: currentCode == 'en' ? const Icon(Icons.check, color: Color(0xFF4B3621)) : null,
                    onTap: () {
                      context.read<LanguageBloc>().add(ChangeLanguage('en'));
                      Navigator.pop(bottomSheetContext);
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

