import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/category_item_model.dart';
import '../services/firebase_service.dart';
import '../translations.dart';

class AddEditItemPage extends StatefulWidget {
  final CategoryItemModel? itemToEdit;
  final String? initialCategoryKey;

  const AddEditItemPage({super.key, this.itemToEdit, this.initialCategoryKey});

  @override
  State<AddEditItemPage> createState() => _AddEditItemPageState();
}

class _AddEditItemPageState extends State<AddEditItemPage> {
  final _formKey = GlobalKey<FormState>();

  late String _categoryKey;

  final _nameArController = TextEditingController();
  final _nameEnController = TextEditingController();
  final _nameFrController = TextEditingController();

  final _subArController = TextEditingController();
  final _subEnController = TextEditingController();
  final _subFrController = TextEditingController();

  final _descArController = TextEditingController();
  final _descEnController = TextEditingController();
  final _descFrController = TextEditingController();

  final _addressArController = TextEditingController();
  final _addressEnController = TextEditingController();
  final _addressFrController = TextEditingController();

  final _hoursArController = TextEditingController();
  final _hoursEnController = TextEditingController();
  final _hoursFrController = TextEditingController();

  final _phoneController = TextEditingController();
  final _whatsappController = TextEditingController();
  final _ratingController = TextEditingController();
  final _clinicArController = TextEditingController();

  XFile? _selectedImageFile;
  String? _base64ImageString;
  String? _existingImageUrl;
  bool _isLoading = false;

  final List<Map<String, String>> _categories = [
    {'key': 'restaurants', 'label': 'مطاعم'},
    {'key': 'doctors', 'label': 'أطباء'},
    {'key': 'pharmacies', 'label': 'صيدليات'},
    {'key': 'shops', 'label': 'محلات'},
    {'key': 'hotels', 'label': 'فنادق'},
    {'key': 'education', 'label': 'تعليم'},
    {'key': 'transport', 'label': 'مواصلات'},
    {'key': 'services', 'label': 'خدمات'},
    {'key': 'real_estate', 'label': 'عقارات'},
  ];

  @override
  void initState() {
    super.initState();
    final item = widget.itemToEdit;
    _categoryKey = item?.categoryKey ?? widget.initialCategoryKey ?? 'restaurants';

    if (item != null) {
      _nameArController.text = item.name.ar;
      _nameEnController.text = item.name.en;
      _nameFrController.text = item.name.fr;

      _subArController.text = item.sub.ar;
      _subEnController.text = item.sub.en;
      _subFrController.text = item.sub.fr;

      _descArController.text = item.desc.ar;
      _descEnController.text = item.desc.en;
      _descFrController.text = item.desc.fr;

      _addressArController.text = item.address.ar;
      _addressEnController.text = item.address.en;
      _addressFrController.text = item.address.fr;

      _hoursArController.text = item.hours.ar;
      _hoursEnController.text = item.hours.en;
      _hoursFrController.text = item.hours.fr;

      _existingImageUrl = item.image;
      _phoneController.text = item.phone;
      _whatsappController.text = item.whatsapp;
      _ratingController.text = item.rating.toString();
      _clinicArController.text = item.clinic?.ar ?? '';
    }
  }

