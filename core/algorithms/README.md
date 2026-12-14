# Algorithms Pure — Prolog

Implementaciones de la [Fase 1 — Algoritmos Puros](https://yorche3.github.io/programming_languages/ROADMAP/#fase-1--algoritmos-puros--algorithms-pure-) en **Prolog**: ordenamientos elementales, estructuras de datos propias, ordenamientos óptimos y distribuidos, y búsqueda.

Los módulos de esta fase trabajan sobre **listas**, que en Prolog **son inmutables**, **se recorren recursivamente** y **no admiten `null`**.

---

## 📂 Módulos / Modules

| Módulo | Especificación | Enfoque | Tests | Estado |
|--------|---------------|---------|:-----:|:------:|
| [`naive_sort/`](naive_sort/) | [05_Naive_Sort](https://yorche3.github.io/programming_languages/core/algorithms/05_Naive_Sort/) | `swipl -q -f` + plunit | 3 | ✅ |
| [`data_structures_basics/`](data_structures_basics/) | [06_Data_Structures_Basics](https://yorche3.github.io/programming_languages/core/algorithms/06_Data_Structures_Basics/) | `swipl -q -f` + plunit | 23 | ✅ |
| [`data_structures_advanced/`](data_structures_advanced/) | [07_Data_Structures_Advanced](https://yorche3.github.io/programming_languages/core/algorithms/07_Data_Structures_Advanced/) | `swipl -q -f` + plunit | 24 | ✅ |
| [`efficient_sort/`](efficient_sort/) | [08_Efficient_Sort](https://yorche3.github.io/programming_languages/core/algorithms/08_Efficient_Sort/) | `swipl -g "run_tests,halt"` + plunit | 10 | ✅ |

---

## 📁 Estructura / Structure

```text
algorithms/
├── naive_sort/                      # 05_Naive_Sort
│   ├── .gitignore                   # Ignora *.qlf
│   ├── src/
│   │   └── naive_sort.pl            # 3 predicados del contrato + 4 helpers
│   ├── test/
│   │   └── naive_sort_tests.pl      # 3 tests × 7 casos
│   └── README.md
├── data_structures_basics/          # 06_Data_Structures_Basics
│   ├── .gitignore                   # Ignora *.qlf
│   ├── src/
│   │   └── data_structures_basics.pl # node/2, linked_list/3, stack/2, queue/3
│   ├── test/
│   │   └── data_structures_basics_tests.pl # 23 tests en plunit
│   └── README.md
├── data_structures_advanced/        # 07_Data_Structures_Advanced
│   ├── .gitignore                   # Ignora *.qlf
│   ├── src/
│   │   └── data_structures_advanced.pl # tree_node/3, binary_tree/2, graph_node/3, graph/3
│   ├── test/
│   │   └── data_structures_advanced_tests.pl # 24 tests en plunit
│   └── README.md
└── efficient_sort/                  # 08_Efficient_Sort
    ├── .gitignore                   # Ignora *.qlf
    ├── src/
    │   └── efficient_sort.pl        # quick_sort, merge_sort, heap_sort, red_black_tree_sort
    ├── test/
    │   └── efficient_sort_tests.pl  # 10 tests en plunit (3 grupos)
    └── README.md
```

---

## 🛠️ Patrón común / Common Pattern

| Característica | Descripción |
|---------------|-------------|
| **Runtime** | SWI-Prolog 10.x (intérprete, sin paso de compilación) |
| **CLI** | `swipl -q -f test/{modulo}_tests.pl -t halt`; `efficient_sort` usa `swipl -g "run_tests,halt" -t "halt(1)" test/efficient_sort_tests.pl` porque su suite no lleva directiva de arranque / `swipl -q -f test/{module}_tests.pl -t halt`; `efficient_sort` uses `swipl -g "run_tests,halt" -t "halt(1)" test/efficient_sort_tests.pl` because its suite carries no startup directive |
| **Andamiaje** | Manual: ✍️ `mkdir -p src test`; no hay comando de inicialización |
| **Framework de tests** | plunit, de la biblioteca estándar de SWI (`library(plunit)`) |
| **Runner** | La directiva `:- initialization(run_tests(unidad), main).` al final de la suite; no hay fichero aparte. `efficient_sort` no la incluye y se ejecuta con `swipl -g "run_tests,halt" -t "halt(1)"`, también sin fichero aparte / The `:- initialization(run_tests(unit), main).` directive at the end of the suite, with no separate file. `efficient_sort` omits it and runs through `swipl -g "run_tests,halt" -t "halt(1)"`, also with no separate file |
| **Separación** | `src/{modulo}.pl` (base de conocimiento) ↔ `test/` (suites `*_tests.pl`) |
| **Acceso al módulo** | `:- consult('../src/{modulo}.pl').` al inicio de la suite; SWI resuelve la ruta relativa al fichero que la carga |
| **Iteración** | Recursión; Prolog no tiene bucles ni asignación |
| **Indexación** | No aplica: se trabaja con listas y recursión, no con índices |
| **API** | Predicados con el resultado como último argumento: `predicado(+Arr, -Sorted)` |
| **Inmutabilidad** | Las listas no se pueden mutar, así que se devuelve una lista nueva; los tests no necesitan copiar el fixture |
| **Naming** | `snake_case` para predicados (`selection_sort`), igual que la especificación, con el array como `Arr` (el `arr` de la documentación) |
| **Nulabilidad** | Una lista no admite `null`; el caso nulo no es representable y se omite |
| **Mensajes de aserción** | plunit no admite mensaje en `assertion/1`, así que el contrato viaja como el goal `should_sort/4` que plunit imprime al fallar |
| **Determinismo** | `!` **después** de la guarda, para no dejar choicepoints (`Test succeeded with choicepoint`) |
| **Verificación estática** | `swipl -q -g "consult('src/{modulo}.pl'), halt"`, que avisa de variables singulares y cláusulas mal formadas |
| **Artefactos** | `*.qlf` (compilación con `qcompile/1`) — ignorados por el `.gitignore` del módulo |

---

## 🚀 Compilación rápida / Quick Build

```bash
# Naive Sort Tests
cd naive_sort/test
swipl -q -f naive_sort_tests.pl -t halt

# Data Structures Basics Tests
cd data_structures_basics/test
swipl -q -f data_structures_basics_tests.pl -t halt

# Data Structures Advanced Tests
cd data_structures_advanced/test
swipl -q -f data_structures_advanced_tests.pl -t halt

# Efficient Sort Tests
cd efficient_sort
swipl -g "run_tests,halt" -t "halt(1)" test/efficient_sort_tests.pl
```

---

## ▶️ Siguiente / Next

👉 Continúa con los módulos pendientes de esta fase en el [Roadmap](https://yorche3.github.io/programming_languages/ROADMAP/).
👉 Continue with the pending modules of this phase in the [Roadmap](https://yorche3.github.io/programming_languages/ROADMAP/).

---

*[← Volver a Core](../README.md)*

*🌐 [github.com/yorche3/programming_languages](https://github.com/yorche3/programming_languages) · [GitHub Pages](https://yorche3.github.io/programming_languages/)*
