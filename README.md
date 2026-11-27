<div align="center">

# ⚡ MiCache

### Tu RAM libre, trabajando para ti. Todo lo que usas, ya en memoria **antes** de pedirlo.

**La caché inteligente para Windows que aprende lo que abres, lo precarga en la RAM que te sobra y se aparta en cuanto la necesitas.**

![Windows](https://img.shields.io/badge/Windows-10%20%7C%2011-0078D4?logo=windows&logoColor=white)
![Python](https://img.shields.io/badge/Python-3.x-3776AB?logo=python&logoColor=white)
![ETW](https://img.shields.io/badge/ETW-tiempo%20real-8A2BE2)
![Prefetch](https://img.shields.io/badge/Prefetch-ampliado-2EA043)

</div>

---

## 🚀 ¿Qué es MiCache?

Tienes 16, 32 o 64 GB de RAM y buena parte de ella suele estar libre. Windows ya tiene su propia caché de ficheros y su sistema de Prefetch/SysMain, pero son genéricos: el Prefetch solo mira los primeros segundos de cada programa y no puedes decirle nada de *tus* carpetas, *tus* juegos ni *tus* costumbres.

**MiCache lo amplía y lo mejora.** Observa en tiempo real qué ficheros abres de verdad, aprende de ello, y deja los más valiosos listos en la memoria libre del equipo para que la próxima vez no haya que ir al disco.

> **Menos esperas. Más RAM trabajando. Cero RAM desperdiciada.**

---

## ✨ Lo que hace especial a MiCache

### 🧠 Aprende de lo que *realmente* usas
- Monitoriza las aperturas de ficheros en tiempo real mediante **ETW (Event Tracing for Windows)**.
- Cada fichero acumula una **puntuación de uso con olvido**: lo que dejas de usar va perdiendo peso solo, lo que usas cada día sube.
- Distingue **quién** abre cada fichero (sistema, arranque automático, el Explorador o tu sesión) y solo aprende de lo que tú decides gestionar.

### 🔥 Tres motores, una sola caché
| Motor | Qué precarga | Cómo decide |
|---|---|---|
| 🔥 **Hot** | Los ficheros que más usas | Puntuación de uso con olvido, filtros por extensión, tamaño y ruta |
| 📁 **Reglas** | Tus carpetas (juegos, proyectos, herramientas) | Las que tú definas, con prioridad y presupuesto propios |
| 🎯 **Perfiles** | Todo lo que un programa necesita para arrancar | Lee el **Prefetch de Windows** y lo amplía con lo que ve abrir al programa después |

### 🧬 Perfiles que se adelantan a ti
- **Perfil por programa:** la lista exacta de ficheros que carga, en el orden en que los pide.
- **Cadenas de arranque:** si siempre abres tu lanzador y 20 segundos después el juego, MiCache prepara el juego **en cuanto arranca el lanzador**.
- **Costumbres:** aprende a qué hora sueles abrir cada programa (franjas de 6 horas, laborable o fin de semana) y lo deja listo unos 15 minutos antes.
- **Prefetch ampliado:** el Prefetch de Windows solo recoge los primeros segundos de cada programa; MiCache añade lo que se abre después.

### 🧯 Usa toda tu RAM… sin quitársela a nadie
- Trabaja **solo con la memoria libre**, respetando una reserva que tú fijas.
- Los ficheros precargados quedan en la **caché de ficheros de Windows (memoria en espera)**, que el sistema libera sola en cuanto una aplicación necesita memoria.
- **Ajuste automático a la RAM disponible:** si la memoria baja, deja fuera lo que menos rinde por MB y lo recupera cuando vuelve a sobrar, con histéresis para que nada entre y salga sin parar.
- Lectura con **prioridad de segundo plano**: no compite con lo que estás haciendo.

### 🛡️ Protege la caché de lo que no es uso real
- **Detector de barridos:** un antivirus, una copia de seguridad o un lanzador que recorre miles de ficheros una sola vez no es uso. MiCache lo detecta, **excluye ese programa de la caché y deshace** lo que hubiera anotado antes de detectarlo.
- **Procesos hijo ignorados:** los cientos de procesos que crea un navegador no se cuentan como lanzamientos nuevos.
- **Limpieza de rutas:** las que ya no existen, las excluidas por tus reglas y los programas desinstalados se depuran solos.

### 📊 Monitor en vivo y análisis incluido
- **`monitor.exe`:** panel en tiempo real con el estado de la caché, los contadores de la caché de Windows, el ajuste de RAM, los barredores detectados y **lo que va aprendiendo** (cadenas y costumbres nuevas, último lanzamiento anotado).
- **`monitor.exe --analisis`:** informe completo con la distribución de tamaños de lo que se cachea, el análisis de lanzamientos, cadenas y costumbres (por qué una está activa o descartada) y **recomendaciones concretas** para tu `reglas.json`.

### ⚙️ Instalar y olvidarse
- Se instala como **tarea programada** que arranca con el sistema, sin necesidad de iniciar sesión.
- Se **vigila a sí mismo** y se reinicia si algún hilo se queda parado.
- Todo configurable en un único `reglas.json` y recargable en caliente.

---

## 🧭 Cómo funciona

```mermaid
flowchart LR
    A[Tus programas<br/>abren ficheros] -->|ETW en tiempo real| B[Filtros y origen<br/>quién, qué, dónde]
    B --> C[(uso.db<br/>puntuación con olvido)]
    P[Prefetch de Windows<br/>.pf de cada programa] --> D
    C --> D{Qué merece<br/>estar en RAM}
    R[Tus reglas<br/>carpetas y prioridades] --> D
    D -->|solo RAM libre,<br/>con reserva| E[Lectura en segundo plano]
    E --> F[Caché de Windows<br/>lista antes de pedirla]
```

1. **Observa** qué ficheros abre cada proceso.
2. **Puntúa** con olvido y clasifica por origen, descartando barridos.
3. **Decide** combinando uso real, tus reglas y los perfiles de los programas.
4. **Precarga** en segundo plano, solo con la RAM que sobra.
5. **Se adapta**: si la memoria libre baja, recorta lo menos valioso.

---

## 🆚 Windows de serie vs. Windows con MiCache

| | Prefetch / SysMain de Windows | + MiCache |
|---|---|---|
| Aprendizaje | Automático, sin ajustes propios | Puntuación por fichero con olvido, configurable y a medida de tu uso |
| Alcance de cada programa | Primeros segundos de su arranque | Prefetch **más** lo que el programa abre después |
| Tus carpetas (juegos, proyectos) | Sin reglas por carpeta | Reglas con prioridad, orden y presupuesto propios |
| Orden de arranque (lanzador → juego) | Sin soporte específico | **Cadenas** de arranque |
| Hora habitual de uso | Sin soporte específico | **Costumbres** por franja, laborable y fin de semana |
| Antivirus y copias de seguridad | Sin control por tu parte | **Detector de barridos** que los excluye y deshace lo anotado |
| Visibilidad | Sin panel propio | Monitor en vivo + informe con recomendaciones |

MiCache **no sustituye** a Windows: se apoya en su Prefetch y en su caché de ficheros y los amplía de forma inteligente.

---

## 📦 Requisitos

- **Windows 10 / 11** (64 bits).
- **Permisos de administrador** (ETW los necesita).
- Servicio **SysMain** activo, para que Windows genere los ficheros Prefetch (`C:\Windows\Prefetch`).
- Nada que no tengas ya...

---

## 🛠️ Instalación

```bat

:: Copia todo a un directorio de tu disco duro e instala desde ahi (por ejemplo, c:\temp) 
:: Ejecuta INSTALADOR.CMD que realizara:
:: - Copia todo a C:\micache
:: - Crea la tarea programada "MiCache"
:: - Crea un acceso directo en el escritorio al "monitor".
```

Después:

```bat
schtasks /run /tn MiCache      :: iniciar ya, sin reiniciar
C:\micache\monitor.exe         :: ver qué está haciendo
C:\micache\monitor.exe --analisis   :: informe completo y recomendaciones
```

> El instalador no pisa un `reglas.json` que ya exista. Si no hay ninguno, crea uno básico listo para usar.

---

## 🎛️ Configuración (`reglas.json`)

Un ejemplo completo y listo para adaptar (también en [`reglas.example.json`](reglas.example.json)):

```json
{
  "total_budget_mb": 4096,
  "intervalo_min": 5,
  "retardo_inicio_s": 45,
  "autoreinicio": true,
  "memoria": {
    "usar_solo_libre": true,
    "reserva_libre_mb": 512,
    "comprobar_cada_mb": 128,
    "prioridad_memoria_hilo": 5,
    "ajuste": {
      "activar": true,
      "margen_pct": 10,
      "histeresis_pct": 5
    }
  },
  "refresco": {
    "no_releer_durante_min": 30,
    "max_refresco_mb_por_pasada": 256
  },
  "hot": {
    "enabled": true,
    "budget_mb": 4096,
    "max_ficheros": 100000,
    "min_score": 2,
    "half_life_dias": 7,
    "min_size_mb": 0.01,
    "max_size_mb": 512,
    "ext": [],
    "ext_exclude": [
      ".log",
      ".tmp",
      ".json",
      ".db"
    ],
    "exclude": [
      "*c:\\windows\\*",
      "*c:\\programdata\\*",
      "*\\temp\\*"
    ],
    "exclude_exe": [],
    "gestionar_tipos": [
      "EXPLORER",
      "SESION"
    ],
    "barrido": {
      "min_rutas": 400,
      "ventana_min": 10,
      "max_media": 1.5,
      "permitir_exe": []
    },
    "perfiles": {
      "modo": "activo",
      "max_programas": 30,
      "olvido_dias": 30,
      "min_obs": 3,
      "min_prob": 0.5,
      "min_lift": 3.0,
      "min_prob_habito": 0.6,
      "min_dias_habito": 4
    }
  },
  "rules": [
    {
      "name": "Mis juegos",
      "enabled": true,
      "priority": 1,
      "paths": [
        "D:\\Juegos"
      ],
      "recursive": true,
      "ext": [
        ".pak",
        ".dll",
        ".exe"
      ],
      "order": "size_asc",
      "budget_mb": 2048
    }
  ]
}
```

| Bloque | Para qué sirve |
|---|---|
| `memoria` | Cuánta RAM libre se usa, qué reserva se deja y el ajuste automático |
| `refresco` | Cada cuánto se relee lo ya precargado |
| `hot` | Qué ficheros entran por uso: filtros, olvido, tamaños y límites |
| `hot.barrido` | Cuándo se considera que un programa barre en vez de usar |
| `hot.perfiles` | Perfiles de programa: cuántos, y los umbrales de cadenas y costumbres |
| `rules` | Tus carpetas, con prioridad, orden y presupuesto propios |

---

## 🧰 Herramientas incluidas

| Herramienta | Qué hace |
|---|---|
| `cache.exe` | El motor: observa, aprende y precarga |
| `monitor.exe` | Panel en vivo (solo lectura). Con `--analisis`, informe y recomendaciones |
| `INSTALADOR.CMD` / `compilar.cmd` | Instalación y compilación |

---

## ❓ Preguntas frecuentes

**¿Me va a quitar RAM cuando la necesite?**
No. Lo precargado vive en la caché de ficheros de Windows, que el sistema libera cuando otra aplicación pide memoria. Además MiCache respeta una reserva libre y recorta su selección si la memoria disponible baja.

**¿Modifica mis ficheros?**
No. Solo los **lee**. Lo único que escribe son su base de datos (`uso.db`), sus registros y su configuración.

**¿Y si pruebo y no me convence?**
`schtasks /delete /tn MiCache /f` borra la tarea, la puedes parar o borrar. El directorio c:\micache puedes borrarlo. No se queda nada instalado.

**¿Puedo ver antes qué haría?**
Sí: en `hot.perfiles` el modo `"avisar"` solo escribe en `cache.log` lo que haría, sin precargar nada.

---

## 🔬 Qué esperar, con honestidad

- El beneficio depende de tu equipo: se nota más en discos lentos y en programas con muchos ficheros pequeños.
- El Prefetch de Windows solo cubre los primeros segundos de cada programa y no indica qué partes de un fichero grande se leen: MiCache precarga **ficheros enteros**.
- Cuanto más lo uses, mejor aprende: las cadenas y costumbres necesitan días de uso para ser fiables.

---

<div align="center">

**⚡ MiCache — porque la RAM que no se usa es rendimiento que se pierde.**

</div>