  @override
  void dispose() {
    _nameArController.dispose();
    _nameEnController.dispose();
    _nameFrController.dispose();
    _subArController.dispose();
    _subEnController.dispose();
    _subFrController.dispose();
    _descArController.dispose();
    _descEnController.dispose();
    _descFrController.dispose();
    _addressArController.dispose();
    _addressEnController.dispose();
    _addressFrController.dispose();
    _hoursArController.dispose();
    _hoursEnController.dispose();
    _hoursFrController.dispose();
    _phoneController.dispose();
    _whatsappController.dispose();
    _ratingController.dispose();
    _clinicArController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 600,
        maxHeight: 600,
        imageQuality: 60,
      );
      if (picked != null) {
        final bytes = await picked.readAsBytes();
        final base64Str = 'data:image/jpeg;base64,${base64Encode(bytes)}';
        setState(() {
          _selectedImageFile = picked;
          _base64ImageString = base64Str;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('فشل في اختيار الصورة: $e')),
        );
      }
    }
  }

  void _removeImage() {
    setState(() {
      _selectedImageFile = null;
      _base64ImageString = null;
      _existingImageUrl = null;
    });
  }

  Future<void> _saveItem() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      String finalImageUrl = '';

      if (_base64ImageString != null && _base64ImageString!.isNotEmpty) {
        finalImageUrl = _base64ImageString!;
      } else if (_existingImageUrl != null && _existingImageUrl!.isNotEmpty) {
        finalImageUrl = _existingImageUrl!;
      }

      final newItem = CategoryItemModel(
        id: widget.itemToEdit?.id,
        categoryKey: _categoryKey,
        name: LocalizedText(
          ar: _nameArController.text,
          en: _nameEnController.text.isNotEmpty ? _nameEnController.text : _nameArController.text,
          fr: _nameFrController.text.isNotEmpty ? _nameFrController.text : _nameArController.text,
        ),
        sub: LocalizedText(
          ar: _subArController.text,
          en: _subEnController.text.isNotEmpty ? _subEnController.text : _subArController.text,
          fr: _subFrController.text.isNotEmpty ? _subFrController.text : _subArController.text,
        ),
        desc: LocalizedText(
          ar: _descArController.text,
          en: _descEnController.text.isNotEmpty ? _descEnController.text : _descArController.text,
          fr: _descFrController.text.isNotEmpty ? _descFrController.text : _descArController.text,
        ),
        address: LocalizedText(
          ar: _addressArController.text,
          en: _addressEnController.text.isNotEmpty ? _addressEnController.text : _addressArController.text,
          fr: _addressFrController.text.isNotEmpty ? _addressFrController.text : _addressArController.text,
        ),
        hours: LocalizedText(
          ar: _hoursArController.text,
          en: _hoursEnController.text.isNotEmpty ? _hoursEnController.text : _hoursArController.text,
          fr: _hoursFrController.text.isNotEmpty ? _hoursFrController.text : _hoursArController.text,
        ),
        image: finalImageUrl,
        phone: _phoneController.text,
        whatsapp: _whatsappController.text,
        rating: _categoryKey == 'real_estate' ? 0.0 : (double.tryParse(_ratingController.text) ?? 5.0),
        clinic: _clinicArController.text.isNotEmpty ? LocalizedText(ar: _clinicArController.text, en: _clinicArController.text, fr: _clinicArController.text) : null,
        page: CategoryItemModel.getCategoryPage(_categoryKey),
      );

      if (widget.itemToEdit == null) {
        await FirebaseService.addItem(newItem);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تمت إضافة العقار / المكان بنجاح!')));
        }
      } else {
        await FirebaseService.updateItem(widget.itemToEdit!.id!, newItem);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم تعديل البيانات بنجاح!')));
        }
      }

      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('حدث خطأ: $e'), backgroundColor: Colors.red));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.itemToEdit != null;
    final isRealEstate = _categoryKey == 'real_estate';

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? (isRealEstate ? 'تعديل عقار' : 'تعديل مكان / خدمة') : (isRealEstate ? 'إضافة عقار جديد' : 'إضافة مكان / خدمة جديد')),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 15),
                  Text('جاري حفظ البيانات...'),
                ],
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // القسم الرئيسي
                    DropdownButtonFormField<String>(
                      value: _categoryKey,
                      decoration: const InputDecoration(labelText: 'القسم الرئيسي', border: OutlineInputBorder()),
                      items: _categories.map((c) {
                        return DropdownMenuItem(
                          value: c['key'],
                          child: Text(AppTranslations.translate(context, c['key']!)),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() => _categoryKey = val);
                        }
                      },
                    ),
                    const SizedBox(height: 20),

                    // اختيار صورة من المعرض
                    Text(isRealEstate ? 'صورة العقار (اختياري)' : 'صورة المكان (اختياري)', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 8),
                    _buildImagePickerSection(),
                    const SizedBox(height: 20),

                    // الاسم
                    Text(isRealEstate ? 'عنوان/اسم العقار' : 'الاسم', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 8),
                    _buildTextField(_nameArController, isRealEstate ? 'مثال: شقة فاخرة للبيع بالكورنيش' : 'الاسم بالعربي', required: true),
                    const SizedBox(height: 10),
                    _buildTextField(_nameEnController, 'بالإنجليزي (اختياري)'),
                    const SizedBox(height: 20),

                    // نوع العقار / الوصف القصير
                    Text(isRealEstate ? 'نوع العقار والمساحة' : 'الوصف القصير / التخصص', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 8),
                    _buildTextField(_subArController, isRealEstate ? 'مثال: شقة للبيع - 130 م² - 3 غرف' : 'مثال: مشويات ومأكولات شرقية', required: true),
                    const SizedBox(height: 20),

                    // السعر أو مواعيد العمل
                    Text(isRealEstate ? 'السعر وخطة الدفع' : 'مواعيد العمل', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 8),
                    _buildTextField(_hoursArController, isRealEstate ? 'مثال: 750,000 جنيه (أو 4,000 شهرياً)' : 'مثال: 10 ص - 12 ص أو 24 ساعة', required: true),
                    const SizedBox(height: 20),

                    // التفاصيل والمعلومات
                    const Text('التفاصيل والوصف الكامل', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 8),
                    _buildTextField(_descArController, isRealEstate ? 'المواصفات، الدور، عدد الحمامات، نوع التشطيب...' : 'شرح كامل للخدمة أو المكان', maxLines: 4, required: true),
                    const SizedBox(height: 20),

                    // العنوان
                    const Text('العنوان والموقع بالكامل', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 8),
                    _buildTextField(_addressArController, 'مثال: شارع الكورنيش، القصير', required: true),
                    const SizedBox(height: 20),

                    // أرقام التواصل والتقييم
                    const Text('أرقام التواصل للتواصل والرد', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 8),
                    _buildTextField(_phoneController, 'رقم الهاتف للتواصل', keyboardType: TextInputType.phone, required: true),
                    const SizedBox(height: 10),
                    _buildTextField(_whatsappController, 'رقم الواتساب', keyboardType: TextInputType.phone, required: true),
                    if (!isRealEstate) ...[
                      const SizedBox(height: 10),
                      _buildTextField(_ratingController, 'التقييم (مثال: 4.8)', keyboardType: TextInputType.number),
                    ],
                    if (_categoryKey == 'doctors') ...[
                      const SizedBox(height: 10),
                      _buildTextField(_clinicArController, 'اسم العيادة (للأطباء)'),
                    ],
                    const SizedBox(height: 30),

                    // زر الحفظ
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        onPressed: _saveItem,
                        icon: const Icon(Icons.save, color: Colors.white),
                        label: Text(isEdit ? 'حفظ التعديلات' : (isRealEstate ? 'إضافة العقار الآن' : 'إضافة المكان الآن'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF004D40)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildImagePickerSection() {
    final hasSelectedFile = _selectedImageFile != null;
    final hasExistingUrl = _existingImageUrl != null && _existingImageUrl!.isNotEmpty;

    if (hasSelectedFile || hasExistingUrl) {
      return Container(
        height: 200,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.grey.shade400),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: hasSelectedFile
                  ? (kIsWeb
                      ? Image.network(_selectedImageFile!.path, width: double.infinity, height: 200, fit: BoxFit.cover)
                      : Image.file(File(_selectedImageFile!.path), width: double.infinity, height: 200, fit: BoxFit.cover))
                  : _buildDisplayImage(_existingImageUrl!),
            ),
            Positioned(
              top: 10,
              right: 10,
              child: CircleAvatar(
                backgroundColor: Colors.black54,
                child: IconButton(
                  icon: const Icon(Icons.delete, color: Colors.white),
                  onPressed: _removeImage,
                ),
              ),
            ),
            Positioned(
              bottom: 10,
              child: ElevatedButton.icon(
                onPressed: _pickImage,
                icon: const Icon(Icons.photo_library),
                label: const Text('تغيير الصورة'),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.black87, foregroundColor: Colors.white),
              ),
            ),
          ],
        ),
      );
    }

    return OutlinedButton.icon(
      onPressed: _pickImage,
      icon: const Icon(Icons.add_a_photo, size: 28),
      label: const Padding(
        padding: EdgeInsets.symmetric(vertical: 20),
        child: Text('اضغط لاختيار صورة من معرض الهاتف (اختياري)', style: TextStyle(fontSize: 15)),
      ),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(double.infinity, 100),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        side: BorderSide(color: Colors.teal.shade400, width: 1.5),
      ),
    );
  }

  Widget _buildDisplayImage(String imageSource) {
    if (imageSource.startsWith('data:image') || !imageSource.startsWith('http')) {
      try {
        final cleanBase64 = imageSource.contains(',') ? imageSource.split(',').last : imageSource;
        final bytes = base64Decode(cleanBase64);
        return Image.memory(bytes, width: double.infinity, height: 200, fit: BoxFit.cover);
      } catch (_) {}
    }
    return Image.network(imageSource, width: double.infinity, height: 200, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.broken_image, size: 50));
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label, {
    bool required = false,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      validator: required
          ? (val) {
              if (val == null || val.trim().isEmpty) return 'هذا الحقل مطلوب';
              return null;
            }
          : null,
    );
  }
}
