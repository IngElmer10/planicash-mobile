# PlaniCash - App Móvil de Gestión Financiera Personal 💰

Aplicación móvil multiplataforma desarrollada con Flutter para gestión de finanzas personales con integración de pagos Stripe.

## Características principales

- 🔐 **Autenticación segura** con JWT
- 💳 **Pagos con Stripe** usando Payment Sheet nativo
- 📊 **Gestión de cuentas** bancarias y efectivo
- 💸 **Registro de transacciones** (ingresos y egresos)
- 📈 **Presupuestos personalizados** por categoría
- 🎯 **Categorías** predefinidas y personalizadas
- 📱 **Entrada por voz** con reconocimiento de voz
- 💎 **Planes de suscripción** (Freemium, Estándar, Pro)
- 🌓 **Modo oscuro** y temas personalizables
- 📊 **Gráficos y estadísticas** de gastos

## Tecnologías

- **Framework**: Flutter 3.27.x / Dart 3.6.x
- **State Management**: Provider
- **HTTP Client**: Dio
- **Pagos**: Stripe Flutter SDK
- **UI**: Material Design 3
- **Gráficos**: fl_chart
- **Reconocimiento de voz**: speech_to_text
- **Cámara**: image_picker

## Requisitos previos

- Flutter SDK >= 3.27.0
- Dart SDK >= 3.6.0
- Android Studio / Xcode (para desarrollo móvil)
- Backend API funcionando (ver repositorio backend)

## Instalación

1. **Clonar el repositorio**
```bash
git clone https://github.com/IngElmer10/PlaniCash-AppMovil.git
cd Sw2-Grupal-Movil-main
```

2. **Instalar dependencias**
```bash
flutter pub get
```

3. **Configurar variables de entorno**

Copiar el archivo de ejemplo y agregar tus credenciales:

```bash
cp .env.example .env
```

Editar el archivo `.env` con tus configuraciones:

```env
# Configuración de la API Backend
API_BASE_URL=http://TU_IP:3000/api

# Configuración de Stripe
STRIPE_PUBLISHABLE_KEY=pk_test_tu_clave_publica_aqui
```

**Importante**: 
- Para **dispositivos físicos**: Usa la IP de tu máquina (ej: `http://192.168.1.4:3000/api`)
- Para **emulador Android**: Usa `http://10.0.2.2:3000/api`
- Para **emulador iOS**: Usa `http://localhost:3000/api`
- Obtén tu clave de Stripe desde: [Stripe Dashboard](https://dashboard.stripe.com/test/apikeys)

**Nota**: El archivo `.env` está en `.gitignore` para proteger tus credenciales. Nunca lo subas a GitHub.

4. **Configurar la IP del backend**

Editar `lib/api/dio_client.dart` línea 18 y actualizar con tu IP:

```dart
baseUrl: 'http://TU_IP:3000/api/', // Cambiar TU_IP por tu configuración
```

5. **Ejecutar la aplicación**

```bash
# Android
flutter run

# iOS (solo en Mac)
flutter run

# Especificar dispositivo
flutter devices
flutter run -d <device-id>
```

## Configuración por plataforma

### Android

**Requisitos mínimos**: API 21 (Android 5.0)

El archivo `android/app/build.gradle` ya está configurado con:
- `minSdk = 21` (requerido por Stripe)
- Permisos de internet, cámara y micrófono

### iOS

**Requisitos mínimos**: iOS 13.0

El archivo `ios/Runner/Info.plist` incluye:
- Permisos de cámara (`NSCameraUsageDescription`)
- Permisos de micrófono (`NSMicrophoneUsageDescription`)

## Estructura del proyecto

```
lib/
├── api/              # Cliente HTTP y configuración de API
├── config/           # Configuración de variables de entorno
├── models/           # Modelos de datos (User, Account, Transaction, etc.)
├── providers/        # Estado global con Provider
├── screens/          # Pantallas de la aplicación
│   ├── auth/         # Login y registro
│   ├── accounts/     # Gestión de cuentas
│   ├── transacction/ # Transacciones
│   ├── budgets/      # Presupuestos
│   ├── stripe/       # Planes y pagos
│   └── profile/      # Perfil de usuario
├── services/         # Servicios para llamadas a la API
└── widgets/          # Componentes reutilizables
```
## 🤝 Contribuir

1. Fork el proyecto
2. Crea una rama para tu feature (`git checkout -b feature/nueva-caracteristica`)
3. Commit tus cambios (`git commit -m 'feat: agregar nueva característica'`)
4. Push a la rama (`git push origin feature/nueva-caracteristica`)
5. Abre un Pull Request

---

## 📞 Soporte

Si encuentras algún bug o tienes sugerencias:
- Abre un [Issue](../../issues)
- Contacta al equipo de desarrollo

---

## 📄 Licencia

Este proyecto está bajo la Licencia MIT.

---

## 👥 Autores

Desarrollado por el equipo de SW2 como proyecto de gestión financiera personal.

---

**Construido con ❤️ usando NestJS**
