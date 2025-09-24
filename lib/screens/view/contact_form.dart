import 'package:flutter/material.dart';
import '../controller/contact_controller.dart';
import '../models/contact_model.dart';
import '../services/storage_info_services.dart';

class ContactFormScreen extends StatefulWidget {
  final Map<String, dynamic>? scannedData;
  final Function(ComexVisitor)? onVisitorSaved;
  const ContactFormScreen({super.key, this.scannedData, this.onVisitorSaved});

  @override
  State<ContactFormScreen> createState() => _ContactFormScreenState();
}

class _ContactFormScreenState extends State<ContactFormScreen> {
  final ContactController contactController = ContactController();
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _companyController = TextEditingController();
  final TextEditingController _designationController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _commentsController = TextEditingController();

  Interest? _selectedArea;
  List<Interest> _areaOfInterestOptions = [];
  bool _isLoading = true;

  final ComexService _comexService = ComexService();

  // Color scheme
  final Color _primaryColor = const Color(0xFF1976D2);
  final Color _primaryLightColor = const Color(0xFFE3F2FD);
  final Color _accentColor = const Color(0xFF00B0FF);
  final Color _errorColor = const Color(0xFFD32F2F);
  final Color _successColor = const Color(0xFF388E3C);
  final Color _textColor = const Color(0xFF263238);
  final Color _hintColor = const Color(0xFF78909C);
  final Color _borderColor = const Color(0xFFCFD8DC);

