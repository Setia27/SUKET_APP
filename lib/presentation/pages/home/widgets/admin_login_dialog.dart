import 'package:flutter/material.dart';

import '../../../../data/repositories/suket_repository.dart';
import '../../admin/admin_dashboard_page.dart';


class AdminLoginDialog extends StatefulWidget {
  final SuketRepository repository;

  const AdminLoginDialog({super.key, required this.repository});

  @override
  State<AdminLoginDialog> createState() => _AdminLoginDialogState();
}

class _AdminLoginDialogState extends State<AdminLoginDialog> {
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _obscureText = true;
  String? _errorMessage;

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    final password = _passwordController.text.trim();
    if (password.isEmpty) {
      setState(() => _errorMessage = 'Masukkan sandi admin terlebih dahulu.');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final isValid = await widget.repository.verifyAdminPassword(password);
      if (!mounted) return;

      if (isValid) {
        Navigator.of(context).pop(); // Tutup dialog
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => AdminDashboardPage(repository: widget.repository),
          ),
        );
      } else {
        setState(() {
          _errorMessage = 'Sandi admin tidak sesuai!';
          _isLoading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Gagal terhubung ke server: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: const Row(
        children: [
          Icon(Icons.admin_panel_settings, color: Color(0xFF1565C0)),
          SizedBox(width: 8),
          Text('Login Admin', style: TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Masukkan kata sandi pengelola Surat Keterangan SMAN 1 Lembang.',
            style: TextStyle(fontSize: 13, color: Colors.black54),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _passwordController,
            obscureText: _obscureText,
            enabled: !_isLoading,
            onSubmitted: (_) => _handleLogin(),
            decoration: InputDecoration(
              labelText: 'Kata Sandi',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              prefixIcon: const Icon(Icons.lock_outline),
              suffixIcon: IconButton(
                icon: Icon(
                  _obscureText ? Icons.visibility_off : Icons.visibility,
                ),
                onPressed: () => setState(() => _obscureText = !_obscureText),
              ),
            ),
          ),
          if (_errorMessage != null) ...[
            const SizedBox(height: 10),
            Text(
              _errorMessage!,
              style: const TextStyle(color: Colors.red, fontSize: 12.5),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        FilledButton.icon(
          onPressed: _isLoading ? null : _handleLogin,
          icon: _isLoading
              ? SizedBox(
                  width: 22,
                  height: 22,
                  child: Image.asset('assets/images/logo_lebah.gif'),
                )
              : const Icon(Icons.login),
          label: Text(_isLoading ? 'Memeriksa...' : 'Masuk'),
        ),
      ],
    );
  }
}
