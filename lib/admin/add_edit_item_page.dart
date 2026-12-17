import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/category_item_model.dart';
import '../services/firebase_service.dart';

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

  final _subArController = TextEditingController();
  final _subEnController = TextEditingController();

  final _descArController = TextEditingController();
  final _descEnController = TextEditingController();

  final _addressArController = TextEditingController();
  final _addressEnController = TextEditingController();

  final _hoursArController = TextEditingController();
  final _hoursEnController = TextEditingController();

  final _phoneController = TextEditingController();
  final _whatsappController = TextEditingController();
  final _ratingController = TextEditingController();
  final _clinicArController = TextEditingController();
  final _mapUrlController = TextEditingController();

  String _selectedRealEstateArea = kRealEstateAreas.first;

  XFile? _selectedImageFile;
  String? _base64ImageString;
  String? _existingImageUrl;
  bool _isLoading = false;

  final List<Map<String, String>> _categories = [
    {'key': 'restaurants', 'label': 'مطاعم وكافيهات'},
    {'key': 'doctors', 'label': 'أطباء وعيادات'},
    {'key': 'pharmacies', 'label': 'صيدليات'},
    {'key': 'shops', 'label': 'محلات ومتاجر'},
    {'key': 'hotels', 'label': 'فنادق وقرى سياحية'},
    {'key': 'education', 'label': 'تعليم ومراكز'},
    {'key': 'transport', 'label': 'مواصلات ورحلات'},
    {'key': 'services', 'label': 'خدمات عامة'},
    {'key': 'real_estate', 'label': 'عقارات وأراضي'},
  ];

  @override
  void initState() {
    super.initState();
    final item = widget.itemToEdit;
    _categoryKey = (item?.categoryKey ?? widget.initialCategoryKey ?? 'restaurants').trim().toLowerCase();
    
    if (item?.realEstateArea != null && item!.realEstateArea!.isNotEmpty && kRealEstateAreas.contains(item.realEstateArea)) {
      _selectedRealEstateArea = item.realEstateArea!;
    }

    if (item != null) {
      _nameArController.text = item.name.ar;
      _nameEnController.text = item.name.en;

      _subArController.text = item.sub.ar;
      _subEnController.text = item.sub.en;

      _descArController.text = item.desc.ar;
      _descEnController.text = item.desc.en;

      _addressArController.text = item.address.ar;
      _addressEnController.text = item.address.en;

      _hoursArController.text = item.hours.ar;
      _hoursEnController.text = item.hours.en;

      _existingImageUrl = item.image;
      _phoneController.text = item.phone;
      _whatsappController.text = item.whatsapp;
      _ratingController.text = item.rating > 0 ? item.rating.toString() : '4.8';
      _clinicArController.text = item.clinic?.ar ?? '';
      _mapUrlController.text = item.mapUrl ?? '';
    } else {
      _ratingController.text = '4.8';
    }
  }

  @override
  void dispose() {
    _nameArController.dispose();
    _nameEnController.dispose();
    _subArController.dispose();
    _subEnController.dispose();
    _descArController.dispose();
    _descEnController.dispose();
    _addressArController.dispose();
    _addressEnController.dispose();
    _hoursArController.dispose();
    _hoursEnController.dispose();
    _phoneController.dispose();
    _whatsappController.dispose();
    _ratingController.dispose();
    _clinicArController.dispose();
    _mapUrlController.dispose();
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

  Future<void> _openMapToPickLocation() async {
    final query = Uri.encodeComponent('القصير, البحر الأحمر');
    final mapsUrl = Uri.parse('https://www.google.com/maps/search/?api=1&query=$query');
    try {
      await launchUrl(mapsUrl, mode: LaunchMode.externalApplication);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تعذر فتح تطبيق الخرائط')),
        );
      }
    }
  }

  Future<void> _saveItem() async {
    setState(() => _isLoading = true);

    try {
      String finalImageUrl = '';

      if (_base64ImageString != null && _base64ImageString!.isNotEmpty) {
        finalImageUrl = _base64ImageString!;
      } else if (_existingImageUrl != null && _existingImageUrl!.isNotEmpty) {
        finalImageUrl = _existingImageUrl!;
      }

      final isRealEstate = _categoryKey == 'real_estate';
      final isDoctor = _categoryKey == 'doctors';

      final String rawName = _nameArController.text.trim();
      final String nameText = rawName.isNotEmpty
          ? rawName
          : (isRealEstate ? 'عقار في القصير' : (isDoctor ? 'طبيب بالقصير' : 'مكان بالقصير'));

      final newItem = CategoryItemModel(
        id: widget.itemToEdit?.id,
        categoryKey: _categoryKey,
        name: LocalizedText(
          ar: nameText,
          en: _nameEnController.text.trim().isNotEmpty ? _nameEnController.text.trim() : nameText,
          fr: nameText,
        ),
        sub: LocalizedText(
          ar: _subArController.text.trim(),
          en: _subEnController.text.trim().isNotEmpty ? _subEnController.text.trim() : _subArController.text.trim(),
          fr: _subArController.text.trim(),
        ),
        desc: LocalizedText(
          ar: _descArController.text.trim(),
          en: _descEnController.text.trim().isNotEmpty ? _descEnController.text.trim() : _descArController.text.trim(),
          fr: _descArController.text.trim(),
        ),
        address: LocalizedText(
          ar: _addressArController.text.trim().isNotEmpty ? _addressArController.text.trim() : 'القصير، البحر الأحمر',
          en: _addressEnController.text.trim().isNotEmpty ? _addressEnController.text.trim() : 'El Qoseir, Red Sea',
          fr: _addressArController.text.trim().isNotEmpty ? _addressArController.text.trim() : 'El Qoseir, Red Sea',
        ),
        hours: LocalizedText(
          ar: _hoursArController.text.trim(),
          en: _hoursEnController.text.trim().isNotEmpty ? _hoursEnController.text.trim() : _hoursArController.text.trim(),
          fr: _hoursArController.text.trim(),
        ),
        image: finalImageUrl,
        phone: _phoneController.text.trim(),
        whatsapp: _whatsappController.text.trim(),
        rating: isRealEstate ? 0.0 : (double.tryParse(_ratingController.text.trim()) ?? 4.8),
        clinic: (isDoctor && _clinicArController.text.trim().isNotEmpty)
            ? LocalizedText(ar: _clinicArController.text.trim(), en: _clinicArController.text.trim(), fr: _clinicArController.text.trim())
            : null,
        realEstateArea: isRealEstate ? _selectedRealEstateArea : null,
        mapUrl: _mapUrlController.text.trim().isNotEmpty ? _mapUrlController.text.trim() : null,
        page: CategoryItemModel.getCategoryPage(_categoryKey),
      );

      if (widget.itemToEdit == null) {
        await FirebaseService.addItem(newItem);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تمت الإضافة بنجاح!')));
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

  // عناوين وتلميحات حقول النماذج لكل قسم
  String _getCategoryNameTitle() {
    switch (_categoryKey) {
      case 'doctors': return 'اسم الطبيب واللقب (اختياري)';
      case 'real_estate': return 'عنوان الإعلان / اسم العقار (اختياري)';
      case 'restaurants': return 'اسم المطعم أو الكافيه (اختياري)';
      case 'shops': return 'اسم المتجر / المحل (اختياري)';
      case 'pharmacies': return 'اسم الصيدلية (اختياري)';
      case 'hotels': return 'اسم الفندق أو القرية السياحية (اختياري)';
      case 'education': return 'اسم المدرسة / الأكاديمية / المعلم (اختياري)';
      case 'transport': return 'اسم خدمة / خط المواصلات (اختياري)';
      case 'services': return 'اسم الخدمة / المكتب (اختياري)';
      default: return 'اسم المكان / الخدمة (اختياري)';
    }
  }

  String _getCategoryNameHint() {
    switch (_categoryKey) {
      case 'doctors': return 'مثال: د. أحمد علي - استشاري الباطنة والقلب';
      case 'real_estate': return 'مثال: شقة للبيع بفيو البحر بالممشى الجديد';
      case 'restaurants': return 'مثال: مطعم الأصدقاء للمأكولات البحرية';
      case 'shops': return 'مثال: محل البركة للتمور والمواد الغذائية';
      case 'pharmacies': return 'مثال: صيدلية مصر الحديثة';
      case 'hotels': return 'مثال: منتجع وفندق فلامنكو الشاطئي';
      case 'education': return 'مثال: أكاديمية التفوق للغات والتدريب';
      case 'transport': return 'مثال: خط رحلات القصير ⇄ الغردقة';
      case 'services': return 'مثال: مكتب النجم للخدمات العامة والتصاريح';
      default: return 'الاسم بالعربي';
    }
  }

  String _getCategorySubTitle() {
    switch (_categoryKey) {
      case 'doctors': return 'التخصص والدرجة العلمية (اختياري)';
      case 'real_estate': return 'نوع العقار والمساحة والتقسيم (اختياري)';
      case 'restaurants': return 'نوع المأكولات والمشروبات (اختياري)';
      case 'shops': return 'نشاط المتجر والمنتجات (اختياري)';
      case 'pharmacies': return 'خدمات الصيدلية المميزة (اختياري)';
      case 'hotels': return 'نوع الإقامة ودرجة النجوم (اختياري)';
      case 'education': return 'المراحل الدراسية والمواد (اختياري)';
      case 'transport': return 'نوع الوسيلة وخط السير (اختياري)';
      case 'services': return 'مجال الخدمة والتخصص (اختياري)';
      default: return 'الوصف القصير / التخصص (اختياري)';
    }
  }

  String _getCategorySubHint() {
    switch (_categoryKey) {
      case 'doctors': return 'مثال: استشاري الباطنة والكبد - ماجستير جامعة القاهرة';
      case 'real_estate': return 'مثال: شقة للبيع - 140م² - 3 غرف وتشطيب سوبر لوكس';
      case 'restaurants': return 'مثال: أسماك ومأكولات بحرية ووجبات سريعة';
      case 'shops': return 'مثال: ملابس رجالي وأطفال وأحذية ماركات';
      case 'pharmacies': return 'مثال: مستلزمات طبية، تركيبات وتوصيل منازل 24 س';
      case 'hotels': return 'مثال: إقامة شاطئية 4 نجوم مع إفطار وعشاء';
      case 'education': return 'مثال: كورسات لغات، تأسيس وأبرز المواد للمرحلة الثانوية';
      case 'transport': return 'مثال: سيارة ليموزين رحلات خاصة ونقل ركاب يومي';
      case 'services': return 'مثال: أعمال سباكة، كهرباء، صيانة تكييفات';
      default: return 'الوصف القصير';
    }
  }

  String _getCategoryHoursTitle() {
    switch (_categoryKey) {
      case 'real_estate': return 'السعر وشروط الدفع (اختياري)';
      case 'doctors': return 'مواعيد الكشف والعيادة (اختياري)';
      case 'hotels': return 'سعر الليلة ونوع الإقامة (اختياري)';
      case 'transport': return 'مواعيد الرحلات والتعرفة (اختياري)';
      default: return 'مواعيد العمل والإغلاق (اختياري)';
    }
  }

  String _getCategoryHoursHint() {
    switch (_categoryKey) {
      case 'real_estate': return 'مثال: 850,000 ج.م (كاش أو تقسيط على سنة)';
      case 'doctors': return 'مثال: يومياً من 5 مساءً إلى 10 مساءً عدا الجمعة';
      case 'hotels': return 'مثال: 1200 ج.م / الليلة (شامل إفطار وغداء)';
      case 'transport': return 'مثال: رحلات كل ساعة من 7 صباحاً حتي 11 مساءً - 50 ج.م';
      default: return 'مثال: يومياً من 9 صباحاً إلى 12 منتصف الليل';
    }
  }

  String _getCategoryDescTitle() {
    switch (_categoryKey) {
      case 'real_estate': return 'تفاصيل ومواصفات العقار بالكامل (اختياري)';
      case 'doctors': return 'خدمات العيادة والمؤهلات والأجهزة (اختياري)';
      case 'hotels': return 'المميزات والخدمات المتاحة بالفندق (اختياري)';
      default: return 'التفاصيل والشرح الكامل للمكان أو الخدمة (اختياري)';
    }
  }

  String _getCategoryDescHint() {
    switch (_categoryKey) {
      case 'real_estate': return 'المواصفات كاملة: الدور، عدد الغرف والحمامات، حالة التشطيب والمرافق والعدادات...';
      case 'doctors': return 'الشهادات والمؤهلات، الفحوصات المتوفرة بالعيادة والأجهزة الحديثة...';
      case 'hotels': return 'حمام سباحة، شاطئ خاص، تكييف، واي فاي مجاني، مطاعم وأنشطة ترفيهية...';
      default: return 'شرح كامل لكل الخدمات والمميزات والعروض المتوفرة للعملاء...';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.itemToEdit != null;
    final isRealEstate = _categoryKey == 'real_estate';
    final isDoctor = _categoryKey == 'doctors';

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'تعديل البيانات' : 'إضافة مكان / خدمة جديد'),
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
                    const Text('اختر القسم الرئيسي', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: _categoryKey,
                      decoration: const InputDecoration(border: OutlineInputBorder()),
                      items: _categories.map((c) {
                        return DropdownMenuItem(
                          value: c['key'],
                          child: Text(c['label']!),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() => _categoryKey = val.trim().toLowerCase());
                        }
                      },
                    ),
                    const SizedBox(height: 20),

                    // التقسيم الخاص بالعقارات
                    if (isRealEstate) ...[
                      const Text('التقسيم / المنطقة في القصير 📍', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.purple)),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        value: _selectedRealEstateArea,
                        decoration: const InputDecoration(border: OutlineInputBorder()),
                        items: kRealEstateAreas.map((area) {
                          return DropdownMenuItem(
                            value: area,
                            child: Text(area),
                          );
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setState(() => _selectedRealEstateArea = val);
                          }
                        },
                      ),
                      const SizedBox(height: 20),
                    ],

                    // اختيار صورة
                    Text(isRealEstate ? 'صورة العقار (اختياري)' : 'صورة المكان / الخدمة (اختياري)', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 8),
                    _buildImagePickerSection(),
                    const SizedBox(height: 20),

                    // الاسم / العنوان الرئيسي
                    Text(_getCategoryNameTitle(), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 8),
                    _buildTextField(_nameArController, _getCategoryNameHint()),
                    const SizedBox(height: 10),
                    _buildTextField(_nameEnController, 'الاسم بالإنجليزي (اختياري)'),
                    const SizedBox(height: 20),

                    // التخصص / الوصف القصير
                    Text(_getCategorySubTitle(), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 8),
                    _buildTextField(_subArController, _getCategorySubHint()),
                    const SizedBox(height: 20),

                    // السعر أو مواعيد العمل
                    Text(_getCategoryHoursTitle(), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 8),
                    _buildTextField(_hoursArController, _getCategoryHoursHint()),
                    const SizedBox(height: 20),

                    // التفاصيل والمعلومات
                    Text(_getCategoryDescTitle(), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 8),
                    _buildTextField(_descArController, _getCategoryDescHint(), maxLines: 4),
                    const SizedBox(height: 20),

                    // العنوان في القصير
                    const Text('العنوان والموقع التفصيلي بالقصير 📍 (اختياري)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 8),
                    _buildTextField(_addressArController, 'مثال: شارع الكورنيش، بجوار البنك الأهلي، القصير'),
                    const SizedBox(height: 20),

                    // التوجيه والخريطة
                    const Text('تحديد المكان على الخريطة 🗺️', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.blue)),
                    const SizedBox(height: 4),
                    const Text('يمكنك فتح الخريطة لتحديد المكان بنفسك، أو تلصق رابط اللوكيشن (اختياري)', style: TextStyle(fontSize: 12, color: Colors.grey)),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: _openMapToPickLocation,
                      icon: const Icon(Icons.map_rounded, color: Colors.blue),
                      label: const Text('📍 فتح الخريطة لاختيار وتحديد الموقع', style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold, fontSize: 15)),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 48),
                        side: const BorderSide(color: Colors.blue, width: 1.5),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                    const SizedBox(height: 10),
                    _buildTextField(_mapUrlController, 'ضع رابط Google Maps أو اتركه فارغاً (اختياري)', keyboardType: TextInputType.url),
                    const SizedBox(height: 20),

                    // أرقام التواصل والتقييم والعيادة
                    const Text('أرقام التواصل والتفاعل 📞 (اختياري)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 8),
                    _buildTextField(_phoneController, 'رقم الهاتف للتواصل المباشر', keyboardType: TextInputType.phone),
                    const SizedBox(height: 10),
                    _buildTextField(_whatsappController, 'رقم الواتساب WhatsApp', keyboardType: TextInputType.phone),
                    
                    if (!isRealEstate) ...[
                      const SizedBox(height: 10),
                      _buildTextField(_ratingController, 'التقييم (مثال: 4.8 من 5)', keyboardType: TextInputType.number),
                    ],
                    if (isDoctor) ...[
                      const SizedBox(height: 10),
                      _buildTextField(_clinicArController, 'اسم العيادة أو المركز الطبي (مثال: عيادة الشفاء التخصصية)'),
                    ],
                    const SizedBox(height: 30),

                    // زر الحفظ
                    SizedBox(
                      width: double.infinity,
                      height: 52,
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
    );
  }
}
