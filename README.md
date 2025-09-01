# Aplicación de Recomendaciones de Películas

Una aplicación móvil desarrollada en Flutter que proporciona recomendaciones personalizadas de películas utilizando inteligencia artificial y la API de TMDB.

## Información Académica

**Universidad:** Universidad Privada Domingo Savio  
**Materia:** Aplicaciones Móviles I  
**Estudiante:** Adam Fabio Choquetarqui Villca  

## Características

- 🎬 Búsqueda inteligente de películas con IA
- 🔥 Películas populares y tendencias
- ⭐ Sistema de favoritos
- 🎨 Interfaz moderna y adaptable
- 🔐 Autenticación con Firebase
- 🌙 Modo oscuro/claro
- 📱 Multiplataforma (iOS, Android, Web)

## Tecnologías Utilizadas

- **Flutter** - Marco de trabajo de desarrollo multiplataforma
- **Firebase** - Autenticación y base de datos
- **API de TMDB** - Base de datos de películas
- **Provider** - Gestión de estado
- **HTTP** - Peticiones a APIs
- **Shared Preferences** - Almacenamiento local

## Configuración del Proyecto

### Prerrequisitos

- SDK de Flutter (versión 3.0 o superior)
- SDK de Dart
- Android Studio / VS Code
- Cuenta de Firebase
- Clave API de TMDB

### Instalación

1. Clona el repositorio:
```bash
git clone <url-del-repositorio>
cd movie_recommendations_app_new
```

2. Instala las dependencias:
```bash
flutter pub get
```

3. Configura las variables de entorno:
   - Crea un archivo `.env` en la raíz del proyecto
   - Añade tu clave API de TMDB:
   ```
   TMDB_API_KEY=tu_clave_api_aqui
   ```

4. Configura Firebase:
   - Añade los archivos de configuración de Firebase
   - `google-services.json` para Android
   - `GoogleService-Info.plist` para iOS

5. Ejecuta la aplicación:
```bash
flutter run
```

## Estructura del Proyecto

```
lib/
├── models/          # Modelos de datos
├── providers/       # Gestión de estado
├── screens/         # Pantallas de la aplicación
├── services/        # Servicios y APIs
└── widgets/         # Componentes reutilizables
```

## Funcionalidades Principales

### Autenticación
- Registro e inicio de sesión con email
- Autenticación con Firebase

### Búsqueda de Películas
- Búsqueda por texto
- Búsqueda inteligente con IA
- Filtros por género y año

### Gestión de Favoritos
- Añadir/quitar películas de favoritos
- Lista personalizada de películas guardadas

### Interfaz de Usuario
- Diseño moderno y intuitivo
- Tema claro y oscuro
- Animaciones fluidas

## APIs Utilizadas

- **API de TMDB**: Para obtener información de películas
- **Firebase Auth**: Para autenticación de usuarios
- **Firebase Firestore**: Para almacenamiento de datos

## Capturas de Pantalla

### Autenticación
<div align="center">
  <img src="assets/images/IMG-20250831-WA0026.jpg" alt="Pantalla de Inicio de Sesión" width="300"/>
  <p><em>Pantalla de inicio de sesión con autenticación por email</em></p>
</div>

### Pantalla Principal
<div align="center">
  <img src="assets/images/IMG-20250831-WA0027.jpg" alt="Pantalla Principal - Películas Populares" width="300"/>
  <img src="assets/images/IMG-20250831-WA0036.jpg" alt="Pantalla Principal - Modo Oscuro" width="300"/>
  <p><em>Pantalla principal mostrando películas y series populares con soporte para modo claro y oscuro</em></p>
</div>

### Recomendaciones Personalizadas
<div align="center">
  <img src="assets/images/IMG-20250831-WA0028.jpg" alt="Recomendaciones Personalizadas" width="300"/>
  <p><em>Sección "Recomendado para Ti" con contenido personalizado</em></p>
</div>

### Detalles de Película
<div align="center">
  <img src="assets/images/IMG-20250831-WA0029.jpg" alt="Detalles de Superman" width="300"/>
  <img src="assets/images/IMG-20250831-WA0031.jpg" alt="Detalles de Wednesday" width="300"/>
  <p><em>Pantallas de detalles con información completa, sinopsis y trailers</em></p>
</div>

### Gestión de Favoritos y Listas
<div align="center">
  <img src="assets/images/IMG-20250831-WA0030.jpg" alt="Pantalla de Favoritos" width="300"/>
  <img src="assets/images/IMG-20250831-WA0032.jpg" alt="Mi Lista" width="300"/>
  <p><em>Gestión de favoritos y listas personalizadas</em></p>
</div>

### Búsqueda Avanzada
<div align="center">
  <img src="assets/images/IMG-20250831-WA0033.jpg" alt="Búsqueda de Películas" width="300"/>
  <p><em>Búsqueda tradicional con filtros por películas y series</em></p>
</div>

### Búsqueda Inteligente con IA
<div align="center">
  <img src="assets/images/IMG-20250831-WA0034.jpg" alt="Búsqueda Inteligente" width="300"/>
  <img src="assets/images/IMG-20250831-WA0035.jpg" alt="Resultados de Búsqueda IA" width="300"/>
  <p><em>Función de búsqueda inteligente que permite describir películas en lenguaje natural</em></p>
</div>

## Contribución

Este proyecto fue desarrollado como parte del curso de Aplicaciones Móviles I en la Universidad Privada Domingo Savio.

## Licencia

Este proyecto es de uso académico.
