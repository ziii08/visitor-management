import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/db_constants.dart';
import '../providers/visitor_form_provider.dart';

class VisitorFormPage extends ConsumerStatefulWidget {
  const VisitorFormPage({super.key});

  @override
  ConsumerState<VisitorFormPage> createState() => _VisitorFormPageState();
}

class _VisitorFormPageState extends ConsumerState<VisitorFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _companyController = TextEditingController();
  final _meetingWithController = TextEditingController();
  final _purposeController = TextEditingController();
  final _plateController = TextEditingController();
  final _idNumberController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _companyController.dispose();
    _meetingWithController.dispose();
    _purposeController.dispose();
    _plateController.dispose();
    _idNumberController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final formState = ref.watch(visitorFormProvider);
    final formNotifier = ref.read(visitorFormProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Input Pengunjung'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Date & Time Display
                _DateTimeDisplay(dateTime: formState.visitDateTime),
                const SizedBox(height: 24),

                // Name Field
                TextFormField(
                  controller: _nameController,
                  textCapitalization: TextCapitalization.words,
                  style: const TextStyle(fontSize: 18),
                  decoration: const InputDecoration(
                    labelText: 'Nama Lengkap *',
                    hintText: 'Masukkan nama lengkap',
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Nama wajib diisi';
                    }
                    return null;
                  },
                  onChanged: formNotifier.updateName,
                ),
                const SizedBox(height: 16),

                // Phone Number
                TextFormField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  style: const TextStyle(fontSize: 18),
                  decoration: const InputDecoration(
                    labelText: 'Nomor HP *',
                    hintText: '08xx xxxx xxxx',
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Nomor HP wajib diisi';
                    }
                    if (value.length < 10) {
                      return 'Nomor HP minimal 10 digit';
                    }
                    return null;
                  },
                  onChanged: formNotifier.updatePhoneNumber,
                ),
                const SizedBox(height: 16),

                // Company
                TextFormField(
                  controller: _companyController,
                  textCapitalization: TextCapitalization.words,
                  style: const TextStyle(fontSize: 18),
                  decoration: const InputDecoration(
                    labelText: 'Asal / Perusahaan',
                    hintText: 'PT/CV/Nama Perusahaan',
                  ),
                  onChanged: formNotifier.updateCompany,
                ),
                const SizedBox(height: 16),

                // Meeting With
                TextFormField(
                  controller: _meetingWithController,
                  textCapitalization: TextCapitalization.words,
                  style: const TextStyle(fontSize: 18),
                  decoration: const InputDecoration(
                    labelText: 'Bertemu Dengan',
                    hintText: 'Nama yang dituju',
                  ),
                  onChanged: formNotifier.updateMeetingWith,
                ),
                const SizedBox(height: 16),

                // Purpose
                TextFormField(
                  controller: _purposeController,
                  maxLines: 3,
                  style: const TextStyle(fontSize: 18),
                  decoration: const InputDecoration(
                    labelText: 'Keperluan',
                    hintText: 'Tujuan kunjungan',
                  ),
                  onChanged: formNotifier.updatePurpose,
                ),
                const SizedBox(height: 16),

                // Plate Number
                TextFormField(
                  controller: _plateController,
                  textCapitalization: TextCapitalization.characters,
                  style: const TextStyle(fontSize: 18),
                  decoration: const InputDecoration(
                    labelText: 'Plat Nomor Kendaraan',
                    hintText: 'B 1234 XYZ',
                  ),
                  onChanged: formNotifier.updatePlateNumber,
                ),
                const SizedBox(height: 16),

               // ID Type Dropdown
                DropdownButtonFormField<String>(
                  initialValue: formState.idType,
                  decoration: const InputDecoration(
                    labelText: 'Jenis Identitas',
                  ),
                  style: const TextStyle(fontSize: 18, color: Colors.black87),
                  items: DbConstants.idTypes.map((type) {
                    return DropdownMenuItem(
                      value: type,
                      child: Text(type),
                    );
                  }).toList(),
                  onChanged: (val) => formNotifier.updateIdType(val ?? 'KTP'),
                ),
                const SizedBox(height: 16),

                // ID Number
                TextFormField(
                  controller: _idNumberController,
                  style: const TextStyle(fontSize: 18),
                  decoration: const InputDecoration(
                    labelText: 'Nomor Identitas',
                    hintText: 'Nomor KTP/SIM/Paspor',
                  ),
                  onChanged: formNotifier.updateIdNumber,
                ),
                const SizedBox(height: 24),

                // Error Message
                if (formState.errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Text(
                      formState.errorMessage!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                        fontSize: 16,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),

                // Submit Button
                SizedBox(
                  height: 70,
                  child: ElevatedButton(
                    onPressed: formState.isSubmitting
                        ? null
                        : () async {
                            if (_formKey.currentState!.validate()) {
                              final success = await formNotifier.submitForm();
                              if (success && context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Data pengunjung berhasil disimpan',
                                      style: TextStyle(fontSize: 16),
                                    ),
                                    backgroundColor: Colors.green,
                                  ),
                                );
                                Navigator.of(context).pop(true);
                              }
                            }
                          },
                    child: formState.isSubmitting
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text('SIMPAN DATA'),
                  ),
                ),
                const SizedBox(height: 16),

                // Reset Button
                SizedBox(
                  height: 60,
                  child: OutlinedButton(
                    onPressed: formState.isSubmitting
                        ? null
                        : () {
                            _formKey.currentState?.reset();
                            _nameController.clear();
                            _phoneController.clear();
                            _companyController.clear();
                            _meetingWithController.clear();
                            _purposeController.clear();
                            _plateController.clear();
                            _idNumberController.clear();
                            formNotifier.reset();
                          },
                    child: const Text('RESET FORM'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Date & Time display widget
class _DateTimeDisplay extends StatelessWidget {
  final DateTime dateTime;

  const _DateTimeDisplay({required this.dateTime});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Theme.of(context).colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(
              'Tanggal & Waktu Kunjungan',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              DateFormat('EEEE, dd MMMM yyyy', 'id_ID').format(dateTime),
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                    fontWeight: FontWeight.bold,
                  ),
              textAlign: TextAlign.center,
            ),
            Text(
              DateFormat('HH:mm:ss').format(dateTime),
              style: Theme.of(context).textTheme.displaySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
