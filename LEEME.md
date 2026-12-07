# Comandero Master Taco

App Android para tomar comandas desde el celular de cada mesero e imprimirlas
en la impresora de tickets por WiFi.

## Cómo obtener el APK (sin instalar nada)

1. Crea una cuenta gratis en https://github.com
2. Crea un repositorio nuevo (botón "New"), por ejemplo `comandero`.
   Márcalo como **Public** y activa "Add a README file".
3. Sube el contenido de esta carpeta al repositorio
   (Add file > Upload files). Arrastra TODAS las carpetas y archivos,
   incluida la carpeta `.github`.
   - Si la carpeta `.github` no se sube, crea el archivo a mano:
     Add file > Create new file, escribe como nombre
     `.github/workflows/build-apk.yml` y pega ahí el contenido del
     archivo con ese mismo nombre.
4. Ve a la pestaña **Actions**. Verás "Compilar APK" ejecutándose
   (tarda unos 5 a 10 minutos). Si no arranca, entra al flujo y presiona
   **Run workflow**.
5. Cuando termine con palomita verde, ve a la página principal del
   repositorio > **Releases** (columna derecha). Ahí está el archivo
   `app-release.apk`. Descárgalo.

## Instalar en los celulares

1. Manda el APK por WhatsApp o Drive a cada mesero.
2. Al abrirlo, Android pedirá permitir "instalar apps de fuentes
   desconocidas". Acepta.
3. Abre la app > engrane (arriba a la derecha) y configura:
   - Nombre del mesero
   - IP de la impresora (ejemplo 192.168.1.100)
   - Puerto 9100
   - Ancho del papel (80 mm)
4. Presiona **Imprimir prueba** para confirmar que la impresora responde.

## Impresora

- Conéctala a tu router por cable de red (LAN) o por WiFi.
- Asígnale una IP fija en el router para que no cambie.
- Los celulares deben estar en el mismo WiFi.
- Para ver la IP: apaga la impresora, mantén presionado FEED y enciéndela.
  Imprime una hoja con su IP.

## Cambiar precios o productos

Dentro de la app: engrane > **Editar menú y precios** (PIN inicial: 1234).
Ahí puedes cambiar precios, agregar o borrar productos y categorías.
Los cambios se guardan en ese celular. Para pasarlos a los demás celulares:
en el editor, menú de tres puntos > **Copiar menú para compartir**, pégalo en
WhatsApp, y en cada celular copia ese mensaje y usa **Importar menú copiado**.

El menú original (el que trae la app al instalarla) está en `lib/menu_data.dart`.
