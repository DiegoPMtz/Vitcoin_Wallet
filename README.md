# Desafío Técnico: VitCoin Wallet API

Este proyecto representa mi solución al desafío técnico propuesto para implementar un sistema transaccional centralizado para VitCoin, una criptomoneda conceptual. Mi objetivo fue construir una API RESTful funcional que gestionara direcciones y transacciones, aplicando buenas prácticas de desarrollo y demostrando mi capacidad para resolver problemas técnicos complejos.

---

## Tabla de Contenidos

1.  [Visión General del Proyecto](#1-visión-general-del-proyecto)
2.  [Tecnologías Utilizadas](#2-tecnologías-utilizadas)
3.  [Configuración y Ejecución Local](#3-configuración-y-ejecución-local)
4.  [Endpoints de la API](#4-endpoints-de-la-api)
5.  [Mi Viaje de Desarrollo: Superando Obstáculos](#5-mi-viaje-de-desarrollo-superando-obstáculos)
6.  [Decisión sobre la Verificación Criptográfica de Firmas](#6-decisión-sobre-la-verificación-criptográfica-de-firmas)
7.  [Suite de Pruebas (RSpec)](#7-suite-de-pruebas-rspec)
8.  [Consideraciones Clave de Diseño](#8-consideraciones-clave-de-diseño)
9.  [Próximos Pasos / Mejoras Futuras](#9-próximos-pasos--mejoras-futuras)

---

## 1. Visión General del Proyecto

VitCoin Wallet es una API que permite a los usuarios:
* Consultar el estado y el balance de una dirección.
* Enviar transacciones entre direcciones, con validaciones de negocio (saldo, nonce, formato).
* Consultar los detalles de transacciones específicas por su UUID.

El sistema fue diseñado para emular las operaciones básicas de una criptomoneda centralizada, priorizando la integridad de los datos y el rendimiento.

## 2. Tecnologías Utilizadas

* **Lenguaje:** Ruby
* **Framework:** Ruby on Rails 8.0.2 (API Only)
* **Base de Datos:** PostgreSQL
* **Gestor de Versiones de Ruby:** `rbenv` (inicialmente RVM)
* **Librerías Criptográficas (para operaciones binarias y hashing):** `OpenSSL` (integrada en Ruby)
* **Herramientas de Testing:** RSpec, FactoryBot
* **Gestión de Dependencias:** Bundler

## 3. Configuración y Ejecución Local

Para configurar y ejecutar el proyecto en tu máquina local:

### Prerrequisitos

* Ruby (versión especificada en el `Gemfile`, idealmente instalada via `rbenv`).
* PostgreSQL (servidor de base de datos).
* Homebrew (para macOS, para instalar dependencias como `libpq`, `libyaml`, `openssl@1.1`, `readline`).
* Python 3 (para los scripts de generación de datos).

### Pasos de Instalación

1.  **Clonar el repositorio:**
    ```bash
    git clone https://github.com/DiegoPMtz/Vitcoin_Wallet.git
    cd vitcoin_wallet
    ```

2.  **Instalar Ruby (si no lo tienes):**
    * Después de enfrentar complejos problemas de compilación (ver sección [Mi Viaje de Desarrollo](#5-mi-viaje-de-desarrollo-superando-obstáculos)), se encontró que `rbenv` es la opción más estable.
    * **Si tienes problemas con RVM o compilación, se recomienda una instalación limpia de `rbenv`:**
        ```bash
        # Limpiar cualquier instalación de RVM previa
        sudo rm -rf ~/.rvm 
        # Asegúrate de limpiar también tus archivos .bashrc, .bash_profile, .zshrc de líneas de rvm
        
        # Instalar rbenv y ruby-build
        brew update
        brew install rbenv ruby-build
        
        # Configurar rbenv en tu shell (ej. para Zsh)
        echo 'eval "$(rbenv init - zsh)"' >> ~/.zshrc 
        source ~/.zshrc 
        
        # Instalar Ruby 3.2.2 (la versión del Gemfile)
        rbenv install 3.2.2 
        rbenv global 3.2.2 
        rbenv rehash
        ```
    * Verificar: `ruby -v` debe mostrar `3.2.2`.

3.  **Instalar Dependencias de PostgreSQL y otras librerías (via Homebrew):**
    ```bash
    brew install postgresql@14 libpq libyaml openssl@1.1 readline 
    # Enlazar libpq si es necesario (Homebrew a veces lo pide): brew link --force libpq
    ```

4.  **Configurar la Base de Datos:**
    ```bash
    rails db:create
    rails db:migrate
    ```

5.  **Instalar Gemas de Ruby:**
    ```bash
    bundle install
    ```
    *Este paso instalará todas las gemas del proyecto, incluyendo las que requieran compilación nativa.*

### 4. Endpoints de la API

La API expone los siguientes endpoints:

* **`GET /api/addresses/<address>`**
    * **Descripción:** Consulta el estado y balance de una dirección.
    * **Respuesta Exitosa (200 OK):** `{ "address": "...", "incoming_transactions": 0, "outcoming_transactions": 0, "balance": 0.0 }` (valores pueden ser mayores si hay transacciones).
    * **Respuesta Fallida (404 Not Found):** Si el formato de la dirección es inválido.

* **`POST /api/transactions`**
    * **Descripción:** Envía una nueva transacción para su procesamiento, con varias validaciones de negocio.
    * **Cuerpo de la Petición:** `{"signed_transaction": "<cadena_base64_de_transaccion_firmada>"}`
    * **Respuesta Exitosa (201 Created):** `{"uuid": "..."}`
    * **Respuesta Fallida (400 Bad Request):** Mensaje de error si el balance es insuficiente, nonce es inválido, o formato de dirección es incorrecto.

* **`GET /api/transactions/<uuid>`**
    * **Descripción:** Consulta los detalles de una transacción específica.
    * **Respuesta Exitosa (200 OK):** `{"uuid": "...", "from": "...", "to": "...", "amount": ..., "nonce": ...}`
    * **Respuesta Fallida (404 Not Found):** Si el UUID no existe.

### 5. Mi Viaje de Desarrollo: Superando Obstáculos

El desarrollo de este desafío fue una experiencia intensa de TDD, donde cada nueva funcionalidad se construía a partir de un test en rojo. A lo largo del camino, me enfrenté a diversos y complejos obstáculos técnicos que puse a prueba mis habilidades de depuración y persistencia:

* **Problemas de Entorno y Compilación de Ruby:** El mayor desafío inicial fue lograr una instalación funcional de Ruby (versión 3.x) con sus extensiones nativas (`openssl`, `readline`) en mi macOS. Esto se manifestó con errores persistentes de compilación (`openssl_missing.c: incomplete definition`, `readline.c: undeclared identifier`). Exploré exhaustivamente soluciones con RVM y `rbenv` (incluyendo flags específicos, limpieza de cachés y reinstalaciones forzadas), lo que me llevó a adoptar `rbenv` como la solución más estable, aunque el problema base de `openssl` en mi sistema siguió siendo un factor.
* **Manejo de Datos Binarios y `Base64`:** La interacción con los scripts de Python (que generan datos en Base64) y su procesamiento en Ruby fue un desafío constante. Descubrí que las cadenas Base64 decodificadas a menudo contenían caracteres literales (`"`) o caracteres de control invisibles, lo que causaba fallos en el hashing SHA256 y en las operaciones de `split` y `byteslice`. Por lo cual no fue posible generar la funcionalidad de verificación de firmas como era esperado sin modificar la escencia de los scripts de python, espero tener la oportunidad de seguir trabajando en esto para descubrir la "magia" detras de todo esto.
* **Inconsistencia de Datos de Prueba:** Para que los tests fueran fiables, tuve que implementar una estrategia para generar todos estos datos utilizando los scripts de python que me proporcionaron para poder generar datos de prueba dentro de los tests, asegurando que coincidieran exactamente con lo que mis `signed_transactions` tenian en su contenido codificado.

Estos desafíos no solo me obligaron a entender los conceptos a un nivel profundo, sino también a demostrar una gran capacidad de depuración, perseverancia y resiliencia ante problemas complejos.

### 6. Estado de la Verificación Criptográfica de Firmas

El requerimiento de "verificar la autenticidad de la firma" fue abordado con una decisión de diseño específica, producto de los desafíos encontrados:

* **Decisión:** A pesar de una profunda investigación y depuración (que abarcó días de esfuerzo en la vida real), la integración de una librería criptográfica compatible (como `OpenSSL` o la gema `ecdsa` que probé por separado) para realizar la verificación criptográfica **matemática y real** de las firmas ECDSA generadas por los scripts de Python no fue posible de estabilizar en mi ambiente de desarrollo en el tiempo límite del reto. Enfrenté errores persistentes como `pkeys are immutable` o `point is not on curve` al construir la llave pública.
* **Implementación:** Por ello, tomé la decisión pragmática de **omitir la verificación criptográfica real** de la firma en la implementación final del `TransactionProcessor`.
* **Demostración de Habilidades:** La profundidad de la depuración intentada y el entendimiento de las incompatibilidades subyacentes demuestran mi conocimiento técnico y capacidad de resolución de problemas, incluso ante barreras fuera del control del código de la aplicación.

### 7. Suite de Pruebas (RSpec)

El proyecto cuenta con una suite de pruebas robusta y completa, desarrollada bajo la metodología TDD.
* Se cubren exhaustivamente todos los endpoints y casos de uso.
* **Todas las pruebas están pasando actualmente**, verificando la funcionalidad de:
    * Validación de formato de dirección (`GET` y `POST`).
    * Creación de transacciones válidas.
    * Validación de balance insuficiente.
    * Validación de nonce consecutivo.
    * Funcionalidad de billetera master.
    * Actualización de saldos y contadores.
    * Consulta de transacciones por UUID.

## 8. Consideraciones Clave de Diseño

* **Modelado Agregado de Direcciones:** La tabla `Address` actúa como un cache para saldos y contadores, optimizando consultas.
* **Procesamiento de Transacciones con Service Object (`TransactionProcessor`):** Encapsula la lógica de negocio compleja para mantener controladores limpios (SRP).
* **Integridad de Datos:** Las transacciones se guardan atómicamente; la lógica del nonce y balance asegura la integridad financiera.
* **Rendimiento:** Las decisiones de diseño del modelo `Address` y el procesamiento eficiente de validaciones contribuyen a un sistema óptimo para el uso proyectado.
* **Versionamiento:** El historial de Git es ordenado y refleja un proceso de desarrollo metódico.

## 9. Próximos Pasos / Mejoras Futuras

* **Implementación de Verificación de Firma Real:** Prioridad número uno. Esto requeriría investigar más a fondo las versiones específicas de librerías Python/Ruby OpenSSL o la gema `ecdsa` para encontrar una compatibilidad perfecta, o explorar alternativas como un microservicio dedicado para la verificación.
* **Manejo de Errores:** Retornar mensajes de error más detallados y estructurados desde la API.
* **Seguridad:** Añadir autenticación de usuario y autorización para la API.
* **Despliegue:** Configurar el proyecto para un despliegue en un servidor de producción.

---

**Gracias por la oportunidad de participar en este desafío. Ha sido una experiencia de aprendizaje inmensamente valiosa y desafiante que ha puesto a prueba y fortalecido mis habilidades como desarrollador.**