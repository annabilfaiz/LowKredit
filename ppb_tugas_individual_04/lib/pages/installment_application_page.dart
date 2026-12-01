import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class InstallmentApplicationPage extends StatefulWidget {
  const InstallmentApplicationPage({super.key});

  @override
  State<InstallmentApplicationPage> createState() =>
      _InstallmentApplicationPageState();
}

class _InstallmentSummary {
  const _InstallmentSummary({
    required this.price,
    required this.dp,
    required this.tenor,
    required this.principal,
    required this.monthlyInterestAmount,
    required this.totalInterest,
    required this.monthlyPayment,
    required this.totalInstallment,
    required this.totalCostWithDp,
  });

  final int price;
  final int dp;
  final int tenor;
  final int principal;
  final double monthlyInterestAmount;
  final double totalInterest;
  final double monthlyPayment;
  final double totalInstallment;
  final double totalCostWithDp;
}

class _InstallmentApplicationPageState
    extends State<InstallmentApplicationPage> {
  final _formKey = GlobalKey<FormState>();
  final _dpFieldKey = GlobalKey<FormFieldState<String>>();
  final _nikController = TextEditingController();
  final _phoneController = TextEditingController();
  final _priceController = TextEditingController();
  final _dpController = TextEditingController();
  final _nikFocus = FocusNode();
  final _phoneFocus = FocusNode();
  final _priceFocus = FocusNode();
  final _dpFocus = FocusNode();
  final _tenorFocus = FocusNode();

  static final _nikPattern = RegExp(r'^[0-9]{16}$');
  static final _phonePattern = RegExp(r'^(\+62|0)8[1-9][0-9]{7,10}$');
  static const _minimumPrice = 1000000;
  static const _monthlyInterestRate = 0.015;

  static const _bgNeutral = Color(0xFFF6F8F7);
  static const _textPrimary = Color(0xFF172723);
  static const _textSecondary = Color(0xFF536560);
  static const _textMuted = Color(0xFF6E7F7A);
  static const _accentTeal = Color(0xFF00695C);
  static const _accentTealSoft = Color(0xFFE7F3F1);
  static const _borderNeutral = Color(0xFFD5DFDC);
  static const _borderSubtle = Color(0xFFE6ECEA);
  static const _errorColor = Color(0xFFBA1A1A);
  static const _successGreen = Color(0xFF1B8A5A);

  int _tenor = 3;

  @override
  void dispose() {
    _nikController.dispose();
    _phoneController.dispose();
    _priceController.dispose();
    _dpController.dispose();
    _nikFocus.dispose();
    _phoneFocus.dispose();
    _priceFocus.dispose();
    _dpFocus.dispose();
    _tenorFocus.dispose();
    super.dispose();
  }

  String? _validatePrice(String? value) {
    final price = int.tryParse(value ?? '');
    if (price == null || price < _minimumPrice) {
      return 'Harga minimal Rp1.000.000.';
    }
    return null;
  }

  String? _validateDp(String? value) {
    final dp = int.tryParse(value ?? '');
    if (dp == null) return 'Masukkan uang muka.';
    final price = int.tryParse(_priceController.text);
    if (price == null || price < _minimumPrice) return null;
    if (dp >= price) return 'Uang muka harus lebih kecil dari harga.';
    final minimumDp = price ~/ 5 + (price % 5 == 0 ? 0 : 1);
    if (dp < minimumDp) {
      return 'Uang muka minimal 20% (${_rupiah(minimumDp)}).';
    }
    return null;
  }

  _InstallmentSummary? _calculateSummary() {
    final priceText = _priceController.text;
    final dpText = _dpController.text;
    if (_validatePrice(priceText) != null || _validateDp(dpText) != null) {
      return null;
    }

    final price = int.parse(priceText);
    final dp = int.parse(dpText);
    final principal = price - dp;
    final monthlyInterestAmount = principal * _monthlyInterestRate;
    final totalInterest = monthlyInterestAmount * _tenor;
    final totalInstallment = principal + totalInterest;
    final monthlyPayment = totalInstallment / _tenor;
    final totalCostWithDp = dp + totalInstallment;

    return _InstallmentSummary(
      price: price,
      dp: dp,
      tenor: _tenor,
      principal: principal,
      monthlyInterestAmount: monthlyInterestAmount,
      totalInterest: totalInterest,
      monthlyPayment: monthlyPayment,
      totalInstallment: totalInstallment,
      totalCostWithDp: totalCostWithDp,
    );
  }

  String _rupiah(int amount) {
    final grouped = amount.toString().replaceAllMapped(
          RegExp(r'\B(?=(\d{3})+(?!\d))'),
          (_) => '.',
        );
    return 'Rp$grouped';
  }

  String _maskNik(String nik) {
    if (nik.length <= 4) return nik;
    final lastFour = nik.substring(nik.length - 4);
    return '•••• •••• •••• $lastFour';
  }

  InputDecoration _fieldDecoration({
    required String label,
    String? helperText,
    bool showCurrencyPrefix = false,
  }) {
    final baseBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: _borderNeutral),
    );

    return InputDecoration(
      labelText: label,
      helperText: helperText,
      helperMaxLines: 2,
      errorMaxLines: 2,
      helperStyle: const TextStyle(color: _textSecondary, fontSize: 12),
      labelStyle: const TextStyle(color: _textSecondary),
      floatingLabelStyle: const TextStyle(
        color: _accentTeal,
        fontWeight: FontWeight.w600,
      ),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      prefixIcon: showCurrencyPrefix
          ? const Padding(
              padding: EdgeInsets.only(left: 14, right: 8),
              child: Text(
                'Rp',
                style: TextStyle(
                  color: _textSecondary,
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
            )
          : null,
      prefixIconConstraints: showCurrencyPrefix
          ? const BoxConstraints(minWidth: 0, minHeight: 0)
          : null,
      border: baseBorder,
      enabledBorder: baseBorder,
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _accentTeal, width: 1.6),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _errorColor),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _errorColor, width: 1.6),
      ),
    );
  }

  Widget _sectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: _textPrimary,
        fontSize: 15,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.1,
      ),
    );
  }

  Widget _pillBadge(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _accentTealSoft,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: _accentTeal,
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _detailRow(
    String label,
    String value, {
    String? sublabel,
    bool isBold = false,
    bool isMutedValue = false,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: isBold ? FontWeight.w600 : FontWeight.w400,
                  color: isBold ? _textPrimary : _textSecondary,
                ),
              ),
              if (sublabel != null) ...[
                const SizedBox(height: 2),
                Text(
                  sublabel,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: _textMuted,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(width: 16),
        Text(
          value,
          textAlign: TextAlign.right,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: isBold ? FontWeight.w700 : FontWeight.w600,
            color: isMutedValue ? _textSecondary : _textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildCalculationGroups(
    _InstallmentSummary summary, {
    required bool includeTenorRow,
    required bool includeMonthlyRow,
    required String totalInterestLabel,
  }) {
    final dpPercent = (summary.dp / summary.price * 100).round();
    final monthlyInterestFormatted = _rupiah(
      summary.monthlyInterestAmount.round(),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: _bgNeutral,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _borderSubtle),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _detailRow('Harga barang', _rupiah(summary.price)),
              const SizedBox(height: 10),
              _detailRow(
                'Uang muka (DP $dpPercent%)',
                '- ${_rupiah(summary.dp)}',
                isMutedValue: true,
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 10),
                child: Divider(height: 1, color: _borderNeutral),
              ),
              _detailRow(
                'Pokok pinjaman',
                _rupiah(summary.principal),
                isBold: true,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: _bgNeutral,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _borderSubtle),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (includeTenorRow) ...[
                _detailRow('Tenor cicilan', '${summary.tenor} bulan'),
                const SizedBox(height: 10),
              ],
              _detailRow(
                'Bunga per bulan',
                monthlyInterestFormatted,
                sublabel: '1,5% × ${_rupiah(summary.principal)}',
              ),
              const SizedBox(height: 10),
              _detailRow(
                totalInterestLabel,
                _rupiah(summary.totalInterest.round()),
                sublabel: '$monthlyInterestFormatted × ${summary.tenor} bulan',
              ),
              if (includeMonthlyRow) ...[
                const SizedBox(height: 10),
                _detailRow(
                  'Cicilan per bulan',
                  _rupiah(summary.monthlyPayment.round()),
                  isBold: true,
                ),
              ],
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 10),
                child: Divider(height: 1, color: _borderNeutral),
              ),
              _detailRow(
                'Total angsuran selama tenor',
                _rupiah(summary.totalInstallment.round()),
                sublabel: 'Pokok pinjaman + total bunga',
                isBold: true,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _buildTotalCostHighlight(
          _rupiah(summary.totalCostWithDp.round()),
        ),
      ],
    );
  }

  Widget _buildTotalCostHighlight(String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: _accentTealSoft,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _accentTeal.withValues(alpha: 0.22)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Total biaya termasuk DP',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: _textPrimary,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'DP + total angsuran selama tenor',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: _textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w800,
              color: _accentTeal,
            ),
          ),
        ],
      ),
    );
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final summary = _calculateSummary();
    if (summary == null) return;

    final maskedNik = _maskNik(_nikController.text.trim());
    final phone = _phoneController.text.trim();

    showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.white,
        insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(
                          child: Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              color: _successGreen.withValues(alpha: 0.12),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.check_circle_rounded,
                              color: _successGreen,
                              size: 28,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Pengajuan Berhasil',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: _textPrimary,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Formulir berhasil divalidasi. Ini adalah simulasi lokal.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: _textSecondary,
                            fontSize: 12.5,
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 14),
                        _sectionHeader('Data pemohon'),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: _bgNeutral,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: _borderSubtle),
                          ),
                          child: Column(
                            children: [
                              _detailRow('NIK', maskedNik),
                              const SizedBox(height: 8),
                              _detailRow('Nomor WhatsApp', phone),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 8,
                          runSpacing: 4,
                          children: [
                            _sectionHeader('Rincian cicilan'),
                            _pillBadge('${summary.tenor} bulan · 1,5%/bln'),
                          ],
                        ),
                        const SizedBox(height: 8),
                        _buildCalculationGroups(
                          summary,
                          includeTenorRow: true,
                          includeMonthlyRow: true,
                          totalInterestLabel: 'Total bunga selama tenor',
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                FilledButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  style: FilledButton.styleFrom(
                    backgroundColor: _accentTeal,
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Tutup',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryCard(_InstallmentSummary? summary) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _borderNeutral),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              const Text(
                'Ringkasan cicilan',
                style: TextStyle(
                  color: _textPrimary,
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              _pillBadge('Bunga flat 1,5% per bulan'),
            ],
          ),
          if (summary != null) ...[
            const SizedBox(height: 16),
            const Text(
              'Cicilan per bulan',
              style: TextStyle(
                color: _textSecondary,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              _rupiah(summary.monthlyPayment.round()),
              style: const TextStyle(
                color: _accentTeal,
                fontSize: 28,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.4,
              ),
            ),
            const Divider(height: 26, color: _borderSubtle),
            _buildCalculationGroups(
              summary,
              includeTenorRow: false,
              includeMonthlyRow: false,
              totalInterestLabel: 'Total bunga (${summary.tenor} bulan)',
            ),
          ] else ...[
            const Divider(height: 24, color: _borderSubtle),
            const Text(
              'Lengkapi harga barang (minimal Rp1.000.000) dan uang muka minimal 20% untuk melihat simulasi cicilan.',
              style: TextStyle(
                color: _textSecondary,
                fontSize: 13.5,
                height: 1.45,
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final summary = _calculateSummary();

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: _bgNeutral,
        resizeToAvoidBottomInset: true,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Pengajuan Cicilan',
                    style: TextStyle(
                      color: _textPrimary,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Simulasi cicilan barang elektronik',
                    style: TextStyle(
                      color: _textSecondary,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 24),
                  _sectionHeader('Data pemohon'),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _nikController,
                    focusNode: _nikFocus,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    textInputAction: TextInputAction.next,
                    onFieldSubmitted: (_) => _phoneFocus.requestFocus(),
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    scrollPadding: const EdgeInsets.only(bottom: 100),
                    style: const TextStyle(color: _textPrimary),
                    decoration: _fieldDecoration(label: 'NIK'),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'NIK wajib diisi.';
                      }
                      return _nikPattern.hasMatch(value)
                          ? null
                          : 'NIK harus tepat 16 digit angka.';
                    },
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _phoneController,
                    focusNode: _phoneFocus,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    onFieldSubmitted: (_) => _priceFocus.requestFocus(),
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    scrollPadding: const EdgeInsets.only(bottom: 100),
                    style: const TextStyle(color: _textPrimary),
                    decoration: _fieldDecoration(label: 'Nomor WhatsApp aktif'),
                    validator: (value) {
                      final phone = value?.trim() ?? '';
                      if (phone.isEmpty) return 'Nomor WhatsApp wajib diisi.';
                      return _phonePattern.hasMatch(phone)
                          ? null
                          : 'Gunakan format 08… atau +628… yang valid.';
                    },
                  ),
                  const SizedBox(height: 24),
                  _sectionHeader('Detail cicilan'),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _priceController,
                    focusNode: _priceFocus,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(12),
                    ],
                    textInputAction: TextInputAction.next,
                    onFieldSubmitted: (_) => _dpFocus.requestFocus(),
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    scrollPadding: const EdgeInsets.only(bottom: 100),
                    style: const TextStyle(color: _textPrimary),
                    onChanged: (_) {
                      if (_dpController.text.isNotEmpty) {
                        _dpFieldKey.currentState?.validate();
                      }
                      setState(() {});
                    },
                    decoration: _fieldDecoration(
                      label: 'Harga barang',
                      showCurrencyPrefix: true,
                    ),
                    validator: _validatePrice,
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    key: _dpFieldKey,
                    controller: _dpController,
                    focusNode: _dpFocus,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(12),
                    ],
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _dpFocus.unfocus(),
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    scrollPadding: const EdgeInsets.only(bottom: 100),
                    style: const TextStyle(color: _textPrimary),
                    onChanged: (_) => setState(() {}),
                    decoration: _fieldDecoration(
                      label: 'Uang muka (DP)',
                      helperText: 'Minimal 20% dari harga barang',
                      showCurrencyPrefix: true,
                    ),
                    validator: _validateDp,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Tenor',
                    style: TextStyle(
                      color: _textSecondary,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Focus(
                    focusNode: _tenorFocus,
                    child: SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<int>(
                        segments: const [
                          ButtonSegment<int>(
                            value: 3,
                            label: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text('3 bulan'),
                            ),
                          ),
                          ButtonSegment<int>(
                            value: 6,
                            label: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text('6 bulan'),
                            ),
                          ),
                          ButtonSegment<int>(
                            value: 12,
                            label: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text('12 bulan'),
                            ),
                          ),
                        ],
                        selected: {_tenor},
                        showSelectedIcon: false,
                        onSelectionChanged: (selection) {
                          setState(() => _tenor = selection.first);
                        },
                        style: SegmentedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: _textPrimary,
                          selectedBackgroundColor: _accentTeal,
                          selectedForegroundColor: Colors.white,
                          side: const BorderSide(color: _borderNeutral),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  _buildSummaryCard(summary),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: _submit,
                    style: FilledButton.styleFrom(
                      backgroundColor: _accentTeal,
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Ajukan Cicilan',
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
