import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:toastification/toastification.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import '../../providers/auth_provider.dart';
import '../../theme/app_theme.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  int _currentStep = 0;
  final _formKeys = [
    GlobalKey<FormState>(),
    GlobalKey<FormState>(),
    GlobalKey<FormState>(),
  ];

  // Step 1: Personal Info
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  // Step 2: Professional Details
  final _bioController = TextEditingController();
  final _yearsExperienceController = TextEditingController();
  final _specializationController = TextEditingController();
  final _previousExperienceController = TextEditingController();

  // Step 3: Education & Documents
  final _highestDegreeController = TextEditingController();
  final _fieldOfStudyController = TextEditingController();
  final _certificationsController = TextEditingController();
  File? _profilePhoto;
  File? _resume;

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _termsAccepted = false;

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _bioController.dispose();
    _yearsExperienceController.dispose();
    _specializationController.dispose();
    _previousExperienceController.dispose();
    _highestDegreeController.dispose();
    _fieldOfStudyController.dispose();
    _certificationsController.dispose();
    super.dispose();
  }

  Future<void> _pickProfilePhoto() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _profilePhoto = File(image.path);
      });
    }
  }

  Future<void> _pickResume() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'doc', 'docx'],
    );

    if (result != null) {
      setState(() {
        _resume = File(result.files.single.path!);
      });
    }
  }

  void _submitForm() async {
    if (!_formKeys[2].currentState!.validate()) return;
    
    if (_profilePhoto == null) {
      _showError('Profile photo is required');
      return;
    }
    
    if (_resume == null) {
      _showError('Resume document is required');
      return;
    }

    if (!_termsAccepted) {
      _showError('You must accept the terms and conditions');
      return;
    }

    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    final fields = {
      'first_name': _firstNameController.text.trim(),
      'last_name': _lastNameController.text.trim(),
      'email': _emailController.text.trim(),
      'phone': _phoneController.text.trim(),
      'password': _passwordController.text,
      'password_confirmation': _confirmPasswordController.text,
      'bio': _bioController.text.trim(),
      'years_experience': _yearsExperienceController.text.trim(),
      'specialization': _specializationController.text.trim(),
      'previous_experience': _previousExperienceController.text.trim(),
      'highest_degree': _highestDegreeController.text.trim(),
      'field_of_study': _fieldOfStudyController.text.trim(),
      'certifications': _certificationsController.text.trim(),
    };

    final result = await authProvider.register(
      fields,
      profilePhotoPath: _profilePhoto!.path,
      resumePath: _resume!.path,
    );

    if (!mounted) return;

    if (result['success']) {
      toastification.show(
        context: context,
        type: ToastificationType.success,
        title: const Text('Application Submitted'),
        description: Text(result['message'] ?? 'Successfully registered!'),
        autoCloseDuration: const Duration(seconds: 4),
      );
      Navigator.pop(context); // Go back to login
    } else {
      _showError(result['message'] ?? 'Registration failed');
    }
  }

  void _showError(String message) {
    toastification.show(
      context: context,
      type: ToastificationType.error,
      title: const Text('Error'),
      description: Text(message),
      autoCloseDuration: const Duration(seconds: 4),
    );
  }

  Widget _buildStep1() {
    return Form(
      key: _formKeys[0],
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _firstNameController,
                  decoration: const InputDecoration(labelText: 'First Name'),
                  validator: (v) => v!.isEmpty ? 'Required' : null,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: TextFormField(
                  controller: _lastNameController,
                  decoration: const InputDecoration(labelText: 'Last Name'),
                  validator: (v) => v!.isEmpty ? 'Required' : null,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'Email Address'),
            validator: (v) => !v!.contains('@') ? 'Invalid email' : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(labelText: 'Phone Number'),
            validator: (v) => v!.isEmpty ? 'Required' : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _passwordController,
            obscureText: _obscurePassword,
            decoration: InputDecoration(
              labelText: 'Password',
              border: const OutlineInputBorder(),
              suffixIcon: IconButton(
                icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility),
                onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
              ),
            ),
            validator: (v) => v!.length < 8 ? 'Min 8 characters' : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _confirmPasswordController,
            obscureText: _obscureConfirmPassword,
            decoration: InputDecoration(
              labelText: 'Confirm Password',
              border: const OutlineInputBorder(),
              suffixIcon: IconButton(
                icon: Icon(_obscureConfirmPassword ? Icons.visibility_off : Icons.visibility),
                onPressed: () => setState(() => _obscureConfirmPassword = !_obscureConfirmPassword),
              ),
            ),
            validator: (v) => v != _passwordController.text ? 'Passwords do not match' : null,
          ),
        ],
      ),
    );
  }

  Widget _buildStep2() {
    return Form(
      key: _formKeys[1],
      child: Column(
        children: [
          TextFormField(
            controller: _specializationController,
            decoration: const InputDecoration(labelText: 'Specialization (e.g. Web Development)'),
            validator: (v) => v!.isEmpty ? 'Required' : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _yearsExperienceController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Years of Experience'),
            validator: (v) => v!.isEmpty ? 'Required' : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _bioController,
            maxLines: 3,
            decoration: const InputDecoration(labelText: 'Short Bio'),
            validator: (v) => v!.isEmpty ? 'Required' : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _previousExperienceController,
            maxLines: 3,
            decoration: const InputDecoration(labelText: 'Previous Teaching Experience'),
            validator: (v) => v!.isEmpty ? 'Required' : null,
          ),
        ],
      ),
    );
  }

  Widget _buildStep3() {
    return Form(
      key: _formKeys[2],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _highestDegreeController,
            decoration: const InputDecoration(labelText: 'Highest Degree'),
            validator: (v) => v!.isEmpty ? 'Required' : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _fieldOfStudyController,
            decoration: const InputDecoration(labelText: 'Field of Study'),
            validator: (v) => v!.isEmpty ? 'Required' : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _certificationsController,
            decoration: const InputDecoration(labelText: 'Certifications (Optional)'),
          ),
          const SizedBox(height: 24),
          
          // Profile Photo Picker
          OutlinedButton.icon(
            onPressed: _pickProfilePhoto,
            icon: const Icon(Icons.person),
            label: Text(_profilePhoto != null ? 'Change Profile Photo' : 'Upload Profile Photo *'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              side: BorderSide(color: _profilePhoto != null ? Colors.green : AppTheme.getTextColor(context).withValues(alpha: 0.2)),
            ),
          ),
          if (_profilePhoto != null)
            Padding(
              padding: const EdgeInsets.only(top: 8.0),
              child: Text('Selected: ${_profilePhoto!.path.split('/').last}', style: const TextStyle(color: Colors.green, fontSize: 12)),
            ),
          const SizedBox(height: 16),

          // Resume Picker
          OutlinedButton.icon(
            onPressed: _pickResume,
            icon: const Icon(Icons.upload_file),
            label: Text(_resume != null ? 'Change Resume' : 'Upload Resume (PDF/DOC) *'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              side: BorderSide(color: _resume != null ? Colors.green : AppTheme.getTextColor(context).withValues(alpha: 0.2)),
            ),
          ),
          if (_resume != null)
            Padding(
              padding: const EdgeInsets.only(top: 8.0),
              child: Text('Selected: ${_resume!.path.split('/').last}', style: const TextStyle(color: Colors.green, fontSize: 12)),
            ),
          
          const SizedBox(height: 24),
          CheckboxListTile(
            title: const Text('I accept the terms and conditions'),
            value: _termsAccepted,
            onChanged: (val) {
              setState(() {
                _termsAccepted = val ?? false;
              });
            },
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: EdgeInsets.zero,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<AuthProvider>().isLoading;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Become an Instructor'),
        elevation: 0,
      ),
      body: SafeArea(
        child: Stepper(
          type: StepperType.horizontal,
          currentStep: _currentStep,
          onStepContinue: () {
            if (_formKeys[_currentStep].currentState!.validate()) {
              if (_currentStep < 2) {
                setState(() {
                  _currentStep += 1;
                });
              } else {
                _submitForm();
              }
            }
          },
          onStepCancel: () {
            if (_currentStep > 0) {
              setState(() {
                _currentStep -= 1;
              });
            } else {
              Navigator.pop(context);
            }
          },
          controlsBuilder: (context, details) {
            return Padding(
              padding: const EdgeInsets.only(top: 32.0),
              child: Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: isLoading ? null : details.onStepContinue,
                      
                      child: isLoading && _currentStep == 2
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : Text(_currentStep == 2 ? 'Submit Application' : 'Next Step'),
                    ),
                  ),
                  if (_currentStep > 0) ...[
                    const SizedBox(width: 16),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: isLoading ? null : details.onStepCancel,
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: const Text('Back'),
                      ),
                    ),
                  ],
                ],
              ),
            );
          },
          steps: [
            Step(
              title: const Text('Info', style: TextStyle(fontSize: 12)),
              content: _buildStep1(),
              isActive: _currentStep >= 0,
              state: _currentStep > 0 ? StepState.complete : StepState.indexed,
            ),
            Step(
              title: const Text('Work', style: TextStyle(fontSize: 12)),
              content: _buildStep2(),
              isActive: _currentStep >= 1,
              state: _currentStep > 1 ? StepState.complete : StepState.indexed,
            ),
            Step(
              title: const Text('Docs', style: TextStyle(fontSize: 12)),
              content: _buildStep3(),
              isActive: _currentStep >= 2,
            ),
          ],
        ),
      ),
    );
  }
}
