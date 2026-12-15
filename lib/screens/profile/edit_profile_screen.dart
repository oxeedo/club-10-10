import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:image_picker/image_picker.dart';
import 'package:toastification/toastification.dart';
import '../../providers/auth_provider.dart';
import '../../services/profile_service.dart';
import '../../theme/app_theme.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _profileService = ProfileService();
  bool _isSaving = false;

  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _bioController;
  late TextEditingController _linkedinController;
  late TextEditingController _twitterController;
  late TextEditingController _facebookController;
  late TextEditingController _youtubeController;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().user;
    _nameController = TextEditingController(text: user?.name);
    _emailController = TextEditingController(text: user?.email);
    _phoneController = TextEditingController(text: user?.phone);
    _bioController = TextEditingController(text: user?.bio);
    _linkedinController = TextEditingController(text: user?.linkedin);
    _twitterController = TextEditingController(text: user?.twitter);
    _facebookController = TextEditingController(text: user?.facebook);
    _youtubeController = TextEditingController(text: user?.youtube);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _bioController.dispose();
    _linkedinController.dispose();
    _twitterController.dispose();
    _facebookController.dispose();
    _youtubeController.dispose();
    super.dispose();
  }

  Future<void> _pickAndUploadImage() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery);
    if (!mounted) return;

    if (image != null) {
      toastification.show(
        context: context,
        title: const Text('Uploading...'),
        autoCloseDuration: const Duration(seconds: 2),
      );

      try {
        await _profileService.uploadProfilePhoto(image.path);
        if (!mounted) return;
        if (mounted) {
          await context.read<AuthProvider>().loadUser();
          if (!mounted) return;
          toastification.show(
            context: context,
            title: const Text('Avatar updated!'),
            type: ToastificationType.success,
            autoCloseDuration: const Duration(seconds: 3),
          );
        }
      } catch (e) {
        if (mounted) {
          toastification.show(
            context: context,
            title: Text('Error: $e'),
            type: ToastificationType.error,
            autoCloseDuration: const Duration(seconds: 3),
          );
        }
      }
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
        await _profileService.updateProfile(
          name: _nameController.text,
          email: _emailController.text,
          phone: _phoneController.text,
          bio: _bioController.text,
          linkedin: _linkedinController.text,
          twitter: _twitterController.text,
          facebook: _facebookController.text,
          youtube: _youtubeController.text,
        );
        if (!mounted) return;

      if (mounted) {
        await context.read<AuthProvider>().loadUser();
        if (!mounted) return;
        toastification.show(
          context: context,
          title: const Text('Profile updated successfully!'),
          type: ToastificationType.success,
          autoCloseDuration: const Duration(seconds: 3),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        toastification.show(
          context: context,
          title: Text('Error: $e'),
          type: ToastificationType.error,
          autoCloseDuration: const Duration(seconds: 3),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;

    return Scaffold(
      backgroundColor: AppTheme.getBackgroundColor(context),
      appBar: AppBar(
        title: Text('Edit Profile', style: TextStyle(color: AppTheme.getTextColor(context), fontWeight: FontWeight.bold)),
        backgroundColor: AppTheme.getCardColor(context),
        elevation: 0,
        actions: [
          if (_isSaving)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Center(child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))),
            )
          else
            TextButton(
              onPressed: _saveProfile,
              child: const Text('Save', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Avatar Section
              Center(
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 60,
                      backgroundColor: AppTheme.getBackgroundColor(context),
                      backgroundImage: user?.profilePhotoUrl != null
                          ? NetworkImage(user!.profilePhotoUrl!)
                          : null,
                      child: user?.profilePhotoUrl == null
                          ? HugeIcon(icon: HugeIcons.strokeRoundedUser, color: AppTheme.getTextColor(context).withValues(alpha: 0.3), size: 40)
                          : null,
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: GestureDetector(
                        onTap: _pickAndUploadImage,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: const BoxDecoration(
                            color: AppTheme.primary,
                            shape: BoxShape.circle,
                          ),
                          child: const HugeIcon(icon: HugeIcons.strokeRoundedCamera01, color: Colors.white, size: 20),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),

              // Basic Info
              _buildSectionTitle('Basic Information'),
              _buildTextField(
                controller: _nameController,
                label: 'Full Name',
                icon: HugeIcons.strokeRoundedUser,
                validator: (val) => val == null || val.isEmpty ? 'Name is required' : null,
              ),
              const SizedBox(height: 16),
              _buildTextField(
                controller: _emailController,
                label: 'Email Address',
                icon: HugeIcons.strokeRoundedMail01,
                keyboardType: TextInputType.emailAddress,
                validator: (val) => val == null || val.isEmpty ? 'Email is required' : null,
              ),
              const SizedBox(height: 16),
              _buildTextField(
                controller: _phoneController,
                label: 'Phone Number',
                icon: HugeIcons.strokeRoundedTelephone,
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 16),
              _buildTextField(
                controller: _bioController,
                label: 'Bio',
                icon: HugeIcons.strokeRoundedBook02,
                maxLines: 3,
              ),

              const SizedBox(height: 30),

              // Social Links
              _buildSectionTitle('Social Links'),
              _buildTextField(
                controller: _linkedinController,
                label: 'LinkedIn URL',
                icon: HugeIcons.strokeRoundedLinkedin01,
                hint: 'https://linkedin.com/in/username',
              ),
              const SizedBox(height: 16),
              _buildTextField(
                controller: _twitterController,
                label: 'Twitter URL',
                icon: HugeIcons.strokeRoundedTwitter,
                hint: 'https://twitter.com/username',
              ),
              const SizedBox(height: 16),
              _buildTextField(
                controller: _facebookController,
                label: 'Facebook URL',
                icon: HugeIcons.strokeRoundedFacebook01,
                hint: 'https://facebook.com/username',
              ),
              const SizedBox(height: 16),
              _buildTextField(
                controller: _youtubeController,
                label: 'YouTube URL',
                icon: HugeIcons.strokeRoundedYoutube,
                hint: 'https://youtube.com/@channel',
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 12),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title,
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.getTextColor(context)),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required dynamic icon,
    String? hint,
    int maxLines = 1,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Padding(
          padding: const EdgeInsets.all(12),
          child: HugeIcon(icon: icon, color: AppTheme.getTextColor(context).withValues(alpha: 0.4), size: 20),
        ),
      ),
    );
  }
}
