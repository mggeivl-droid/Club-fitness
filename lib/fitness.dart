import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class FitnessApp extends StatelessWidget {
  const FitnessApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Al Mouj Community Fitness Club',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFF0F2F5),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0056B3)),
        useMaterial3: true,
      ),
      home: const AuthScreen(),
    );
  }
}

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool isRegister = false;
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  void _submitAuth() {
    final email = _emailCtrl.text.trim();
    final pass = _passCtrl.text.trim();
    final name = _nameCtrl.text.trim();

    if (email.isEmpty || pass.isEmpty || (isRegister && name.isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in all required fields.')),
      );
      return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const MainPassScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F2F5),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Card(
              color: Colors.white,
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Al Mouj Community Fitness\nClub',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0056B3),
                        height: 1.2,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      isRegister ? 'Create New Account' : 'Staff / Member Login',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1F2937),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 18),
                    if (isRegister) ...[
                      TextField(
                        controller: _nameCtrl,
                        decoration: InputDecoration(
                          labelText: 'Full Name',
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    TextField(
                      controller: _emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        labelText: 'Email Address',
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _passCtrl,
                      obscureText: true,
                      decoration: InputDecoration(
                        labelText: 'Password',
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    ElevatedButton(
                      onPressed: _submitAuth,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isRegister
                            ? const Color(0xFF28A745)
                            : const Color(0xFF007BFF),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(
                        isRegister ? 'REGISTER' : 'LOGIN',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextButton(
                      onPressed: () => setState(() => isRegister = !isRegister),
                      style: TextButton.styleFrom(
                        foregroundColor: const Color(0xFF007BFF),
                      ),
                      child: Text(
                        isRegister
                            ? 'Already have an account? Login'
                            : "Don't have an account? Register",
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class PassRecord {
  final String id;
  final String memberName;
  final String packageName;
  final int daysSessions;
  final double totalAmount;

  PassRecord({
    required this.id,
    required this.memberName,
    required this.packageName,
    required this.daysSessions,
    required this.totalAmount,
  });

  factory PassRecord.fromMap(Map<String, dynamic> map) {
    final rawDays = map['days_sessions'];
    final rawTotal = map['total_amount'];
    return PassRecord(
      id: map['id'].toString(),
      memberName: (map['member_name'] ?? '').toString(),
      packageName: (map['package_name'] ?? 'Day Pass').toString(),
      daysSessions: rawDays is int ? rawDays : int.tryParse(rawDays.toString()) ?? 0,
      totalAmount: rawTotal is num
          ? rawTotal.toDouble()
          : double.tryParse(rawTotal.toString()) ?? 0.0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'member_name': memberName,
      'package_name': packageName,
      'days_sessions': daysSessions,
      'total_amount': totalAmount,
    };
  }
}

class MainPassScreen extends StatefulWidget {
  const MainPassScreen({super.key});

  @override
  State<MainPassScreen> createState() => _MainPassScreenState();
}

class _MainPassScreenState extends State<MainPassScreen> {
  final SupabaseClient _supabase = Supabase.instance.client;
  static const String _tableName = 'pass_records';

  final Map<String, double> _rates = const {
    'Day Pass': 5.0,
    'Group Stretch Class': 10.0,
    'Personal Training': 25.0,
  };

  final _nameCtrl = TextEditingController();
  final _daysCtrl = TextEditingController();
  final _totalCtrl = TextEditingController(text: '0.00');

  String _selectedPackage = 'Day Pass';
  bool _fieldsUnlocked = false;
  bool _isBusy = false;
  String? _selectedRecordId;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _daysCtrl.dispose();
    _totalCtrl.dispose();
    super.dispose();
  }

  void _showMsg(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  double? _calculateFeeValue() {
    final name = _nameCtrl.text.trim();
    final days = int.tryParse(_daysCtrl.text.trim());

    if (name.isEmpty) {
      _showMsg('Please enter a Member Name.');
      return null;
    }
    if (days == null || days <= 0) {
      _showMsg('Enter a valid positive number of days/sessions.');
      return null;
    }

    final rate = _rates[_selectedPackage] ?? 5.0;
    final total = rate * days;
    _totalCtrl.text = total.toStringAsFixed(2);
    return total;
  }

  void _onCalculate() {
    if (_calculateFeeValue() != null) {
      setState(() => _fieldsUnlocked = true);
      _showMsg('Fee calculated.');
    }
  }

  Future<void> _onInsert() async {
    if (_isBusy) return;
    final total = _calculateFeeValue();
    if (total == null) return;

    final record = PassRecord(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      memberName: _nameCtrl.text.trim(),
      packageName: _selectedPackage,
      daysSessions: int.parse(_daysCtrl.text.trim()),
      totalAmount: total,
    );

    setState(() => _isBusy = true);
    try {
      await _supabase.from(_tableName).insert(record.toMap());
      _showMsg('Record saved to Supabase.');
    } on PostgrestException catch (e) {
      _showMsg('Database error: ${e.message}');
    } catch (e) {
      _showMsg('Failed to insert record: $e');
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _onUpdate() async {
    if (_isBusy) return;
    if (!_fieldsUnlocked) {
      setState(() => _fieldsUnlocked = true);
      _showMsg('Fields unlocked. Edit values and press UPDATE again.');
      return;
    }

    if (_selectedRecordId == null) {
      _showMsg('Select a record from REPORT VIEW first to update.');
      return;
    }

    final total = _calculateFeeValue();
    if (total == null) return;

    setState(() => _isBusy = true);
    try {
      await _supabase
          .from(_tableName)
          .update({
        'member_name': _nameCtrl.text.trim(),
        'package_name': _selectedPackage,
        'days_sessions': int.parse(_daysCtrl.text.trim()),
        'total_amount': total,
      })
          .eq('id', _selectedRecordId!);
      _showMsg('Record updated in Supabase.');
    } on PostgrestException catch (e) {
      _showMsg('Database error: ${e.message}');
    } catch (e) {
      _showMsg('Failed to update record: $e');
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _onDelete() async {
    if (_isBusy) return;
    if (_selectedRecordId == null) {
      _showMsg('Select a record from REPORT VIEW first to delete.');
      return;
    }

    setState(() => _isBusy = true);
    try {
      await _supabase.from(_tableName).delete().eq('id', _selectedRecordId!);
      _onReset();
      _showMsg('Record deleted from Supabase.');
    } on PostgrestException catch (e) {
      _showMsg('Database error: ${e.message}');
    } catch (e) {
      _showMsg('Failed to delete record: $e');
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _onReportView() async {
    if (_isBusy || !mounted) return;
    setState(() => _isBusy = true);
    List<PassRecord> fetched = [];
    String? errorMsg;

    try {
      final data = await _supabase
          .from(_tableName)
          .select()
          .order('id', ascending: false);
      fetched = (data as List)
          .map((row) => PassRecord.fromMap(Map<String, dynamic>.from(row)))
          .toList();
    } on PostgrestException catch (e) {
      errorMsg = 'Database error: ${e.message}';
    } catch (e) {
      errorMsg = 'Failed to load report: $e';
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }

    if (!mounted) return;
    if (errorMsg != null) {
      _showMsg(errorMsg);
      return;
    }

    await showModalBottomSheet(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(16),
        child: fetched.isEmpty
            ? const Center(child: Text('No records found in Supabase.'))
            : ListView.separated(
          itemCount: fetched.length,
          separatorBuilder: (context, index) => const Divider(),
          itemBuilder: (context, i) {
            final r = fetched[i];
            return ListTile(
              title: Text('${r.memberName} (${r.packageName})'),
              subtitle: Text(
                'Days/Sessions: ${r.daysSessions} | Total: ${r.totalAmount.toStringAsFixed(2)} OMR',
              ),
              onTap: () {
                setState(() {
                  _selectedRecordId = r.id;
                  _nameCtrl.text = r.memberName;
                  _selectedPackage = _rates.containsKey(r.packageName)
                      ? r.packageName
                      : 'Day Pass';
                  _daysCtrl.text = r.daysSessions.toString();
                  _totalCtrl.text = r.totalAmount.toStringAsFixed(2);
                  _fieldsUnlocked = true;
                });
                Navigator.pop(ctx);
              },
            );
          },
        ),
      ),
    );
  }

  void _onReset() {
    setState(() {
      _nameCtrl.clear();
      _daysCtrl.clear();
      _totalCtrl.text = '0.00';
      _selectedPackage = 'Day Pass';
      _selectedRecordId = null;
      _fieldsUnlocked = false;
    });
  }

  void _onClose() {
    SystemNavigator.pop();
  }

  ButtonStyle _actionStyle(Color bg, {Color fg = Colors.white}) {
    return ElevatedButton.styleFrom(
      backgroundColor: bg,
      foregroundColor: fg,
      padding: const EdgeInsets.symmetric(vertical: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      elevation: 0,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F2F5),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Card(
              color: Colors.white,
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Al Mouj Community Fitness Club',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0056B3),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    if (_isBusy) ...[
                      const SizedBox(height: 10),
                      const LinearProgressIndicator(),
                    ],
                    const SizedBox(height: 18),
                    const Text(
                      'Member Name:',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF374151),
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _nameCtrl,
                      enabled: _fieldsUnlocked || _selectedRecordId == null,
                      decoration: InputDecoration(
                        hintText: 'Enter Full Name',
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Select Package/Activity:',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF374151),
                      ),
                    ),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedPackage,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      items: _rates.entries
                          .map(
                            (e) => DropdownMenuItem(
                          value: e.key,
                          child: Text(
                            '${e.key} (${e.value.toStringAsFixed(0)} OMR)',
                          ),
                        ),
                      )
                          .toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _selectedPackage = val);
                      },
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Number of Days / Sessions:',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF374151),
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _daysCtrl,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        hintText: 'E.g., 1, 2, 5',
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Total Amount (OMR):',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF374151),
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _totalCtrl,
                      readOnly: true,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: const Color(0xFFE9ECEF),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _isBusy ? null : _onCalculate,
                            style: _actionStyle(const Color(0xFF17A2B8)),
                            child: const Text(
                              'CALCULATE',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _isBusy ? null : _onReset,
                            style: _actionStyle(const Color(0xFF343A40)),
                            child: const Text(
                              'RESET',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Divider(),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _isBusy ? null : _onInsert,
                            style: _actionStyle(const Color(0xFF28A745)),
                            child: const Text(
                              'INSERT',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _isBusy ? null : _onUpdate,
                            style: _actionStyle(
                              const Color(0xFFFFC107),
                              fg: const Color(0xFF1F2937),
                            ),
                            child: const Text(
                              'UPDATE',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _isBusy ? null : _onDelete,
                            style: _actionStyle(const Color(0xFFDC3545)),
                            child: const Text(
                              'DELETE',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _isBusy ? null : _onReportView,
                            style: _actionStyle(const Color(0xFF6C757D)),
                            child: const Text(
                              'REPORT VIEW',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _isBusy ? null : _onClose,
                            style: _actionStyle(const Color(0xFF868E96)),
                            child: const Text(
                              'CLOSE',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}