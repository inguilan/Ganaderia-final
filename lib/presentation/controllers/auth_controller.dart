import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthController extends GetxController {
  final supabase = Supabase.instance.client;
  final RxBool isLoading = false.obs;
  final Rx<User?> currentUser = Rx<User?>(null);
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    currentUser.value = supabase.auth.currentUser;

    supabase.auth.onAuthStateChange.listen((data) {
      currentUser.value = data.session?.user;
    });
  }

  bool get isAuthenticated => currentUser.value != null;
  User? get user => currentUser.value;
  String get userName =>
      user?.userMetadata?['full_name'] ??
      user?.email?.split('@')[0] ??
      'Usuario';
  String get userEmail => user?.email ?? '';

  // Alias para compatibilidad
  Future<bool> signIn({required String email, required String password}) async {
    await signInWithEmail(email, password);
    return isAuthenticated;
  }

  Future<bool> signUp({
    required String email,
    required String password,
    String? fullName,
  }) async {
    await signUpWithEmail(email, password, fullName ?? '');
    return isAuthenticated;
  }

  Future<void> resetPassword({required String email}) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      await supabase.auth.resetPasswordForEmail(email);

      if (Get.context != null) {
        ScaffoldMessenger.of(Get.context!).showSnackBar(
          const SnackBar(
            content: Text('Revisa tu email para restablecer tu contraseña'),
          ),
        );
      }
    } on AuthException catch (error) {
      errorMessage.value = error.message;
    } catch (error) {
      errorMessage.value = 'Error: ${error.toString()}';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> signInWithEmail(String email, String password) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final response = await supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (response.user != null) {
        currentUser.value = response.user;
      }
    } on AuthException catch (error) {
      errorMessage.value = error.message;
    } catch (error) {
      errorMessage.value = 'Error: ${error.toString()}';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> signUpWithEmail(
    String email,
    String password,
    String fullName,
  ) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final response = await supabase.auth.signUp(
        email: email,
        password: password,
        data: {'full_name': fullName},
      );

      if (response.user != null) {
        if (Get.context != null) {
          ScaffoldMessenger.of(
            Get.context!,
          ).showSnackBar(const SnackBar(content: Text('Verifica tu email')));
        }
      }
    } on AuthException catch (error) {
      errorMessage.value = error.message;
    } catch (error) {
      errorMessage.value = 'Error: ${error.toString()}';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> signOut() async {
    try {
      isLoading.value = true;
      await supabase.auth.signOut();
      currentUser.value = null;
    } catch (error) {
      errorMessage.value = 'Error al cerrar sesión';
    } finally {
      isLoading.value = false;
    }
  }

  void clearError() {
    errorMessage.value = '';
  }
}
