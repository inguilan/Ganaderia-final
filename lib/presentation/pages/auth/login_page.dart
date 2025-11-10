import 'dart:ui';

import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/constants/app_colors.dart';
import '../../controllers/auth_controller.dart';
import 'register_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });

    final authController = Get.find<AuthController>();
    try {
      await authController.signInWithEmail(
        _emailController.text.trim(),
        _passwordController.text,
      );

      if (authController.isAuthenticated) {
        if (mounted) Get.snackbar('Éxito', 'Sesión iniciada', snackPosition: SnackPosition.BOTTOM);
      } else {
        setState(() => _error = 'No se pudo iniciar sesión. Revisa tus credenciales.');
      }
    } catch (e) {
      setState(() => _error = 'Error al iniciar sesión: ${e.toString()}');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _sendMagicLink() async {
    final email = _emailController.text.trim();
    if (email.isEmpty || !GetUtils.isEmail(email)) {
      Get.snackbar('Correo inválido', 'Introduce un correo válido', snackPosition: SnackPosition.BOTTOM);
      return;
    }
    setState(() => _loading = true);
    try {
      await Supabase.instance.client.auth.signInWithOtp(email: email);
      Get.snackbar('Enviado', 'Revisa tu correo para el enlace mágico', snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      Get.snackbar('Error', 'No se pudo enviar el enlace mágico: ${e.toString()}', snackPosition: SnackPosition.BOTTOM);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _resetPassword() async {
    final email = _emailController.text.trim();
    if (email.isEmpty || !GetUtils.isEmail(email)) {
      Get.snackbar('Correo inválido', 'Introduce un correo válido', snackPosition: SnackPosition.BOTTOM);
      return;
    }
    setState(() => _loading = true);
    try {
      await Get.find<AuthController>().resetPassword(email: email);
      Get.snackbar('Enviado', 'Revisa tu correo para restablecer la contraseña', snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      Get.snackbar('Error', 'No se pudo enviar email: ${e.toString()}', snackPosition: SnackPosition.BOTTOM);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isSmall = size.width < 600;

    return Scaffold(
      body: Stack(
        children: [
          // Fondo degradado
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF0F9D58), Color(0xFF43A047)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),

          // Centro: tarjeta translúcida con blur
          Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: isSmall ? 16 : 48, vertical: 40),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white.withOpacity(0.12)),
                        boxShadow: [
                          BoxShadow(color: Colors.black.withOpacity(0.25), blurRadius: 12, offset: const Offset(0, 6)),
                        ],
                      ),
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ElasticIn(
                            child: Container(
                              width: 96,
                              height: 96,
                              decoration: BoxDecoration(
                                );
                              }
                            }
                              ),
                              const SizedBox(height: 16),
                              FadeInUp(
                                duration: const Duration(milliseconds: 600),
                                child: Column(
                                  children: [
                                    Text('Ganadería App', style: TextStyle(fontSize: isSmall ? 22 : 26, fontWeight: FontWeight.bold, color: Colors.white)),
                                    const SizedBox(height: 6),
                                    Text('Gestiona tu campo y animales', style: TextStyle(color: Colors.white70)),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 20),

                              Form(
                                key: _formKey,
                                child: Column(
                                  children: [
                                    TextFormField(
                                      controller: _emailController,
                                      keyboardType: TextInputType.emailAddress,
                                      style: const TextStyle(color: Colors.white),
                                      decoration: InputDecoration(
                                        labelText: 'Correo electrónico',
                                        labelStyle: TextStyle(color: Colors.white70),
                                        prefixIcon: const Icon(Icons.email_outlined, color: Colors.white70),
                                        filled: true,
                                        fillColor: Colors.white.withOpacity(0.06),
                                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                                      ),
                                      validator: (v) {
                                        if (v == null || v.isEmpty) return 'Introduce tu email';
                                        if (!GetUtils.isEmail(v)) return 'Email no válido';
                                        return null;
                                      },
                                    ),
                                    const SizedBox(height: 12),
                                    TextFormField(
                                      controller: _passwordController,
                                      obscureText: _obscurePassword,
                                      style: const TextStyle(color: Colors.white),
                                      decoration: InputDecoration(
                                        labelText: 'Contraseña',
                                        labelStyle: TextStyle(color: Colors.white70),
                                        prefixIcon: const Icon(Icons.lock_outline, color: Colors.white70),
                                        suffixIcon: IconButton(
                                          icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility, color: Colors.white70),
                                          onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                                        ),
                                        filled: true,
                                        fillColor: Colors.white.withOpacity(0.06),
                                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                                      ),
                                      validator: (v) {
                                        if (v == null || v.isEmpty) return 'Introduce la contraseña';
                                        if (v.length < 6) return 'La contraseña debe tener al menos 6 caracteres';
                                        return null;
                                      },
                                    ),
                                    const SizedBox(height: 16),

                                    if (_error != null) ...[
                                      Text(_error!, style: const TextStyle(color: Colors.redAccent)),
                                      const SizedBox(height: 8),
                                    ],

                                    SizedBox(
                                      width: double.infinity,
                                      child: ElevatedButton(
                                        onPressed: _loading ? null : _handleLogin,
                                        style: ElevatedButton.styleFrom(
                                          padding: const EdgeInsets.symmetric(vertical: 14),
                                          backgroundColor: Colors.white.withOpacity(0.14),
                                          foregroundColor: Colors.white,
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                        ),
                                        child: _loading
                                            ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                                            : const Text('Iniciar sesión'),
                                      ),
                                    ),

                                    const SizedBox(height: 12),

                                    Row(
                                      children: [
                                        Expanded(
                                          child: OutlinedButton(
                                            onPressed: _loading ? null : _sendMagicLink,
                                            style: OutlinedButton.styleFrom(
                                              foregroundColor: Colors.white,
                                              side: BorderSide(color: Colors.white.withOpacity(0.12)),
                                            ),
                                            child: const Text('Enviar enlace mágico'),
                                          ),
                                        ),
                                      ],
                                    ),

                                    const SizedBox(height: 8),

                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        TextButton(
                                          onPressed: _loading ? null : _resetPassword,
                                          child: Text('Olvidé mi contraseña', style: TextStyle(color: Colors.white.withOpacity(0.85))),
                                        ),
                                        TextButton(
                                          onPressed: _loading
                                              ? null
                                              : () {
                                                  Get.to(() => const RegisterPage());
                                                },
                                          child: Text('Crear cuenta', style: TextStyle(color: Colors.white.withOpacity(0.85))),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      }
    }
                      FadeInUp(

                        duration: const Duration(milliseconds: 1300),                // Formulario            child: const Text('Cancelar'),            child: const Text('Cancelar'),

                        child: Wrap(

                          alignment: WrapAlignment.center,                FadeInUp(

                          children: [

                            Text(                  delay: const Duration(milliseconds: 400),          ),          ),

                              '¿Necesita una cuenta? ',

                              style: TextStyle(                  child: Container(

                                color: Colors.white.withOpacity(0.8),

                                fontSize: isSmallScreen ? 13 : 14,                    padding: const EdgeInsets.all(24),          ElevatedButton(          ElevatedButton(

                              ),

                            ),                    decoration: BoxDecoration(

                            TextButton(

                              onPressed: () {                      color: Colors.white,            onPressed: () {            onPressed: () {

                                Get.to(() => const RegisterPage());

                              },                      borderRadius: BorderRadius.circular(12),

                              child: Text(

                                'Regístrese',                    ),              authController.resetPassword(email: emailController.text.trim());              authController.resetPassword(email: emailController.text.trim());

                                style: TextStyle(

                                  color: Colors.white,                    child: Form(

                                  fontSize: isSmallScreen ? 13 : 14,

                                  fontWeight: FontWeight.bold,                      key: _formKey,              Get.back();              Get.back();

                                ),

                              ),                      child: Column(

                            ),

                          ],                        children: [            },            },

                        ),

                      ),                          TextFormField(

                    ],

                  ),                            controller: _emailController,            child: const Text('Enviar'),            child: const Text('Enviar'),

                ),

              ),                            decoration: const InputDecoration(

            ),

          ),                              labelText: 'Correo Electrónico',          ),          ),

        ),

      ),                              prefixIcon: Icon(Icons.email_outlined),

    );

  }                              border: OutlineInputBorder(),        ],        ],

}
                            ),

                            keyboardType: TextInputType.emailAddress,      ),      ),

                            validator: (value) {

                              if (value == null || value.isEmpty) {    );    );

                                return 'Por favor ingrese su email';

                              }  }  }

                              if (!value.contains('@')) {

                                return 'Por favor ingrese un email válido';

                              }

                              return null;  @override  @override

                            },

                          ),  Widget build(BuildContext context) {  Widget build(BuildContext context) {

                          const SizedBox(height: 16),

                          TextFormField(    return Scaffold(    final size = MediaQuery.of(context).size;

                            controller: _passwordController,

                            obscureText: _obscurePassword,      backgroundColor: AppColors.primaryGreen, // Fondo verde sólido como en la imagen

                            decoration: InputDecoration(

                              labelText: 'Contraseña',      body: SafeArea(    return Scaffold(

                              prefixIcon: const Icon(Icons.lock_outline),

                              suffixIcon: IconButton(        child: SingleChildScrollView(      backgroundColor: AppColors.primaryGreen, // Fondo verde sólido

                                icon: Icon(

                                  _obscurePassword          child: Padding(      body: SafeArea(

                                      ? Icons.visibility_outlined

                                      : Icons.visibility_off_outlined,            padding: const EdgeInsets.symmetric(horizontal: 24.0),        child: SingleChildScrollView(

                                ),

                                onPressed: () {            child: Column(          child: Padding(

                                  setState(() {

                                    _obscurePassword = !_obscurePassword;              children: [            padding: const EdgeInsets.symmetric(horizontal: 24.0),

                                  });

                                },                const SizedBox(height: 60),            child: Column(

                              ),

                              border: const OutlineInputBorder(),                // Logo y título - igual que en la imagen              children: [

                            ),

                            validator: (value) {                FadeInDown(                const SizedBox(height: 60),

                              if (value == null || value.isEmpty) {

                                return 'Por favor ingrese su contraseña';                  child: Container(                // Logo y título

                              }

                              if (value.length < 6) {                    width: 80,                FadeInDown(

                                return 'La contraseña debe tener al menos 6 caracteres';

                              }                    height: 80,                  child: Container(

                              return null;

                            },                    decoration: const BoxDecoration(                    padding: const EdgeInsets.all(20),

                          ),

                          const SizedBox(height: 24),                      color: Colors.white,                    decoration: const BoxDecoration(

                          SizedBox(

                            width: double.infinity,                      shape: BoxShape.circle,                      color: Colors.white,

                            height: 48,

                            child: ElevatedButton(                    ),                      shape: BoxShape.circle,

                              onPressed: _handleLogin,

                              style: ElevatedButton.styleFrom(                    child: const Icon(                    ),

                                backgroundColor: AppColors.primaryGreen,

                                foregroundColor: Colors.white,                      Icons.agriculture_outlined, // Ícono de ganadería                    child: const Icon(

                                shape: RoundedRectangleBorder(

                                  borderRadius: BorderRadius.circular(8),                      size: 45,                      Icons.agriculture_outlined, // Ícono de ganadería

                                ),

                              ),                      color: AppColors.primaryGreen,                      size: 50,

                              child: Obx(() {

                                return authController.isLoading.value                    ),                      color: AppColors.primaryGreen,

                                    ? const CircularProgressIndicator(

                                        color: Colors.white,                  ),                    ),

                                        strokeWidth: 2,

                                      )                ),                  ),

                                    : const Text(

                                        'Iniciar Sesión',                const SizedBox(height: 30),                ),

                                        style: TextStyle(

                                          fontSize: 16,                FadeInDown(                const SizedBox(height: 30),

                                          fontWeight: FontWeight.w600,

                                        ),                  delay: const Duration(milliseconds: 200),                FadeInDown(

                                      );

                              }),                  child: const Text(                  delay: const Duration(milliseconds: 200),

                            ),

                          ),                    'Ganadería App',                  child: const Text(

                        ],

                      ),                    style: TextStyle(                    'Ganadería App',

                    ),

                  ),                      fontSize: 28,                    style: TextStyle(

                ),

                const SizedBox(height: 20),                      fontWeight: FontWeight.bold,                      fontSize: 32,

                FadeInUp(

                  delay: const Duration(milliseconds: 500),                      color: Colors.white,                      fontWeight: FontWeight.bold,

                  child: TextButton(

                    onPressed: _showForgotPasswordDialog,                    ),                      color: Colors.white,

                    child: const Text(

                      '¿Olvidó su contraseña?',                  ),                    ),

                      style: TextStyle(

                        color: Colors.white,                ),                  ),

                        fontSize: 14,

                      ),                const SizedBox(height: 8),                ),

                    ),

                  ),                FadeInDown(                const SizedBox(height: 8),

                ),

                const SizedBox(height: 20),                  delay: const Duration(milliseconds: 300),                FadeInDown(

                FadeInUp(

                  delay: const Duration(milliseconds: 600),                  child: const Text(                  delay: const Duration(milliseconds: 300),

                  child: Row(

                    mainAxisAlignment: MainAxisAlignment.center,                    'Sistema de Gestión Ganadera',                  child: const Text(

                    children: [

                      const Text(                    style: TextStyle(                    'Sistema de Gestión Ganadera',

                        'Necesita una cuenta? ',

                        style: TextStyle(                      fontSize: 14,                    style: TextStyle(

                          color: Colors.white,

                          fontSize: 14,                      color: Colors.white70,                      fontSize: 16,

                        ),

                      ),                    ),                      color: Colors.white70,

                      TextButton(

                        onPressed: () {                    textAlign: TextAlign.center,                    ),

                          Get.to(() => const RegisterPage());

                        },                  ),                    textAlign: TextAlign.center,

                        style: TextButton.styleFrom(

                          padding: const EdgeInsets.symmetric(horizontal: 4),                ),                  ),

                        ),

                        child: const Text(                const SizedBox(height: 50),                ),

                          'Regístrese',

                          style: TextStyle(                // Formulario - estilo como en la imagen                const SizedBox(height: 60),

                            color: Colors.white,

                            fontWeight: FontWeight.bold,                FadeInUp(                // Formulario

                            fontSize: 14,

                            decoration: TextDecoration.underline,                  delay: const Duration(milliseconds: 400),                FadeInUp(

                          ),

                        ),                  child: Container(                  delay: const Duration(milliseconds: 400),

                      ),

                    ],                    padding: const EdgeInsets.all(24),                  child: Form(

                  ),

                ),                    decoration: BoxDecoration(                    key: _formKey,

                const SizedBox(height: 40),

              ],                      color: Colors.white,                    child: Column(

            ),

          ),                      borderRadius: BorderRadius.circular(12),                      children: [

        ),

      ),                    ),                        // Campo Email

    );

  }                    child: Form(                        Container(

}
                      key: _formKey,                          decoration: BoxDecoration(

                      child: Column(                            color: Colors.white,

                        children: [                            borderRadius: BorderRadius.circular(8),

                          // Campo Email                          ),

                          TextFormField(                          child: TextFormField(

                            controller: _emailController,                            controller: _emailController,

                            decoration: const InputDecoration(                            decoration: const InputDecoration(

                              labelText: 'Correo Electrónico',                              labelText: 'Correo Electrónico',

                              prefixIcon: Icon(Icons.email_outlined),                              prefixIcon: Icon(Icons.email_outlined),

                              border: OutlineInputBorder(),                              border: OutlineInputBorder(

                            ),                                borderSide: BorderSide.none,

                            keyboardType: TextInputType.emailAddress,                              ),

                            validator: (value) {                              contentPadding: EdgeInsets.symmetric(

                              if (value == null || value.isEmpty) {                                horizontal: 16,

                                return 'Por favor ingrese su email';                                vertical: 16,

                              }                              ),

                              if (!value.contains('@')) {                            ),

                                return 'Por favor ingrese un email válido';                            validator: (value) {

                              }                              if (value == null || value.isEmpty) {

                              return null;                                return 'Por favor ingrese su email';

                            },                              }

                          ),                              if (!value.contains('@')) {

                          const SizedBox(height: 16),                                return 'Por favor ingrese un email válido';

                          // Campo Contraseña                              }

                          TextFormField(                              return null;

                            controller: _passwordController,                            },

                            obscureText: _obscurePassword,                          ),

                            decoration: InputDecoration(                        ),

                              labelText: 'Contraseña',                        const SizedBox(height: 16),

                              prefixIcon: const Icon(Icons.lock_outline),                        // Campo Contraseña

                              suffixIcon: IconButton(                        Container(

                                icon: Icon(                          decoration: BoxDecoration(

                                  _obscurePassword                            color: Colors.white,

                                      ? Icons.visibility_outlined                            borderRadius: BorderRadius.circular(8),

                                      : Icons.visibility_off_outlined,                          ),

                                ),                          child: TextFormField(

                                onPressed: () {                            controller: _passwordController,

                                  setState(() {                            obscureText: _obscurePassword,

                                    _obscurePassword = !_obscurePassword;                            decoration: InputDecoration(

                                  });                              labelText: 'Contraseña',

                                },                              prefixIcon: const Icon(Icons.lock_outline),

                              ),                              suffixIcon: IconButton(

                              border: const OutlineInputBorder(),                                icon: Icon(

                            ),                                  _obscurePassword

                            validator: (value) {                                      ? Icons.visibility_outlined

                              if (value == null || value.isEmpty) {                                      : Icons.visibility_off_outlined,

                                return 'Por favor ingrese su contraseña';                                ),

                              }                                onPressed: () {

                              if (value.length < 6) {                                  setState(() {

                                return 'La contraseña debe tener al menos 6 caracteres';                                    _obscurePassword = !_obscurePassword;

                              }                                  });

                              return null;                                },

                            },                              ),

                          ),                              border: const OutlineInputBorder(

                          const SizedBox(height: 24),                                borderSide: BorderSide.none,

                          // Botón Iniciar Sesión - Verde como en la imagen                              ),

                          SizedBox(                              contentPadding: const EdgeInsets.symmetric(

                            width: double.infinity,                                horizontal: 16,

                            height: 48,                                vertical: 16,

                            child: ElevatedButton(                              ),

                              onPressed: _handleLogin,                            ),

                              style: ElevatedButton.styleFrom(                            validator: (value) {

                                backgroundColor: AppColors.primaryGreen,                              if (value == null || value.isEmpty) {

                                foregroundColor: Colors.white,                                return 'Por favor ingrese su contraseña';

                                shape: RoundedRectangleBorder(                              }

                                  borderRadius: BorderRadius.circular(8),                              if (value.length < 6) {

                                ),                                return 'La contraseña debe tener al menos 6 caracteres';

                              ),                              }

                              child: Obx(() {                              return null;

                                return authController.isLoading.value                            },

                                    ? const CircularProgressIndicator(                          ),

                                        color: Colors.white,                        ),

                                        strokeWidth: 2,                        const SizedBox(height: 32),

                                      )                        // Botón Iniciar Sesión

                                    : const Text(                        SizedBox(

                                        'Iniciar Sesión',                          width: double.infinity,

                                        style: TextStyle(                          height: 50,

                                          fontSize: 16,                          child: ElevatedButton(

                                          fontWeight: FontWeight.w600,                            onPressed: _handleLogin,

                                        ),                            style: ElevatedButton.styleFrom(

                                      );                              backgroundColor: AppColors.darkGreen,

                              }),                              foregroundColor: Colors.white,

                            ),                              shape: RoundedRectangleBorder(

                          ),                                borderRadius: BorderRadius.circular(8),

                        ],                              ),

                      ),                            ),

                    ),                            child: Obx(() {

                  ),                              return authController.isLoading.value

                ),                                  ? const CircularProgressIndicator(

                const SizedBox(height: 20),                                      color: Colors.white,

                // ¿Olvidó su contraseña?                                    )

                FadeInUp(                                  : const Text(

                  delay: const Duration(milliseconds: 500),                                      'Iniciar Sesión',

                  child: TextButton(                                      style: TextStyle(

                    onPressed: _showForgotPasswordDialog,                                        fontSize: 16,

                    child: const Text(                                        fontWeight: FontWeight.bold,

                      '¿Olvidó su contraseña?',                                      ),

                      style: TextStyle(                                    );

                        color: Colors.white,                            }),

                        fontSize: 14,                          ),

                      ),                        ),

                    ),                        const SizedBox(height: 16),

                  ),                        // ¿Olvidó su contraseña?

                ),                        TextButton(

                const SizedBox(height: 20),                          onPressed: _showForgotPasswordDialog,

                // ¿Necesita una cuenta?                          child: const Text(

                FadeInUp(                            '¿Olvidó su contraseña?',

                  delay: const Duration(milliseconds: 600),                            style: TextStyle(

                  child: Row(                              color: Colors.white,

                    mainAxisAlignment: MainAxisAlignment.center,                              fontSize: 14,

                    children: [                            ),

                      const Text(                          ),

                        'Necesita una cuenta? ',                        ),

                        style: TextStyle(                        const SizedBox(height: 32),

                          color: Colors.white,                        // ¿Necesita una cuenta?

                          fontSize: 14,                        Row(

                        ),                          mainAxisAlignment: MainAxisAlignment.center,

                      ),                          children: [

                      TextButton(                            const Text(

                        onPressed: () {                              'Necesita una cuenta? ',

                          Get.to(() => const RegisterPage());                              style: TextStyle(

                        },                                color: Colors.white,

                        style: TextButton.styleFrom(                                fontSize: 14,

                          padding: const EdgeInsets.symmetric(horizontal: 4),                              ),

                        ),                            ),

                        child: const Text(                            TextButton(

                          'Regístrese',                              onPressed: () {

                          style: TextStyle(                                Get.to(() => const RegisterPage());

                            color: Colors.white,                              },

                            fontWeight: FontWeight.bold,                              child: const Text(

                            fontSize: 14,                                'Regístrese',

                            decoration: TextDecoration.underline,                                style: TextStyle(

                          ),                                  color: Colors.white,

                        ),                                  fontWeight: FontWeight.bold,

                      ),                                  fontSize: 14,

                    ],                                ),

                  ),                              ),

                ),                            ),

                const SizedBox(height: 40),                          ],

              ],                        ),

            ),                      ],

          ),                    ),

        ),                  ),

      ),                ),

    );              ],

  }            ),

}          ),
        ),
      ),
    );
  }
                                    child: Column(
                                      children: [
                                        Text(
                                          'Iniciar Sesión',
                                          style: TextStyle(
                                            fontSize: isSmallScreen ? 20 : 24,
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.primaryGreen,
                                          ),
                                        ),
                                        SizedBox(
                                          height: isSmallScreen ? 16 : 24,
                                        ),
                                        TextFormField(
                                          controller: _emailController,
                                          decoration: InputDecoration(
                                            labelText: 'Correo Electrónico',
                                            prefixIcon: const Icon(
                                              FeatherIcons.mail,
                                            ),
                                            border: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                          ),
                                          keyboardType:
                                              TextInputType.emailAddress,
                                          validator: (value) {
                                            if (value == null ||
                                                value.isEmpty) {
                                              return 'Por favor ingresa tu correo';
                                            }
                                            if (!GetUtils.isEmail(value)) {
                                              return 'Ingresa un correo válido';
                                            }
                                            return null;
                                          },
                                        ),
                                        const SizedBox(height: 16),
                                        TextFormField(
                                          controller: _passwordController,
                                          decoration: InputDecoration(
                                            labelText: 'Contraseña',
                                            prefixIcon: const Icon(
                                              FeatherIcons.lock,
                                            ),
                                            suffixIcon: IconButton(
                                              icon: Icon(
                                                _obscurePassword
                                                    ? FeatherIcons.eyeOff
                                                    : FeatherIcons.eye,
                                              ),
                                              onPressed: () {
                                                setState(() {
                                                  _obscurePassword =
                                                      !_obscurePassword;
                                                });
                                              },
                                            ),
                                            border: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                          ),
                                          obscureText: _obscurePassword,
                                          validator: (value) {
                                            if (value == null ||
                                                value.isEmpty) {
                                              return 'Por favor ingresa tu contraseña';
                                            }
                                            if (value.length < 6) {
                                              return 'La contraseña debe tener al menos 6 caracteres';
                                            }
                                            return null;
                                          },
                                        ),
                                        const SizedBox(height: 8),
                                        Align(
                                          alignment: Alignment.centerRight,
                                          child: TextButton(
                                            onPressed:
                                                _showForgotPasswordDialog,
                                            child: Text(
                                              '¿Olvidaste tu contraseña?',
                                              style: TextStyle(
                                                color: AppColors.primaryGreen,
                                                fontSize: isSmallScreen
                                                    ? 12
                                                    : 14,
                                              ),
                                            ),
                                          ),
                                        ),
                                        SizedBox(
                                          height: isSmallScreen ? 16 : 24,
                                        ),
                                        Obx(() {
                                          return SizedBox(
                                            width: double.infinity,
                                            height: 50,
                                            child: ElevatedButton(
                                              onPressed:
                                                  authController.isLoading.value
                                                  ? null
                                                  : _handleLogin,
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor:
                                                    AppColors.primaryGreen,
                                                foregroundColor: Colors.white,
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(12),
                                                ),
                                                elevation: 2,
                                              ),
                                              child:
                                                  authController.isLoading.value
                                                  ? const SizedBox(
                                                      height: 24,
                                                      width: 24,
                                                      child:
                                                          CircularProgressIndicator(
                                                            color: Colors.white,
                                                            strokeWidth: 2,
                                                          ),
                                                    )
                                                  : const Text(
                                                      'Iniciar Sesión',
                                                      style: TextStyle(
                                                        fontSize: 16,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                      ),
                                                    ),
                                            ),
                                          );
                                        }),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(height: isSmallScreen ? 16 : 24),
                              FadeInUp(
                                delay: const Duration(milliseconds: 500),
                                child: Wrap(
                                  alignment: WrapAlignment.center,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Text(
                                      '¿No tienes una cuenta?',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: isSmallScreen ? 13 : 14,
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: () {
                                        Get.to(() => const RegisterPage());
                                      },
                                      child: Text(
                                        'Regístrate',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: isSmallScreen ? 13 : 14,
                                        ),
                                      ),
                                    ),
                                  ],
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
            },
          ),
        ),
      ),
    );
  }
}
