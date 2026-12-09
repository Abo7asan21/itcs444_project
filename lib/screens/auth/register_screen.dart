import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../models/cafe_branch.dart';
import '../../models/user_profile.dart';
import '../../services/auth_service.dart';
import '../../services/cafe_repository.dart';
import '../../widgets/image_picker_bottom_sheet.dart';
import '../../widgets/user_avatar.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  // Common field controllers
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  // Role selection state
  UserRole _selectedRole = UserRole.customer;

  // Customer specific field
  String _selectedBrewStyle = 'V60 Pour-over';
  final List<String> _brewStyles = [
    'V60 Pour-over',
    'Espresso',
    'Spanish Latte',
    'Cold Brew',
    'Aeropress',
  ];

  // Owner specific fields
  final _cafeNameController = TextEditingController();
  String _selectedNeighborhood = 'Seef';
  final List<String> _neighborhoods = [
    'Seef',
    'Adliya',
    'Saar',
    'Zallaq',
    'Juffair',
    'Riffa',
  ];

  bool _obscurePassword = true;
  bool _isLoading = false;
  String _profileImageUrl = '';

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _cafeNameController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    // Build new UserProfile based on role
    final newId = 'user_${DateTime.now().millisecondsSinceEpoch}';
    final branchId = _selectedRole == UserRole.cafeOwner
        ? 'cafe_${DateTime.now().millisecondsSinceEpoch}'
        : null;
    final profile = UserProfile(
      id: newId,
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      phone: _phoneController.text.trim(),
      role: _selectedRole,
      profileImageUrl: _profileImageUrl,
      preferredBrew: _selectedBrewStyle,
      managedCafeName: _selectedRole == UserRole.cafeOwner
          ? _cafeNameController.text.trim()
          : null,
      managedNeighborhood: _selectedRole == UserRole.cafeOwner
          ? _selectedNeighborhood
          : null,
      managedCafeId: branchId,
    );

    // For cafe owners, create the branch document FIRST so the profile never
    // ends up pointing at a cafe that failed to save.
    if (_selectedRole == UserRole.cafeOwner && branchId != null) {
      final newBranch = CafeBranch(
        id: branchId,
        name: _cafeNameController.text.trim(),
        neighborhood: _selectedNeighborhood,
        address: '$_selectedNeighborhood District, Bahrain',
        openingHours: '07:00 AM - 11:00 PM',
        seatingCapacity: 50,
        spanishLattePrice: 2.200,
        espressoPrice: 1.300,
        v60Price: 2.400,
        wifiSpeedTier: 'Fast (80 Mbps)',
        hasPowerOutlets: true,
        noiseLevel: 'Moderate',
        hasOutdoorSeating: true,
        hasParking: true,
        // New branches start unrated; the rating updates as reviews arrive.
        rating: 0.0,
        imageUrls: const [
          'https://images.unsplash.com/photo-1554118811-1e0d58224f24?w=800',
        ],
        categoryTags: const ['Specialty V60', 'Open Late'],
      );
      try {
        await CafeRepository().createCafe(newBranch);
      } catch (e) {
        if (mounted) {
          setState(() => _isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Could not create the cafe branch: $e'),
              backgroundColor: AppTheme.alertRed,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
        return;
      }
    }

    final success = await AuthService().register(
      profile,
      _passwordController.text,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Account created successfully as ${_selectedRole.displayName}!',
          ),
          backgroundColor: AppTheme.primaryCaramel,
          behavior: SnackBarBehavior.floating,
        ),
      );
      // Pop register screen so main auth listener routes user to their dashboard
      Navigator.of(context).pop();
    } else {
      // Registration failed: clean up the branch document created above so
      // Firestore does not keep an orphaned cafe.
      if (_selectedRole == UserRole.cafeOwner && branchId != null) {
        try {
          await CafeRepository().deleteCafe(branchId);
        } catch (_) {}
      }
      final errorMsg = AuthService().lastErrorMessage ??
          'Email is already registered. Please sign in or use another email.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMsg),
          backgroundColor: AppTheme.alertRed,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Account'),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(22),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Join RoastRadar Bahrain',
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Select your profile role to personalize your experience.',
                          style: theme.textTheme.bodySmall,
                        ),
                        const SizedBox(height: 16),

                        // Default Guest Avatar + Optional Photo Picker
                        Center(
                          child: Column(
                            children: [
                              UserAvatar(
                                imageUrl: _profileImageUrl,
                                radius: 36,
                                isEditable: true,
                                onEditTap: () {
                                  showImagePickerSheet(context, (pickedPath) {
                                    setState(() => _profileImageUrl = pickedPath);
                                  });
                                },
                              ),
                              const SizedBox(height: 6),
                              TextButton(
                                style: TextButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                                  minimumSize: Size.zero,
                                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                ),
                                onPressed: () {
                                  showImagePickerSheet(context, (pickedPath) {
                                    setState(() => _profileImageUrl = pickedPath);
                                  });
                                },
                                child: Text(
                                  _profileImageUrl.isEmpty ? 'Add Photo' : 'Change Photo',
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Role Selector SegmentedButton
                        SegmentedButton<UserRole>(
                          segments: const [
                            ButtonSegment<UserRole>(
                              value: UserRole.customer,
                              label: Text('Coffee Explorer'),
                              icon: Icon(Icons.person_pin_rounded),
                            ),
                            ButtonSegment<UserRole>(
                              value: UserRole.cafeOwner,
                              label: Text('Cafe Owner'),
                              icon: Icon(Icons.storefront_rounded),
                            ),
                          ],
                          selected: {_selectedRole},
                          onSelectionChanged: (Set<UserRole> newSelection) {
                            setState(() {
                              _selectedRole = newSelection.first;
                            });
                          },
                          style: ButtonStyle(
                            backgroundColor: WidgetStateProperty.resolveWith<Color>((states) {
                              if (states.contains(WidgetState.selected)) {
                                return AppTheme.primaryCaramel;
                              }
                              return Colors.transparent;
                            }),
                            foregroundColor: WidgetStateProperty.resolveWith<Color>((states) {
                              if (states.contains(WidgetState.selected)) {
                                return Colors.white;
                              }
                              return AppTheme.deepEspresso;
                            }),
                          ),
                        ),

                        const SizedBox(height: 20),

                        // Common Field: Full Name
                        TextFormField(
                          controller: _nameController,
                          decoration: const InputDecoration(
                            labelText: 'Full Name',
                            hintText: 'e.g. Salem Al-Haddad',
                            prefixIcon: Icon(Icons.badge_outlined, color: AppTheme.primaryCaramel),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Full name is required';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),

                        // Common Field: Contact Email
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                            labelText: 'Contact Email',
                            hintText: 'e.g. name@domain.bh',
                            prefixIcon: Icon(Icons.email_outlined, color: AppTheme.primaryCaramel),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Email is required';
                            }
                            final regex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
                            if (!regex.hasMatch(value.trim())) {
                              return 'Enter a valid email address';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),

                        // Common Field: Phone Number (8 digits)
                        TextFormField(
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          decoration: const InputDecoration(
                            labelText: 'Phone Number (Bahrain)',
                            hintText: '8 digits, e.g. 39123456',
                            prefixIcon: Icon(Icons.phone_outlined, color: AppTheme.primaryCaramel),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Phone number is required';
                            }
                            final regex = RegExp(r'^\d{8}$');
                            if (!regex.hasMatch(value.trim())) {
                              return 'Phone must be exactly 8 digits';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),

                        // Common Field: Password
                        TextFormField(
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          decoration: InputDecoration(
                            labelText: 'Password',
                            hintText: 'Min 6 characters',
                            prefixIcon: const Icon(Icons.lock_outline, color: AppTheme.primaryCaramel),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                                color: AppTheme.textMuted,
                              ),
                              onPressed: () {
                                setState(() {
                                  _obscurePassword = !_obscurePassword;
                                });
                              },
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Password is required';
                            }
                            if (value.length < 6) {
                              return 'Password must be at least 6 characters';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),

                        // Common Field: Confirm Password
                        TextFormField(
                          controller: _confirmPasswordController,
                          obscureText: _obscurePassword,
                          decoration: InputDecoration(
                            labelText: 'Confirm Password',
                            prefixIcon: const Icon(Icons.lock_reset_outlined, color: AppTheme.primaryCaramel),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                                color: AppTheme.textMuted,
                              ),
                              onPressed: () {
                                setState(() {
                                  _obscurePassword = !_obscurePassword;
                                });
                              },
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please confirm your password';
                            }
                            if (value != _passwordController.text) {
                              return 'Passwords do not match';
                            }
                            return null;
                          },
                        ),

                        const SizedBox(height: 16),
                        const Divider(),
                        const SizedBox(height: 8),

                        // Dynamic Role-Specific Fields
                        if (_selectedRole == UserRole.customer) ...[
                          Text(
                            'Coffee Preferences',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppTheme.deepEspresso,
                            ),
                          ),
                          const SizedBox(height: 10),
                          DropdownButtonFormField<String>(
                            initialValue: _selectedBrewStyle,
                            decoration: const InputDecoration(
                              labelText: 'Favorite Brew Style',
                              prefixIcon: Icon(Icons.local_cafe_outlined, color: AppTheme.primaryCaramel),
                            ),
                            items: _brewStyles.map((style) {
                              return DropdownMenuItem(
                                value: style,
                                child: Text(style),
                              );
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) {
                                setState(() => _selectedBrewStyle = val);
                              }
                            },
                          ),
                        ] else ...[
                          Text(
                            'Cafe Branch Details',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppTheme.deepEspresso,
                            ),
                          ),
                          const SizedBox(height: 10),
                          TextFormField(
                            controller: _cafeNameController,
                            decoration: const InputDecoration(
                              labelText: 'Cafe Branch Name',
                              hintText: 'e.g. Roast Craft, The Dot',
                              prefixIcon: Icon(Icons.store_outlined, color: AppTheme.primaryCaramel),
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Cafe branch name is required';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 14),
                          DropdownButtonFormField<String>(
                            initialValue: _selectedNeighborhood,
                            decoration: const InputDecoration(
                              labelText: 'Branch Neighborhood',
                              prefixIcon: Icon(Icons.location_on_outlined, color: AppTheme.primaryCaramel),
                            ),
                            items: _neighborhoods.map((area) {
                              return DropdownMenuItem(
                                value: area,
                                child: Text(area),
                              );
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) {
                                setState(() => _selectedNeighborhood = val);
                              }
                            },
                          ),
                        ],

                        const SizedBox(height: 24),

                        // Submit Button
                        ElevatedButton(
                          onPressed: _isLoading ? null : _handleRegister,
                          child: _isLoading
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                  ),
                                )
                              : const Text('Create Account'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