  @override
  void initState() {
    super.initState();

    _loadDropdownData();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.scannedData != null) {
        _populateFormFromQRData(widget.scannedData!);
      } else {
        final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
        if (args != null) {
          _populateFormFromQRData(args);
        }
      }
    });
  }

  Future<void> _loadDropdownData() async {
    try {
      final data = await _comexService.fetchComexMasterDDL();
      setState(() {
        _areaOfInterestOptions = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      print("Error fetching dropdown data: $e");
    }
  }

  void _populateFormFromQRData(Map<String, dynamic> qrData) {
    final name = _decodeQRValue(qrData['name'] ?? '');
    final company = _decodeQRValue(qrData['company'] ?? '');
    final designation = _decodeQRValue(qrData['designation'] ?? '');
    final address = _decodeQRValue(qrData['address'] ?? '');
    final phone = _decodeQRValue(qrData['phone'] ?? '');
    final email = _decodeQRValue(qrData['email'] ?? '');

    setState(() {
      _nameController.text = name;
      _companyController.text = company;
      _designationController.text = designation;
      _addressController.text = address;
      _phoneController.text = phone;
      _emailController.text = email;
    });
  }

  String _decodeQRValue(String encodedValue) {
    try {
      return Uri.decodeComponent(encodedValue);
    } catch (e) {
      return encodedValue;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text(
          'Add New Visitor',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 20,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        backgroundColor: _primaryColor,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        bottom: false,
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.white,
                _primaryLightColor.withOpacity(0.3),
              ],
            ),
          ),
          child: Column(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16),
                  child: Form(
                    key: _formKey,
                    child: ListView(
                      children: [
                        const SizedBox(height: 8),
                        _buildSectionHeader('Primary Information'),
                        const SizedBox(height: 16),
                        _buildFieldWithTitle(
                          controller: _nameController,
                          title: 'Full Name',
                          isRequired: true,
                          hintText: 'Enter your full name',
                          keyboardType: TextInputType.name,
                          prefixIcon: Icons.person_outline,
                        ),
                        const SizedBox(height: 16),
                        _buildDropdownWithTitle(),
                        const SizedBox(height: 16),
                        _buildCommentsWithTitle(),
                        const SizedBox(height: 24),
                        _buildSectionHeader('Professional Information'),
                        const SizedBox(height: 16),
                        _buildFieldWithTitle(
                          controller: _companyController,
                          title: 'Company',
                          isRequired: false,
                          hintText: 'Enter company name',
                          keyboardType: TextInputType.text,
                          prefixIcon: Icons.business_outlined,
                        ),
                        const SizedBox(height: 16),
                        _buildFieldWithTitle(
                          controller: _designationController,
                          title: 'Designation',
                          isRequired: false,
                          hintText: 'Enter designation',
                          keyboardType: TextInputType.text,
                          prefixIcon: Icons.work_outline,
                        ),
                        const SizedBox(height: 16),
                        _buildFieldWithTitle(
                          controller: _addressController,
                          title: 'Address',
                          isRequired: false,
                          hintText: 'Enter your address',
                          keyboardType: TextInputType.streetAddress,
                          prefixIcon: Icons.location_on_outlined,
                        ),
                        const SizedBox(height: 24),
                        _buildSectionHeader('Contact Information'),
                        const SizedBox(height: 16),
                        _buildFieldWithTitle(
                          controller: _phoneController,
                          title: 'Phone Number',
                          isRequired: false,
                          hintText: 'Enter your phone number',
                          keyboardType: TextInputType.phone,
                          prefixIcon: Icons.phone_outlined,
                        ),
                        const SizedBox(height: 16),
                        _buildFieldWithTitle(
                          controller: _emailController,
                          title: 'Email Address',
                          isRequired: true,
                          hintText: 'Enter your email address',
                          keyboardType: TextInputType.emailAddress,
                          prefixIcon: Icons.email_outlined,
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
              ),
              SafeArea(
                top: false,
                minimum: const EdgeInsets.only(bottom: 16),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 26),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.2),
                        blurRadius: 8,
                        offset: const Offset(0, -3),
                      ),
                    ],
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(16),
                      topRight: Radius.circular(16),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            Navigator.of(context).popUntil((route) => route.isFirst);
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: _primaryColor,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            side: BorderSide(color: _primaryColor, width: 1.5),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'Cancel',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _saveContact,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _primaryColor,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 2,
                          ),
                          child: const Text(
                            'Save Contact',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: _primaryColor,
      ),
    );
  }

  Widget _buildFieldWithTitle({
    required TextEditingController controller,
    required String title,
    required bool isRequired,
    required String hintText,
    required TextInputType keyboardType,
    IconData? prefixIcon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            if (prefixIcon != null)
              Icon(
                prefixIcon,
                size: 18,
                color: _hintColor,
              ),
            if (prefixIcon != null) const SizedBox(width: 8),
            Expanded(
              child: RichText(
                text: TextSpan(
                  text: title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: _textColor,
                  ),
                  children: isRequired
                      ? [
                    TextSpan(
                      text: ' *',
                      style: TextStyle(color: _errorColor),
                    ),
                  ]
                      : [],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
            border: Border.all(color: _borderColor, width: 1),
          ),
          child: TextFormField(
            controller: controller,
            keyboardType: keyboardType,
            style: TextStyle(fontSize: 15, color: _textColor),
            decoration: InputDecoration(
              hintText: hintText,
              hintStyle: TextStyle(color: _hintColor, fontSize: 15),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 16,
              ),
              isDense: true,
            ),
            validator: isRequired
                ? (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter $title';
              }
              if (title == 'Email Address' && !value.contains('@')) {
                return 'Please enter a valid email';
              }
              return null;
            }
                : null,
          ),
        ),
      ],
    );
  }

  Widget _buildDropdownWithTitle() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.interests_outlined,
              size: 18,
              color: _hintColor,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: RichText(
                text: TextSpan(
                  text: 'Area of Interest',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: _textColor,
                  ),
                  children: [
                    TextSpan(
                      text: ' *',
                      style: TextStyle(color: _errorColor),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        // _isLoading ? Container(
        //   padding: const EdgeInsets.symmetric(vertical: 16),
        //   decoration: BoxDecoration(
        //     color: Colors.white,
        //     borderRadius: BorderRadius.circular(12),
        //     border: Border.all(color: _borderColor, width: 1),
        //   ),
        //   child: const Center(
        //     child: SizedBox(
        //       width: 20,
        //       height: 20,
        //       child: CircularProgressIndicator(strokeWidth: 2),
        //     ),
        //   ),
        // ):
          Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
            border: Border.all(color: _borderColor, width: 1),
          ),
          child: DropdownButtonFormField<Interest>(
            value: _selectedArea,
            decoration: InputDecoration(
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              hintText: 'Select area of interest',
              hintStyle: TextStyle(color: _hintColor, fontSize: 15),
            ),
            icon: Icon(Icons.arrow_drop_down, color: _primaryColor),
            style: TextStyle(fontSize: 15, color: _textColor),
            items: _areaOfInterestOptions
                .map(
                  (area) => DropdownMenuItem(
                value: area,
                child: Text(
                  area.description,
                  style: TextStyle(fontSize: 15, color: _textColor),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            )
                .toList(),
            onChanged: (value) {
              setState(() {
                _selectedArea = value;
              });
            },
            // validator: (value) {
            //   if (value == null) {
            //     return 'Please select an area of interest';
            //   }
            //   return null;
            // },
          ),
        ),
      ],
    );
  }

  Widget _buildCommentsWithTitle() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.comment_outlined,
              size: 18,
              color: _hintColor,
            ),
            const SizedBox(width: 8),
            Text(
              'Comments',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: _textColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
            border: Border.all(color: _borderColor, width: 1),
          ),
          child: TextFormField(
            controller: _commentsController,
            style: TextStyle(fontSize: 15, color: _textColor),
            decoration: InputDecoration(
              hintText: 'Enter any additional comments (optional)',
              hintStyle: TextStyle(color: _hintColor, fontSize: 15),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
            ),
            maxLines: 3,
            minLines: 2,
          ),
        ),
      ],
    );
  }

  void _saveContact() async {
    if (_formKey.currentState!.validate()) {
      final visitor = ComexVisitor(
        visitorName: _nameController.text,
        companyName: _companyController.text,
        designation: _designationController.text,
        email: _emailController.text,
        phoneNumber: _phoneController.text,
        comexMasterId: 0,
        comments: _commentsController.text,
        comexId: "C-${DateTime.now().millisecondsSinceEpoch}",
        areaofint: _selectedArea?.id,
        addressofAttendee: _addressController.text,
      );

      final success = await _comexService.saveComexVisitor(visitor);

      if (success) {
        if (widget.onVisitorSaved != null) {
          widget.onVisitorSaved!(visitor);
        }
        if (mounted) {
          Navigator.of(context).popUntil((route) => route.isFirst);

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text(
                'Visitor saved successfully',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
              ),
              backgroundColor: _successColor,
              behavior: SnackBarBehavior.floating,
              margin: const EdgeInsets.all(16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 6,
              duration: const Duration(seconds: 2),
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text(
                'Failed to save visitor. Please try again.',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
              ),
              backgroundColor: _errorColor,
              behavior: SnackBarBehavior.floating,
              margin: const EdgeInsets.all(16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 6,
              duration: const Duration(seconds: 2),
            ),
          );
        }
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _companyController.dispose();
    _designationController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _commentsController.dispose();
    super.dispose();
  }
}