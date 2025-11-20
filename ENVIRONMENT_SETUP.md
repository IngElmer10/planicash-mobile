# 🔐 Configuración de Variables de Entorno

Esta aplicación usa **variables de entorno** para proteger información sensible como claves de API y configuraciones. Esto permite que el código sea seguro para subir a GitHub sin exponer credenciales.

---

## 📋 ¿Por qué usar variables de entorno?

✅ **Seguridad**: Las claves de API no están en el código fuente  
✅ **Flexibilidad**: Cambiar configuraciones sin modificar código  
✅ **Profesionalismo**: Buenas prácticas de desarrollo  
✅ **Colaboración**: Cada desarrollador usa sus propias credenciales

---

## 🚀 Configuración inicial

### 1. Copiar el archivo de ejemplo

```bash
cp .env.example .env
```

O en Windows PowerShell:
```powershell
Copy-Item .env.example .env
```

### 2. Editar el archivo `.env`

Abre el archivo `.env` y configura tus valores:

```env
# Configuración de la API Backend
API_BASE_URL=http://192.168.1.4:3000/api

# Configuración de Stripe
STRIPE_PUBLISHABLE_KEY=pk_test_51SVMxCPlBgVPmhHWWvv6xEKN6gyoBhLclgmXLrBsThdPvC2wj365IkONVtSOYjrd4mEc4N1SbgaYB46JWWUCXXgA00JnNNyR4b
```

### 3. Instalar dependencias

```bash
flutter pub get
```

---

## 🔧 Configuración por entorno

### Para dispositivos físicos (Android/iOS)

Usa la IP de tu máquina en la red local:

```env
API_BASE_URL=http://192.168.1.4:3000/api
```

**Cómo obtener tu IP:**
- Windows: `ipconfig` en CMD
- Mac/Linux: `ifconfig` en terminal
- Busca la IPv4 en tu red WiFi/Ethernet

### Para emulador Android

```env
API_BASE_URL=http://10.0.2.2:3000/api
```

`10.0.2.2` es la IP especial que Android usa para acceder a `localhost` de tu máquina.

### Para simulador iOS

```env
API_BASE_URL=http://localhost:3000/api
```

iOS puede usar `localhost` directamente.

---

## 🔑 Obtener tu clave de Stripe

1. Ve a [Stripe Dashboard](https://dashboard.stripe.com/test/apikeys)
2. Inicia sesión o crea una cuenta
3. Activa el "Modo de prueba" (Test mode)
4. Copia la **Clave publicable** (Publishable key)
5. Pégala en `.env` como `STRIPE_PUBLISHABLE_KEY`

**Ejemplo de clave publicable:**
```
pk_test_51SVMxCPlBgVPmhHWWvv6xEKN6gyoBhLclgmXLrBsThdPvC2wj365IkONVtSOYjrd4mEc4N1SbgaYB46JWWUCXXgA00JnNNyR4b
```

⚠️ **NUNCA uses claves de producción (pk_live_) en desarrollo**

---

## 📁 Archivos importantes

### `.env` (NO se sube a GitHub)
Contiene tus credenciales reales. Este archivo está en `.gitignore`.

### `.env.example` (SÍ se sube a GitHub)
Plantilla de ejemplo sin credenciales. Otros desarrolladores lo usan como referencia.

### `lib/config/app_config.dart`
Clase que centraliza el acceso a las variables de entorno.

---

## 🛠️ Uso en el código

### ✅ Forma correcta (usando AppConfig)

```dart
import 'package:sw2_grupal_movil/config/app_config.dart';

// Obtener clave de Stripe
String stripeKey = AppConfig.stripePublishableKey;

// Obtener URL de la API
String apiUrl = AppConfig.apiBaseUrl;

// Verificar si está configurado
if (AppConfig.isConfigured) {
  // Todo OK
}
```

### ❌ Forma incorrecta (hardcodeando)

```dart
// ¡NO HACER ESTO!
String stripeKey = 'pk_test_51SVMxCPlBgVPmhH...'; // ❌ Expone la clave
```

---

## 🔍 Verificar configuración

Al iniciar la app, verás en la consola:

```
🔧 Estado de configuración:
  ✓ API Base URL: http://192.168.1.4:3000/api
  ✓ Stripe Publishable Key: Configurada
```

Si algo falta:

```
🔧 Estado de configuración:
  ✓ API Base URL: http://localhost:3000/api
  ✗ Stripe Publishable Key: NO configurada

⚠️  ADVERTENCIA: Algunas configuraciones faltan en el archivo .env
   Por favor, copia .env.example a .env y configura tus credenciales.
```

---

## 🚨 Seguridad

### ✅ Qué SÍ subir a GitHub:
- `.env.example` - Plantilla sin credenciales
- `.gitignore` - Archivo que ignora `.env`
- `app_config.dart` - Clase de configuración
- Código que **usa** variables de entorno

### ❌ Qué NO subir a GitHub:
- `.env` - Tus credenciales reales
- Claves de API en el código
- Contraseñas o tokens

---

## 🔄 Hot Reload

Después de cambiar el archivo `.env`, necesitas:

1. **Parar la app** (Ctrl+C o Stop)
2. **Iniciar de nuevo** con `flutter run`

El hot reload (`r`) **NO** recarga las variables de entorno.

---

## 🤝 Colaboración en equipo

Cuando trabajas con otros desarrolladores:

1. **Nunca** compartas tu archivo `.env` directamente
2. **Sí** comparte el `.env.example` actualizado
3. Cada desarrollador crea su propio `.env` con sus credenciales
4. Documenta en el README qué variables se necesitan

---

## 📚 Dependencias usadas

- **`flutter_dotenv`**: Carga variables desde archivos `.env`
- Documentación: [pub.dev/packages/flutter_dotenv](https://pub.dev/packages/flutter_dotenv)

---

## ❓ Preguntas frecuentes

### ¿Puedo usar otro nombre en lugar de `.env`?

Sí, pero debes cambiar en `main.dart`:

```dart
await dotenv.load(fileName: ".env.development");
```

### ¿Funciona en producción?

Para producción, las variables de entorno se configuran en:
- **Firebase**: Variables de configuración de Firebase
- **App Store/Play Store**: Build configurations
- **CI/CD**: Variables de entorno del pipeline

### ¿Qué pasa si olvido el `.env`?

La app mostrará advertencias en consola pero funcionará parcialmente. Los pagos con Stripe fallarán.

---

**✅ Configuración completa! Tu app ahora es segura y profesional para subir a GitHub.**
