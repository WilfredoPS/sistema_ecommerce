// Importa Riverpod para manejar el estado reactivo de la aplicación
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Importa el modelo Empleado (representa al usuario autenticado)
import '../models/empleado.dart';

// Importa el servicio de autenticación que contiene la lógica de login/logout
import '../services/auth_service.dart';


// Define un Provider de tipo NotifierProvider
// AuthNotifier: clase que controla el estado
// AuthState: clase que representa el estado
final authProvider = NotifierProvider<AuthNotifier, AuthState>(AuthNotifier.new);


// Clase que representa el ESTADO de autenticación
class AuthState {

  // Empleado autenticado actualmente (puede ser null si no está logueado)
  final Empleado? currentEmpleado;

  // Indica si el usuario está autenticado
  final bool isAuthenticated;

  // Tienda actualmente seleccionada (puede ser null)
  final String? tiendaActual;

  // Almacén actualmente seleccionado (puede ser null)
  final String? almacenActual;

  // Constructor constante para crear el estado
  // Por defecto isAuthenticated es false
  const AuthState({
    this.currentEmpleado,
    this.isAuthenticated = false,
    this.tiendaActual,
    this.almacenActual
  });
}


// Clase que maneja la lógica de autenticación
// Extiende Notifier para manejar el estado de tipo AuthState
class AuthNotifier extends Notifier<AuthState> {

  // Instancia privada del servicio de autenticación
  final AuthService _authService = AuthService();

  // Método obligatorio que define el estado inicial
  @override
  AuthState build() => const AuthState();

  // Getter para obtener el empleado actual desde el estado
  Empleado? get currentEmpleado => state.currentEmpleado;

  // Getter para saber si está autenticado
  bool get isAuthenticated => state.isAuthenticated;

  // Getter para obtener la tienda actual
  String? get tiendaActual => state.tiendaActual;

  // Getter para obtener el almacén actual
  String? get almacenActual => state.almacenActual;

  // Método para validar permisos usando el AuthService
  bool hasPermission(String permission) => _authService.hasPermission(permission);

  // Método que inicializa el servicio (ej: cargar sesión guardada)
  Future<void> initialize() async {

    // Inicializa el servicio de autenticación
    await _authService.initialize();

    // Actualiza el estado con los datos actuales del servicio
    state = AuthState(
      currentEmpleado: _authService.currentEmpleado,
      isAuthenticated: _authService.isAuthenticated,
      tiendaActual: _authService.tiendaActual,
      almacenActual: _authService.almacenActual,
    );
  }

  // Método para iniciar sesión
  Future<bool> login(String email, String password) async {
    try {

      // Llama al servicio para validar credenciales
      final result = await _authService.login(email, password);

      // Actualiza el estado con los datos del usuario autenticado
      state = AuthState(
        currentEmpleado: _authService.currentEmpleado,
        isAuthenticated: _authService.isAuthenticated,
        tiendaActual: _authService.tiendaActual,
        almacenActual: _authService.almacenActual,
      );

      // Devuelve true o false según el resultado del login
      return result;

    } catch (e) {

      // Re-lanza la excepción para que la UI la maneje
      rethrow;
    }
  }

  // Método para cerrar sesión
  Future<void> logout() async {

    // Llama al servicio para cerrar sesión
    await _authService.logout();

    // Reinicia el estado a su valor inicial
    state = const AuthState();
  }
}




