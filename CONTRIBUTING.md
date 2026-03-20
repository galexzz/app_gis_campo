# Guía de Contribución 🤝

¡Gracias por tu interés en contribuir a **App GIS Campo**! Aquí hay algunas pautas básicas para mantener el proyecto organizado.

## 🌿 Flujo de Trabajo

1. **Fork** el repositorio.
2. Crea una nueva rama para tu funcionalidad o corrección:
   ```bash
   git checkout -b feature/nueva-funcionalidad
   ```
3. Realiza tus cambios y asegúrate de seguir las buenas prácticas de Flutter.
4. Ejecuta el análisis de código para evitar errores comunes:
   ```bash
   flutter analyze
   ```
5. Realiza un **Commit** con un mensaje descriptivo:
   ```bash
   git commit -m "feat: añade soporte para exportación KML"
   ```
6. Haz **Push** a tu rama:
   ```bash
   git push origin feature/nueva-funcionalidad
   ```
7. Abre un **Pull Request** explicando los cambios realizados.

## 📏 Estilo de Código

- Sigue las [guías oficiales de estilo de Dart](https://dart.dev/guides/language/effective-dart).
- Utiliza **BLoC** para la gestión de estado de nuevas funcionalidades.
- Mantén la arquitectura de capas (`data`, `domain`, `presentation`) para asegurar la escalabilidad.

## 🐛 Reporte de Errores

Si encuentras un error, por favor abre un **Issue** en GitHub proporcionando:
- Descripción del error.
- Pasos para reproducirlo.
- Versión de Flutter utilizada (`flutter doctor`).

---
¡Feliz coding! 🚀
