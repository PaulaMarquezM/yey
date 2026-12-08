# Yey

Clóset visual personal construido con Flutter. Permite combinar prendas mediante carruseles horizontales y eliminar el fondo de nuevas fotografías con remove.bg.

## Configurar remove.bg

1. Crea una cuenta y copia tu API key desde <https://www.remove.bg/api>.
2. Conecta el celular y confirma que Flutter lo detecta:

   ```bash
   flutter devices
   ```

3. Inicia la aplicación pasando la clave en tiempo de compilación:

   ```bash
   flutter run --dart-define=REMOVE_BG_API_KEY=TU_CLAVE
   ```

Para generar una versión Android:

```bash
flutter build apk --release --dart-define=REMOVE_BG_API_KEY=TU_CLAVE
```

No guardes la clave en Git ni la escribas directamente en `lib/`. `--dart-define` evita que aparezca en el código fuente, pero una clave incluida en una app móvil todavía puede extraerse del binario. Esta integración directa es apropiada para la versión personal; antes de distribuir la app debe moverse la llamada a una función de servidor.

## Flujo

`Foto o galería → remove.bg → previsualización PNG → categoría → almacenamiento privado → carrusel`

## Verificación

```bash
flutter analyze
flutter test
```
