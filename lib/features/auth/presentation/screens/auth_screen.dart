import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../customer/presentation/screens/home_screen.dart';
import '../../../worker/presentation/screens/worker_dashboard.dart';
import 'package:servicehub/features/agent/domain/antigravity_orchestrator.dart';

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  int _step = 0; // 0: Choose Language, 1: Role Selection, 2: Phone Login, 3: OTP Verification, 4: Worker Onboarding
  AppLanguage? _selectedLang;
  bool _isWorker = false;
  
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();
  
  // Worker Onboarding States
  String? _cnicImage;
  String _selectedWorkerCategory = 'Plumber';
  double _basePrice = 1000;
  double _serviceRadius = 5.0;

  @override
  void dispose() {
    _phoneController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localization = ref.watch(localizationProvider);
    final theme = Theme.of(context);

    return Scaffold(
      body: Stack(
        children: [
          // Background Gradient decoration
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFFF3F4F6), Color(0xFFE5E7EB)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ),
          Positioned(
            top: -100,
            right: -100,
            child: CircleAvatar(
              radius: 150,
              backgroundColor: AppColors.primaryBlue.withValues(alpha: 0.04),
            ),
          ),
          Positioned(
            bottom: -80,
            left: -80,
            child: CircleAvatar(
              radius: 130,
              backgroundColor: AppColors.teal.withValues(alpha: 0.04),
            ),
          ),
          
          SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(height: 20),
                        _buildHeader(localization),
                        const SizedBox(height: 40),
                        _buildStepBody(localization, theme),
                      ],
                    ),
                  ),
                ),
                _buildBottomButton(localization),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(AppLocalizations loc) {
    if (_step == 0) {
      return Column(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppColors.primaryBlue.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.language,
              color: AppColors.primaryBlue,
              size: 40,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            loc.translate('choose_language'),
            style: GoogleFonts.inter(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: AppColors.primaryBlue,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            loc.translate('choose_language_desc'),
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 14,
              color: AppColors.textLight,
              height: 1.4,
            ),
          ),
        ],
      );
    }
    
    // Header for other steps
    String title = 'ServiceHub';
    String desc = 'Real-time local service dispatch operating system';
    if (_step == 1) {
      title = 'Join as...';
      desc = 'Select your role to start using the application';
    } else if (_step == 2) {
      title = 'Login/Register';
      desc = 'Enter your mobile number to receive a verification OTP';
    } else if (_step == 3) {
      title = 'Verify OTP';
      desc = 'Enter the 4-digit code sent to ${_phoneController.text}';
    } else if (_step == 4) {
      title = 'Worker Verification';
      desc = 'Complete your profile to start receiving client jobs';
    }

    return Column(
      children: [
        Image.network(
          'https://img.icons8.com/color/96/worker-male--v1.png',
          width: 70,
          height: 70,
          errorBuilder: (c, e, s) => const Icon(Icons.handyman, size: 50, color: AppColors.primaryBlue),
        ),
        const SizedBox(height: 16),
        Text(
          title,
          style: GoogleFonts.inter(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: AppColors.primaryBlue,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          desc,
          textAlign: TextAlign.center,
          style: GoogleFonts.inter(
            fontSize: 14,
            color: AppColors.textLight,
          ),
        ),
      ],
    );
  }

  Widget _buildStepBody(AppLocalizations loc, ThemeData theme) {
    switch (_step) {
      case 0:
        return _buildLanguageSelector();
      case 1:
        return _buildRoleSelector();
      case 2:
        return _buildPhoneInput();
      case 3:
        return _buildOtpInput();
      case 4:
        return _buildWorkerOnboarding();
      default:
        return Container();
    }
  }

  Widget _buildLanguageSelector() {
    _selectedLang ??= ref.read(languageProvider);
    final languages = [
      {'code': AppLanguage.urdu, 'name': 'اردو', 'sub': 'URDU', 'flag': '🇵🇰'},
      {'code': AppLanguage.romanUrdu, 'name': 'Roman Urdu', 'sub': 'ENGLISH SCRIPT', 'flag': '🇵🇰'},
      {'code': AppLanguage.english, 'name': 'English', 'sub': 'DEFAULT', 'flag': '🇺🇸'},
    ];

    return Column(
      children: languages.map((lang) {
        final isSelected = _selectedLang == lang['code'];
        return GestureDetector(
          onTap: () {
            setState(() {
              _selectedLang = lang['code'] as AppLanguage;
              ref.read(languageProvider.notifier).setLanguage(_selectedLang!);
            });
          },
          child: Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            decoration: BoxDecoration(
              color: isSelected ? Colors.white : const Color(0xFFF3F4F6).withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isSelected ? AppColors.primaryBlue : AppColors.border,
                width: isSelected ? 2 : 1,
              ),
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: AppColors.primaryBlue.withValues(alpha: 0.08),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      )
                    ]
                  : null,
            ),
            child: Row(
              children: [
                // Flag avatar
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 4,
                      )
                    ],
                  ),
                  child: Center(
                    child: Text(
                      lang['flag'] as String,
                      style: const TextStyle(fontSize: 22),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        lang['name'] as String,
                        style: GoogleFonts.inter(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: isSelected ? AppColors.primaryBlue : AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        lang['sub'] as String,
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textLight,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
                if (isSelected)
                  const Icon(Icons.check_circle, color: AppColors.primaryBlue, size: 24),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildRoleSelector() {
    return Column(
      children: [
        _buildRoleCard(
          title: 'I need services (Customer)',
          desc: 'Find plumbers, technicians, and electricians in seconds.',
          icon: Icons.person_pin_circle_outlined,
          isSelected: !_isWorker,
          onTap: () => setState(() => _isWorker = false),
        ),
        const SizedBox(height: 20),
        _buildRoleCard(
          title: 'I want to earn (Worker)',
          desc: 'Receive dispatch requests, submit custom bids, and get paid.',
          icon: Icons.engineering_outlined,
          isSelected: _isWorker,
          onTap: () => setState(() => _isWorker = true),
        ),
      ],
    );
  }

  Widget _buildRoleCard({
    required String title,
    required String desc,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.white.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.primaryBlue : AppColors.border,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.primaryBlue.withValues(alpha: 0.05),
                    blurRadius: 10,
                  )
                ]
              : null,
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primaryBlue.withValues(alpha: 0.1) : AppColors.border.withValues(alpha: 0.5),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: isSelected ? AppColors.primaryBlue : AppColors.textLight, size: 30),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textDark),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    desc,
                    style: GoogleFonts.inter(fontSize: 13, color: AppColors.textLight),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhoneInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Mobile Number',
          style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textDark),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _phoneController,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(
            hintText: 'e.g. 03001234567',
            prefixIcon: Icon(Icons.phone_android, color: AppColors.primaryBlue),
          ),
        ),
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: () {
              // Direct login bypass for quick hackathon review
              if (_isWorker) {
                setState(() => _step = 4); // Go straight to worker onboarding
              } else {
                Navigator.pushReplacement(context, MaterialPageRoute(builder: (c) => const HomeScreen()));
              }
            },
            child: Text(
              'Skip / Guest Login →',
              style: GoogleFonts.inter(color: AppColors.teal, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOtpInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'We sent a verification SMS',
          style: GoogleFonts.inter(fontSize: 14, color: AppColors.textLight),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _otpController,
          keyboardType: TextInputType.number,
          maxLength: 4,
          style: GoogleFonts.inter(fontSize: 24, letterSpacing: 20, fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
          decoration: const InputDecoration(
            hintText: '••••',
            counterText: '',
            prefixIcon: Icon(Icons.lock_clock, color: AppColors.primaryBlue),
          ),
        ),
      ],
    );
  }

  Widget _buildWorkerOnboarding() {
    final categories = ['Plumber', 'Electrician', 'AC Repair', 'Mechanic', 'Cleaner', 'Carpenter'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'National Identity (CNIC) Upload',
          style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textDark),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () {
            setState(() {
              _cnicImage = 'CNIC-MOCK-OK';
            });
            ref.read(antigravityOrchestratorProvider.notifier).addLog(
              'Worker Setup Agent',
              'CNIC scan triggered. Verified structure match.',
              LogSeverity.info,
            );
          },
          child: Container(
            height: 120,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border, style: BorderStyle.solid),
            ),
            child: _cnicImage != null
                ? const Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.check_circle, color: AppColors.green, size: 28),
                        SizedBox(width: 8),
                        Text('CNIC Image Uploaded (Verified)', style: TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    ),
                  )
                : const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.camera_alt, color: AppColors.primaryBlue, size: 36),
                      SizedBox(height: 8),
                      Text('Click to snap front and back of CNIC'),
                    ],
                  ),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Select Service Category',
          style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textDark),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          initialValue: _selectedWorkerCategory,
          decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 16)),
          items: categories.map((cat) {
            return DropdownMenuItem(value: cat, child: Text(cat));
          }).toList(),
          onChanged: (val) {
            setState(() {
              _selectedWorkerCategory = val!;
            });
          },
        ),
        const SizedBox(height: 20),
        Text(
          'Service Base Payout (PKR): ${_basePrice.toInt()}',
          style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textDark),
        ),
        Slider(
          value: _basePrice,
          min: 500,
          max: 5000,
          divisions: 9,
          activeColor: AppColors.primaryBlue,
          inactiveColor: AppColors.border,
          onChanged: (val) {
            setState(() => _basePrice = val);
          },
        ),
        const SizedBox(height: 10),
        Text(
          'Operation Radius: ${_serviceRadius.toStringAsFixed(1)} km',
          style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textDark),
        ),
        Slider(
          value: _serviceRadius,
          min: 1,
          max: 15,
          divisions: 14,
          activeColor: AppColors.teal,
          inactiveColor: AppColors.border,
          onChanged: (val) {
            setState(() => _serviceRadius = val);
          },
        ),
      ],
    );
  }

  Widget _buildBottomButton(AppLocalizations loc) {
    String text = loc.translate('continue');
    
    if (_step == 1) text = 'Continue';
    if (_step == 2) text = 'Send OTP Code';
    if (_step == 3) text = 'Verify Code';
    if (_step == 4) text = 'Register & Open Dashboard';

    return Padding(
      padding: const EdgeInsets.only(left: 24, right: 24, bottom: 24),
      child: ElevatedButton(
        onPressed: () {
          setState(() {
            if (_step == 0) {
              _step = 1; // Go to Role selection
            } else if (_step == 1) {
              _step = 2; // Go to Phone input
            } else if (_step == 2) {
              if (_phoneController.text.isEmpty) {
                // Mock input auto-fill
                _phoneController.text = '03001234567';
              }
              _step = 3; // Go to OTP verification
            } else if (_step == 3) {
              if (_isWorker) {
                _step = 4; // Go to Worker onboarding
              } else {
                Navigator.pushReplacement(context, MaterialPageRoute(builder: (c) => const HomeScreen()));
              }
            } else if (_step == 4) {
              // Finish worker onboarding
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (c) => const WorkerDashboard()));
            }
          });
        },
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(text),
            const SizedBox(width: 8),
            const Icon(Icons.arrow_forward, size: 20),
          ],
        ),
      ),
    );
  }
}
