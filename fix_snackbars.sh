#!/bin/bash
# Script para reemplazar todos los Get.snackbar de error por prints
# Ejecutar en el directorio raiz del proyecto

find lib/presentation/controllers -name "*.dart" -type f -exec sed -i 's/Get\.snackbar('\''Error'\'', e\.toString());/print('\''Error: \$e'\''); \/\/ Get.snackbar disabled/g' {} \;

echo "Todos los Get.snackbar('Error', e.toString()) han sido reemplazados por prints"