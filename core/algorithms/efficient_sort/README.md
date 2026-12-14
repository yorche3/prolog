# Efficient Sort — Prolog

Implementación de la especificación [08_Efficient_Sort](../../../../docs/core/algorithms/08_Efficient_Sort.md) en **Prolog**, con un enfoque manual y minimalista.

**ES:** Cuatro algoritmos de ordenación escritos desde cero: `quick_sort` (tres grupos sobre listas), `merge_sort` (fusión estable), `heap_sort` (max-heap plano sobre un vector interno) y `red_black_tree_sort` (árbol LLRB 2-3 persistente con contador de duplicados). Se ejecuta e inspecciona con **SWI-Prolog** (`swipl`, versión 10.0.2) y su framework integrado **plunit**; no hay gestor de dependencias ni bibliotecas de ordenamiento.

**EN:** Four sorting algorithms written from scratch: `quick_sort` (three groups over lists), `merge_sort` (stable merge), `heap_sort` (flat max-heap over an internal vector), and `red_black_tree_sort` (persistent LLRB 2-3 tree with duplicate counts). Run and inspected with **SWI-Prolog** (`swipl`, version 10.0.2) and its built-in **plunit** framework; there is no dependency manager and no sorting library.

---

## 📂 Archivos y estructura / Files & Structure

| Archivo / Directory | Propósito / Purpose |
|---|---|
| [`src/efficient_sort.pl`](src/efficient_sort.pl) | Base de conocimiento: los cuatro predicados del contrato, el nodo propio `node/5`, el vector interno `v/N` y los helpers de paso / Knowledge base: the four contract predicates, the module's own `node/5`, the internal `v/N` vector, and step helpers |
| [`test/efficient_sort_tests.pl`](test/efficient_sort_tests.pl) | Suite plunit en tres grupos (`sorting`, `heap`, `red_black`) con los casos de la especificación y las invariantes internas / plunit suite in three groups (`sorting`, `heap`, `red_black`) with the specification cases and internal invariants |
| [`.gitignore`](.gitignore) | Excluye los ficheros compilados por `qcompile/1` (`*.qlf`) / Ignores files compiled by `qcompile/1` (`*.qlf`) |
| `README.md` | Documentación del módulo / Module documentation |

**Estructura de directorios / Directory layout:**

```text
efficient_sort/
├── .gitignore
├── README.md
├── src/
│   └── efficient_sort.pl               # 4 operaciones + nodo propio + superficie de prueba
└── test/
    └── efficient_sort_tests.pl         # 3 grupos plunit, 10 tests, 72 aserciones
```

**Nota de desviación / Deviation note:**

**ES:** La especificación propone `src/efficient_sort.ext`, `test/efficient_sort_test.ext` y `test/run_tests.ext`. Aquí el código está en `src/efficient_sort.pl` y la suite en `test/efficient_sort_tests.pl`, siguiendo la convención homologada de Prolog del repositorio (sufijo plural `_tests.pl`, como en `numbers` y `naive_sort`). **No existe un fichero `run_tests` ni una directiva `:- initialization(run_tests(...), main).`**: el runner es la propia invocación de `swipl` con `run_tests/0,1`, que descubre y agrega los tres grupos y propaga el fallo al código de salida del proceso.

**EN:** The specification proposes `src/efficient_sort.ext`, `test/efficient_sort_test.ext`, and `test/run_tests.ext`. Here the code lives in `src/efficient_sort.pl` and the suite in `test/efficient_sort_tests.pl`, following the repository's established Prolog convention (plural `_tests.pl` suffix, as in `numbers` and `naive_sort`). **There is no `run_tests` file and no `:- initialization(run_tests(...), main).` directive**: the runner is the `swipl` invocation of `run_tests/0,1`, which discovers and aggregates all three groups and propagates failure to the process exit code.

---

## 🛠️ Enfoque y construcción / Approach & Build

**ES:** Proyecto estructurado a mano, sin generadores externos. Los términos de Prolog son inmutables y no hay bucles ni asignación de campos: cada operación recibe la secuencia por el primer argumento (`+`) y unifica una secuencia **nueva** en el segundo (`-`). El módulo no importa otros módulos del monorepo ni usa `sort/2`, `msort/2`, `predsort/3` ni `library(rbtrees)` dentro de la implementación; `msort/2` aparece solo en `test/` como oráculo de comparación.

**EN:** Handcrafted layout without external generators. Prolog terms are immutable and there are no loops or field assignment: each operation takes the sequence in the first argument (`+`) and unifies a **new** sequence in the second (`-`). The module imports no other monorepo module and uses no `sort/2`, `msort/2`, `predsort/3`, or `library(rbtrees)` inside the implementation; `msort/2` appears only in `test/` as a comparison oracle.

```bash
mkdir -p src test
```

**Combinación aplicada / Applied combination:** 4 algoritmos × 10 casos de la especificación → **1 fichero de suite × 3 grupos lógicos = 10 tests plunit (72 aserciones)**. / 4 algorithms × 10 specification cases → **1 suite file × 3 logical groups = 10 plunit tests (72 assertions)**.

---

## 📄 Configuración clave / Key Configuration

**ES:** No hay manifiesto ni fichero de build: la base de conocimiento se consulta y la suite se ejecuta directamente con SWI-Prolog. Los únicos elementos de configuración son:

- `test/efficient_sort_tests.pl`: carga `library(plunit)` y consulta `../src/efficient_sort.pl`; declara los grupos `sorting`, `heap` y `red_black`.
- `.gitignore`: excluye los artefactos de `qcompile/1` (`*.qlf`).

**EN:** There is no manifest or build file: the knowledge base is consulted and the suite runs directly under SWI-Prolog. The only configuration elements are:

- `test/efficient_sort_tests.pl`: loads `library(plunit)` and consults `../src/efficient_sort.pl`; declares the `sorting`, `heap`, and `red_black` groups.
- `.gitignore`: excludes `qcompile/1` artefacts (`*.qlf`).

---

## 🚀 Compilación y ejecución / Build & Run

**ES:** Prolog no genera un artefacto previo: la verificación estática es cargar el fichero con `swipl -s ... -g check` (análisis de predicados indefinidos, fallos triviales, plantillas de formato, redefiniciones y autoloading).

**EN:** Prolog produces no prior artefact: the static check is loading the file with `swipl -s ... -g check` (undefined predicates, trivial failures, format templates, redefinitions, and autoloading).

```bash
swipl --version
swipl -s src/efficient_sort.pl -g "check,halt" -t "halt(1)"
swipl -g "run_tests,halt" -t "halt(1)" test/efficient_sort_tests.pl
```

**Salida real / Actual output:**

```text
$ swipl --version
SWI-Prolog version 10.0.2 for x86_64-linux

$ swipl -s src/efficient_sort.pl -g "check,halt" -t "halt(1)"
% Checking undefined predicates ...
% Checking trivial failures ...
% Checking format/2,3 and debug/3 templates ...
% Checking redefined system and global predicates ...
% Checking predicates with declarations but without clauses ...
% Checking predicates that need autoloading ...
% Disabled autoloading (loaded 36 files)
% Checking predicate options lists ...

$ swipl -g "run_tests,halt" -t "halt(1)" test/efficient_sort_tests.pl
% [9/10] red_black:counts_merge_duplicate_keys ...... passed (0.000 sec)
% [10/10] red_black:empty_tree_is_empty_sequence .... passed (0.000 sec)
% End unit red_black: passed (0.001 sec CPU)
% All 10 (+62 sub-tests) tests passed in 0.015 seconds (0.016 cpu)
```

**ES:** La ejecución oficial del sprint (el runner que descubre `*_test.pl` y `*_tests.pl` en `test/`, ejecuta `run_tests(all, [summary(S)])` y resume el diccionario) terminó así; su comando exacto está en el [acta de evidencia](../../../../docs/evidence/algorithms/efficient_sort/prolog.md).

**EN:** The sprint's official run (the runner that discovers `*_test.pl` and `*_tests.pl` under `test/`, executes `run_tests(all, [summary(S)])`, and summarises the dictionary) ended as follows; its exact command is in the [evidence record](../../../../docs/evidence/algorithms/efficient_sort/prolog.md).

```text
% [8-6/10] red_black:invaria..fter_each_insertion ... passed (0.000 sec)
% [9/10] red_black:counts_merge_duplicate_keys ...... passed (0.000 sec)
% [10/10] red_black:empty_tree_is_empty_sequence .... passed (0.000 sec)
Prolog tests: 72 passed, 0 failed, 0 timed out, 0 blocked
```

---

## 🧠 Algoritmos y operaciones / Algorithms & Operations

| Operación / Operation | Entrada → salida / Input → output | Complejidad / Complexity | Notas / Notes |
|---|---|---|---|
| `quick_sort/2` | `+SequenceOrNull, -SortedOrNull` | $O(n \log n)$ promedio, $O(n^2)$ peor / average, worst | Tres grupos sobre listas; grupo igual sin recursión; pila $O(n)$ en el peor caso / Three groups over lists; equal group not recursed; $O(n)$ worst-case stack |
| `merge_sort/2` | `+SequenceOrNull, -SortedOrNull` | $O(n \log n)$ en todos los casos / in all cases | Fusión estable (la izquierda gana); memoria auxiliar $O(n)$ / Stable merge (left wins); $O(n)$ auxiliary memory |
| `heap_sort/2` | `+SequenceOrNull, -SortedOrNull` | $O(n \log n)$ peor / worst | Max-heap plano sobre vector interno `v/N`; escrituras `O(1)`; conversión $O(n)$ en los bordes / Flat max-heap over internal `v/N` vector; `O(1)` writes; $O(n)$ conversion at the edges |
| `red_black_tree_sort/2` | `+SequenceOrNull, -SortedOrNull` | $O(n \log(d+1))$ con $d$ claves distintas / with $d$ distinct keys | LLRB 2-3 persistente con `node(Color, Key, Count, Left, Right)`; emisión in-order $\Theta(n)$ / Persistent LLRB 2-3 with `node(Color, Key, Count, Left, Right)`; $\Theta(n)$ in-order emission |

**Superficie de prueba autorizada (Vía B) / Authorized test surface (Path B):**

| Operación / Operation | Entrada → salida / Input → output | Complejidad / Complexity | Notas / Notes |
|---|---|---|---|
| `heap_build/2` | `+Sequence, -HeapOrNull` | $O(n)$ | Construcción bottom-up; entrada no lista → `null` / Bottom-up construction; non-list input → `null` |
| `sift_down/4` | `+Heap, +Size, +Root, -UpdatedOrNull` | $O(\log n)$ | Descenso iterativo sobre copia; requiere `0 =< Root < Size =< length(Heap)` / Iterative descent over a copy; requires `0 =< Root < Size =< length(Heap)` |
| `rb_insert/3` | `+Tree, +Value, -UpdatedTreeOrNull` | $O(\log(d+1))$ | Inserción completa: reparación local + raíz negra / Full insertion: local repair + black root |
| `rb_to_sequence/2` | `+Tree, -SequenceOrNull` | $\Theta(n)$ | Emisión in-order con lista de diferencias / In-order emission with a difference list |

**ES:** Estas cuatro operaciones no son API de dominio adicional: la especificación las autoriza como helpers de paso e inspección para que `test/` verifique las invariantes internas sin un booleano opaco en `src/`.

**EN:** These four operations are not extra domain API: the specification authorises them as step and inspection helpers so `test/` can verify internal invariants without an opaque boolean in `src/`.

### Quick Sort: separar antes de ordenar / Separate before sorting

**ES:** La idea es elegir un valor ya presente como pivote y **clasificar** cada elemento en menor, igual o mayor. El grupo igual nunca se vuelve a ordenar —todos sus valores son idénticos— y los intervalos resultantes no se solapan, así que concatenar lo ordenado de menor, el grupo igual y lo ordenado de mayor produce la secuencia final sin comparaciones nuevas. Los pasos son: obtener el pivote recorriendo la lista hasta la mitad (`list_middle/2`, $O(n)$), particionar con acumuladores y `reverse/2`, recurrir sobre menor y mayor, y concatenar. La invariante que se mantiene es que todo elemento del grupo menor es estrictamente menor que el pivote y todo el del mayor estrictamente mayor, de modo que la concatenación preserva el orden. Termina porque cada llamada recursiva recibe una lista estrictamente más corta: el pivote sale de la lista y las dos particiones no lo contienen. El coste es $O(n)$ por nivel; con particiones equilibradas hay $O(\log n)$ niveles y $O(n \log n)$ comparaciones, mientras que una secuencia ya ordenada con pivote determinista central sigue admitiendo $O(n^2)$.

**EN:** The idea is to pick an already present value as pivot and **classify** each element as smaller, equal, or greater. The equal group is never re-sorted —all its values are identical— and the resulting intervals do not overlap, so concatenating the sorted smaller part, the equal group, and the sorted greater part yields the final sequence with no new comparisons. The steps are: obtain the pivot by traversing to the middle (`list_middle/2`, $O(n)$), partition with accumulators and `reverse/2`, recurse on smaller and greater, and concatenate. The maintained invariant is that every element of the smaller group is strictly below the pivot and every element of the greater group strictly above it, so concatenation preserves order. It terminates because each recursive call receives a strictly shorter list: the pivot leaves the list and neither partition contains it. The cost is $O(n)$ per level; balanced partitions give $O(\log n)$ levels and $O(n \log n)$ comparisons, while an already sorted sequence under a deterministic middle pivot still admits $O(n^2)$.

**Ejemplo razonado / Worked example:**

```text
quick_sort([12, 11, 13, 5, 6, 7], Sorted).
% pivote = elemento en el índice 3 → 6
% menor [5] · igual [6] · mayor [12, 11, 13, 7]
% menor ordenado [5] · mayor ordenado [7, 11, 12, 13]
% concatenar → [5, 6, 7, 11, 12, 13]
```

### Merge Sort: ordenar antes de unir / Sort before joining

**ES:** La idea es que dos secuencias ya ordenadas se pueden **fusionar** en tiempo lineal comparando solo sus cabezas. El algoritmo divide la lista a la mitad (`length/2` + `split_at/3`), ordena cada mitad y las fusiona. La invariante de la fusión es que, en cada paso, se emite el menor de los dos elementos en cabeza; al preferir la izquierda cuando `A =< B`, el orden relativo de valores iguales se conserva y la fusión es **estable**. Termina porque cada mitad es estrictamente más corta y la fusión consume un elemento en cada llamada. El coste es $O(n \log n)$ en todos los casos porque la división siempre es por la mitad y la fusión es lineal; la memoria auxiliar es $O(n)$ (las mitades y la salida), y la recursión de `merge_lists/3` no es de cola, por lo que la pila crece con la salida.

**EN:** The idea is that two already sorted sequences can be **merged** in linear time by comparing only their heads. The algorithm splits the list in half (`length/2` + `split_at/3`), sorts each half, and merges them. The merge invariant is that each step emits the smaller of the two head elements; preferring the left side when `A =< B` preserves the relative order of equal values, so the merge is **stable**. It terminates because each half is strictly shorter and each merge step consumes one element. The cost is $O(n \log n)$ in all cases because halving is exact and merging is linear; auxiliary memory is $O(n)$ (halves and output), and `merge_lists/3` is not tail-recursive, so its stack grows with the output.

**Ejemplo razonado / Worked example:**

```text
merge_sort([4, 10, 3, 5, 1, 4], Sorted).
% mitades [4, 10, 3] y [5, 1, 4]
% [4, 10, 3] → [3, 4, 10]   ·   [5, 1, 4] → [1, 4, 5]
% fusionar: 3 ≤ 1? no → 1 · 3 ≤ 4 → 3 · 4 ≤ 4 → 4 (izquierda) · 4 ≤ 5 → 4 · 5 · 10
% → [1, 3, 4, 4, 5, 10]
```

### Heap Sort: conservar solo el orden necesario / Retain only the needed order

**ES:** Un max-heap es un árbol binario completo donde cada padre es mayor o igual que sus hijos; su forma completa permite almacenarlo **plano**, con los hijos del índice $i$ en $2i+1$ y $2i+2$. Ese orden parcial basta para extraer el máximo en la raíz: se intercambia con el último elemento activo, el tamaño activo se reduce y `sift_down` restaura el heap bajando el nuevo valor por el camino de hijos mayores. Construir de abajo arriba cuesta $O(n)$ (no $O(n\log n)$) porque la mayoría de los nodos están cerca de las hojas; cada una de las $n-1$ extracciones cuesta $O(\log n)$. La invariante mantenida es el prefijo del vector como heap de tamaño activo y el sufijo como secuencia ascendente con todos sus valores mayores o iguales que los del prefijo. Termina porque el tamaño activo decrece en cada extracción y `sift_loop/4` avanza a un índice estrictamente mayor. En Prolog no hay arrays mutables, así que el heap se representa con un término compuesto `v/N` de aridad $n$: `arg/3` lee y `setarg/3` escribe en $O(1)$, sin degradar el heap a una lista indexada por recorrido; las conversiones lista ↔ vector cuestan $O(n)$ en los bordes.

**EN:** A max-heap is a complete binary tree where every parent is greater than or equal to its children; its complete shape allows **flat** storage, with the children of index $i$ at $2i+1$ and $2i+2$. That partial order is enough to extract the maximum at the root: swap it with the last active element, shrink the active size, and let `sift_down` restore the heap by sinking the new value along the path of larger children. Bottom-up construction costs $O(n)$ (not $O(n\log n)$) because most nodes are near the leaves; each of the $n-1$ extractions costs $O(\log n)$. The maintained invariant is that the vector prefix is a max-heap of the active size and the suffix is ascending with all its values greater than or equal to the prefix. It terminates because the active size shrinks on every extraction and `sift_loop/4` moves to a strictly larger index. Prolog has no mutable arrays, so the heap is represented by a compound term `v/N` of arity $n$: `arg/3` reads and `setarg/3` writes in $O(1)$, without degrading the heap to a traversal-indexed list; list ↔ vector conversions cost $O(n)$ at the edges.

**Ejemplo razonado / Worked example:**

```text
heap_build([12, 11, 13, 5, 6, 7], Heap)      → Heap = [13, 11, 12, 5, 6, 7]
sift_down([4, 10, 3, 5], 4, 0, Updated)      → Updated = [10, 5, 3, 4]
% el 10 sube a la raíz; 5 ocupa la posición 1 y sus hijos 3 y 4 son menores
heap_sort([9, 8, 7, 6, 5, 4], Sorted)        → Sorted = [4, 5, 6, 7, 8, 9]
```

### Rojo-negro LLRB: ordenar enlaces sin formar una cadena / Order links without forming a chain

**ES:** Un árbol de búsqueda binaria ordena por comparación, pero su altura puede degradarse a $n$ si las claves llegan ordenadas. El rojo-negro añade un color por nodo: raíz negra, ningún nodo rojo con hijo rojo y la misma altura negra en todos los caminos. En la variante **LLRB 2-3**, además, ningún enlace rojo se inclina a la derecha al terminar la inserción, de modo que cada nodo negro con hijos equivale a un nodo 2-3 con dos o tres claves. La reparación se aplica en tres reglas locales y en orden tras cada paso recursivo: rotación izquierda si hay enlace rojo derecho con hermano izquierdo negro, rotación derecha si hay dos enlaces rojos izquierdos consecutivos, y cambio de colores si ambos hijos son rojos. Los contadores (`Count`) viajan con la clave en toda rotación, de modo que los duplicados se conservan sin crear nodos nuevos. La emisión in-order visita $O(d)$ nodos y repite cada clave tantas veces como su contador, usando una **lista de diferencias** para no concatenar la salida en cada paso. Termina porque la inserción desciende por claves y cada reparación reconstruye un subárbol finito. El coste es $O(\log(d+1))$ por inserción, $\Theta(n)$ por emisión, con $O(d)$ nodos vivos y $O(n\log(d+1))$ asignaciones acumuladas.

**EN:** A binary search tree sorts by comparison, but its height can degrade to $n$ when keys arrive in order. Red-black adds one colour per node: black root, no red node with a red child, and equal black height on every path. In the **LLRB 2-3** variant, additionally, no red link leans right once the insertion completes, so every black node with children corresponds to a 2-3 node holding two or three keys. Repair applies three local rules in order after each recursive step: left rotation when a right red link has a black left sibling, right rotation on two consecutive left red links, and colour flip when both children are red. Counts (`Count`) travel with the key through every rotation, so duplicates are preserved without creating new nodes. In-order emission visits $O(d)$ nodes and repeats each key as many times as its count, using a **difference list** to avoid concatenating the output at every step. It terminates because insertion descends by key and each repair rebuilds a finite subtree. Cost is $O(\log(d+1))$ per insertion, $\Theta(n)$ per emission, with $O(d)$ live nodes and $O(n\log(d+1))$ cumulative allocations.

**Ejemplo razonado / Worked example:**

```text
rb_insert(empty, 1, A), rb_insert(A, 2, B)   → B = node(black, 2, 1,
                                                    node(red, 1, 1, empty, empty), empty)
% el enlace rojo derecho de 1 se inclina; la rotación izquierda deja raíz 2 y 1 rojo a la izquierda
rb_insert(empty, 3, C), rb_insert(C, 1, D), rb_insert(D, 2, E)
                                              → E = node(black, 2, 1,
                                                    node(black, 1, 1, empty, empty),
                                                    node(black, 3, 1, empty, empty))
% rotaciones combinadas + cambio de colores; la raíz se ennegrece al cerrar cada inserción
red_black_tree_sort([2, 2, 1, 3, 2], Sorted)  → Sorted = [1, 2, 2, 2, 3]
% el nodo de la clave 2 conserva Count = 3
```

---

## 🧩 Decisiones de diseño / Design decisions

| Decisión / Decision | Alternativa considerada / Alternative | Razón / Reason |
|---|---|---|
| Vector interno `v/N` con `arg/3` y `setarg/3` para el heap | Lista de Prolog indexada por recorrido (`nth0/3`); `library(heaps)` | La lista indexada convierte cada lectura/escritura en $O(n)$ y degrada el heap a $O(n^2\log n)$; `library(heaps)` delegaría el algoritmo objetivo. El término de aridad $n$ da acceso y actualización $O(1)$ verificables / Traversal-indexed lists make every read/write $O(n)$ and degrade the heap to $O(n^2\log n)$; `library(heaps)` would delegate the target algorithm. The arity-$n$ term gives verifiable $O(1)$ access and update |
| LLRB 2-3 persistente con `node(Color, Key, Count, Left, Right)` | Okasaki (cuatro formas, reconstrucción) o rojo-negro convencional con enlace al padre | La especificación admite las tres; LLRB mantiene una reparación de tres reglas locales y un nodo de cinco argumentos sin punteros al padre, lo que encaja con términos inmutables y permite verificar la invariante «ningún enlace rojo derecho» en `test/` / The spec allows all three; LLRB keeps a three-rule local repair and a five-argument node without parent pointers, matching immutable terms and allowing `test/` to verify the "no red right link" invariant |
| Nodo propio `node/5` definido en el módulo | Reutilizar `node/2` de `data_structures_basics` o `tree_node/3` de `data_structures_advanced` | La especificación exige un nodo propio con clave, contador, color e hijos y prohíbe importar el nodo de 06/07; el contador pertenece a la clave y debe viajar con ella en cada rotación / The spec requires an own node with key, count, colour, and children and forbids importing 06/07's node; the count belongs to the key and must travel with it through every rotation |
| Tres grupos lógicos (`sorting`, `heap`, `red_black`) en un único fichero | Cuatro suites separadas, una por algoritmo | Ordenar es una unidad conceptual con cuatro variantes del mismo contrato; las invariantes de heap y árbol son grupos distintos porque verifican estructura, no solo salida. Un fichero mantiene los casos compartidos (`sort_case/3`) sin duplicarlos / Sorting is one conceptual unit with four variants of the same contract; heap and tree invariants form separate groups because they check structure, not just output. A single file keeps the shared cases (`sort_case/3`) without duplicating them |
| Átomo `null` para la ausencia, distinto de `[]` | Fallo del predicado, `-1`, o `Option`/`Maybe` | La especificación exige distinguir `absent` de vacío presente y prohíbe centinelas que colisionen con valores válidos; `[]` es una secuencia válida y el fallo del predicado no transporta el resultado. Prolog no necesita envoltorio: `null` es un término cerrado comparable con `==` / The spec requires distinguishing `absent` from a present empty value and forbids sentinels colliding with valid values; `[]` is a valid sequence and predicate failure does not carry the result. Prolog needs no wrapper: `null` is a closed term comparable with `==` |
| Helpers de paso públicos (`heap_build/2`, `sift_down/4`, `rb_insert/3`, `rb_to_sequence/2`) | Suite interna con acceso a los predicados privados (Vía A) | Prolog no tiene encapsulación de módulo real sin `module/2`; la Vía B de la especificación pide declarar la superficie mínima de paso e inspección para que `test/` compruebe las invariantes, sin booleanos opacos en `src/` / Prolog has no real module encapsulation without `module/2`; the spec's Path B asks for a declared minimal step/inspection surface so `test/` checks the invariants, with no opaque booleans in `src/` |

---

## 🔀 Adaptaciones idiomáticas / Idiomatic adaptations

| Especificación / Specification | Adaptación / Adaptation | Justificación / Justification |
|---|---|---|
| «Quick/heap prefieren in-place y devuelven esa misma secuencia» | Las cuatro operaciones devuelven una lista **nueva** y no modifican la entrada | Los términos de Prolog son inmutables y las listas no tienen asignación de campos; la variante V2 funcional está autorizada por la especificación. Se preserva contenido y multiplicidad, y `test/` comprueba que la entrada queda intacta (`Fresh == Input`) / Prolog terms are immutable and lists have no field assignment; the V2 functional variant is authorised by the spec. Content and multiplicity are preserved, and `test/` checks the input is left intact (`Fresh == Input`) |
| Quick de referencia: Hoare con índices, pivote en el índice central y recursión solo sobre la partición menor (pila $O(\log n)$) | Tres grupos (menor, igual, mayor) sobre listas con pivote obtenido por recorrido al medio; dos llamadas recursivas | La guía de implementación (§3.3) autoriza este esquema para listas inmutables: no hay acceso indexado $O(1)$ ni `swap`, pero la partición sigue siendo lineal y el grupo igual termina en una sola pasada. No hereda la cota de pila del buffer: el peor caso es $O(n)$ y se declara en _Limitaciones_ / The implementation guide (§3.3) allows this scheme for immutable lists: there is no $O(1)$ indexed access or `swap`, but partitioning stays linear and the equal group ends in one pass. It does not inherit the buffer's stack bound: the worst case is $O(n)$ and is declared under _Limitations_ |
| Heap plano mutable con `swap` e `sift_down` iterativo en $O(1)$ | Vector interno `v/N` (término compuesto de aridad $n$) con `arg/3` para leer y `setarg/3` para escribir; conversión lista ↔ vector en los bordes | Sin arrays mutables, un término de aridad $n$ es el almacenamiento plano de mejor coste verificable: acceso y escritura $O(1)$ reales, sin degradar el heap a lista indexada por recorrido. `setarg/3` es asignación destructiva **local**: el vector se crea dentro de la misma llamada y no se expone a backtracking / Without mutable arrays, an arity-$n$ term is the best verifiable flat storage: real $O(1)$ access and writes, without degrading the heap to a traversal-indexed list. `setarg/3` is **local** destructive assignment: the vector is created inside the same call and is not exposed to backtracking |
| Merge con fusión de cola por acumulador invertido (`merge_acc` + `reverse_onto`, guía §4.2) | `merge_lists/3` recursivo directo, sin acumulador | Misma asíntota $O(n)$ por fusión y misma estabilidad (la izquierda gana). Se evita el acumulador porque la fusión directa es más corta; la consecuencia (pila $O(n)$) se declara en _Limitaciones_ / Same $O(n)$ per merge and same stability (left wins). The accumulator is avoided because direct merging is shorter; the consequence ($O(n)$ stack) is declared under _Limitations_ |
| Rojo-negro LLRB mutable con rotaciones sobre enlaces existentes | LLRB persistente: cada inserción reconstruye $O(\log(d+1))$ nodos, comparte subárboles intactos y ennegrece la raíz (`rb_insert/3`) | La persistencia es la forma idiomática de expresar un árbol en términos inmutables; conserva orden ABB, raíz negra, ausencia de rojo-rojo, igual altura negra, ausencia de enlace rojo derecho y contadores por clave / Persistence is the idiomatic way to express a tree over immutable terms; it preserves BST order, black root, no red-red, equal black height, no red right link, and per-key counts |
| `absent` como concepto de la convención de pseudocódigo | Átomo `null` como entrada y salida ausente; éxito devuelve la lista ordenada | La especificación autoriza la ausencia nativa cuando no colisiona: `null` no es una secuencia válida, `[]` sí, y se distinguen con `==` sin envoltorio `Option`/`Maybe` / The spec allows native absence when it does not collide: `null` is not a valid sequence, `[]` is, and they are distinguished with `==` with no `Option`/`Maybe` wrapper |
| Bucles `while` del pseudocódigo | Recursión de cola: `partition_acc/8`, `fill_vector/3`, `sift_loop/4`, `build_loop/3`, `heap_extract_loop/2`, `rb_insert_all_sequence/3`, `repeat_key/4` | Prolog no tiene bucles; la recursión de cola determinista es su mecanismo de iteración y recibe optimización de última llamada (LCO) en SWI-Prolog, con pila constante / Prolog has no loops; deterministic tail recursion is its iteration mechanism and gets last-call optimisation (LCO) in SWI-Prolog, with constant stack |
| `copy_sequence` crea un contenedor nuevo e independiente | Se comparten los términos; la entrada y la salida pueden compartir celdas | Las listas y los enteros de Prolog son inmutables: compartir no es observable y no hace falta copia profunda. Los valores de la entrada nunca se modifican / Prolog lists and integers are immutable: sharing is unobservable and no deep copy is needed. Input values are never modified |
| `src/efficient_sort.ext`, `test/efficient_sort_test.ext`, `test/run_tests.ext` | `src/efficient_sort.pl`, `test/efficient_sort_tests.pl`; sin fichero ni directiva de arranque | Convención homologada del repositorio para suites de plunit (`numbers`, `naive_sort`); el runner es `swipl -g "run_tests,halt" -t "halt(1)"` / Repository convention for plunit suites (`numbers`, `naive_sort`); the runner is `swipl -g "run_tests,halt" -t "halt(1)"` |
| «Una llamada pública inválida devuelve `absent`» para los helpers indexados | `heap_build/2` y `sift_down/4` devuelven `null` ante argumentos inválidos; `rb_insert/3` y `rb_to_sequence/2` rechazan términos que no son `empty` ni `node/5` mediante el fallo del predicado | La regla explícita de la especificación cubre `partition` y `sift_down` (que aquí sí devuelven `null` sin mutar). En los helpers de árbol el dominio del tipo lo fija la cabeza de cláusula: un término ajeno no es un árbol y no hay nada que mutar. La regla de tipo se declara en _Indicadores de fallo_ y su falta de prueba en _Limitaciones_ / The spec's explicit rule covers `partition` and `sift_down` (which do return `null` here without mutating). For the tree helpers the type domain is fixed by the clause head: a foreign term is not a tree and there is nothing to mutate. The type rule is declared under _Failure indicators_ and its missing test under _Limitations_ |

---

## 🚨 Indicadores de fallo / Failure indicators

| Operación / Operation | Situación de fallo / Failure situation | Indicador / Indicator | Ejemplo / Example |
|---|---|---|---|
| `quick_sort/2` | Entrada ausente o que no es lista / Absent input or non-list | Átomo `null` / `null` atom | `quick_sort(null, null)` · `quick_sort(foo, null)` |
| `merge_sort/2` | Entrada ausente o que no es lista / Absent input or non-list | Átomo `null` / `null` atom | `merge_sort(null, null)` · `merge_sort(foo, null)` |
| `heap_sort/2` | Entrada ausente o que no es lista / Absent input or non-list | Átomo `null` / `null` atom | `heap_sort(null, null)` · `heap_sort(foo, null)` |
| `red_black_tree_sort/2` | Entrada ausente o que no es lista / Absent input or non-list | Átomo `null` / `null` atom | `red_black_tree_sort(null, null)` · `red_black_tree_sort(foo, null)` |
| `heap_build/2` | Entrada ausente o que no es lista / Absent input or non-list | Átomo `null` / `null` atom | `heap_build(null, null)` · `heap_build(foo, null)` |
| `sift_down/4` | `Size`/`Root` no enteros o fuera de `0 =< Root < Size =< length(Heap)` / Non-integer bounds or out of range | Átomo `null`, sin mutar la secuencia / `null` atom, sequence not mutated | `sift_down([1, 2], 9, 0, null)` |
| `rb_insert/3` | Árbol ausente o término que no es `empty` ni `node/5` / Absent tree or a term that is neither `empty` nor `node/5` | `null` para el árbol ausente; fallo del predicado para un término ajeno / `null` for the absent tree; predicate failure for a foreign term | `rb_insert(null, 1, null)` · `\+ rb_insert(foo, 1, _)` |
| `rb_to_sequence/2` | Árbol ausente o término que no es `empty` ni `node/5` / Absent tree or a term that is neither `empty` nor `node/5` | `null` para el árbol ausente; fallo del predicado para un término ajeno / `null` for the absent tree; predicate failure for a foreign term | `rb_to_sequence(null, null)` · `\+ rb_to_sequence(foo, _)` |
| Entrada ausente (`absent`) / Absent input | Ausencia conceptual, no vacío / Conceptual absence, not emptiness | `null`, distinto de `[]` presente / `null`, distinct from a present `[]` | `quick_sort([], [])` tiene éxito con `[]`; `quick_sort(null, null)` no produce `[]` / succeeds with `[]`, while `null` never yields `[]` |
| Límite de capacidad o desbordamiento / Capacity or overflow limit | Aritmética de índices e hijos / Index and child arithmetic | Sin fallo por límite / No limit failure | SWI-Prolog usa enteros de precisión arbitraria por defecto; los índices se validan antes de indexar / SWI-Prolog uses arbitrary-precision integers by default; indices are validated before indexing |

---

## ✅ Cobertura de pruebas / Test coverage

Mapeo de unidades y variantes a la suite / Unit and variant mapping to the suite:

- `quick_sort`, `merge_sort`, `heap_sort`, `red_black_tree_sort` (variante única inmutable) → 10 casos de la especificación + ausencia → grupo `sorting` (`test/efficient_sort_tests.pl:49-63`) → suite `efficient_sort_tests` → runner `swipl -g "run_tests,halt" -t "halt(1)"`.
- `heap_build/2` + `sift_down/4` (invariantes de heap) → 10 entradas → grupo `heap` (`test:109-125`) → misma suite y runner.
- `rb_insert/3` + `rb_to_sequence/2` (invariantes de árbol) → 6 secuencias + contadores + árbol vacío → grupo `red_black` (`test:165-178`) → misma suite y runner.

| Caso de la especificación / Specification case | Cubierto / Covered | Prueba / Test | Notas / Notes |
|---|---|:--:|---|
| Secuencia desordenada / Unordered sequence `[12,11,13,5,6,7]` | Sí / Yes | `sort_case(unordered_sequence, ...)` (`test:13`) en los cuatro tests `*_cases` (`test:51-58`) | Salida `[5,6,7,11,12,13]`, frecuencia y entrada intacta / Output, frequency, and untouched input |
| Secuencia con duplicados / Sequence with duplicates `[4,10,3,5,1,4]` | Sí / Yes | `sort_case(sequence_with_duplicates, ...)` (`test:14`) | Conserva los dos `4` / Keeps both `4`s |
| Todos iguales / All equal `[5,5,5]` | Sí / Yes | `sort_case(all_equal, ...)` (`test:15`) | Quick termina tras una partición lineal / Quick ends after one linear partition |
| Ascendente / Ascending `[1,2,3,4,5]` | Sí / Yes | `sort_case(ascending, ...)` (`test:16`) | Entrada ya ordenada / Already sorted input |
| Secuencia ordenada inversamente / Reverse-ordered `[9,8,7,6,5,4]` | Sí / Yes | `sort_case(reverse_ordered_sequence, ...)` (`test:17`) | — |
| Secuencia de tamaño impar y par / Odd and even sized sequences `[3,1,2]`, `[4,2,1,3]` | Sí / Yes | `sort_case(odd_and_even_sized_sequences, ...)` (`test:18`) | Una fila con dos entradas, como en la especificación / One row with two inputs, as in the spec |
| Secuencia con negativos / Sequence with negatives `[0,-5,7,-2,3]` | Sí / Yes | `sort_case(sequence_with_negatives, ...)` (`test:19`) | Incluye el cero, que no es ausencia / Includes zero, which is not absence |
| Dos elementos / Two elements `[2,1]`, `[1,2]`, `[1,1]` | Sí / Yes | `sort_case(two_elements, ...)` (`test:20`) | Cubre el caso base `[X]` tras una pasada / Covers the `[X]` base case after one pass |
| Negativos repetidos / Repeated negatives `[-1,0,-1]` | Sí / Yes | `sort_case(repeated_negatives, ...)` (`test:21`) | Descarta `-1` como centinela / Rules out `-1` as sentinel |
| Un solo elemento y vacía / Single element and empty `[1]`, `[]` | Sí / Yes | `sort_case(single_element_and_empty, ...)` (`test:22`) | `[]` se devuelve como lista presente vacía / `[]` returns as a present empty list |
| Entrada ausente, si es representable / Absent input, if representable | Sí / Yes | `absent_input_is_distinct_from_present_values` (`test:60`) con `check_absent/1` (`test:43-47`) | `null` se distingue de `[]`, `[0]` y `[-1]`, que se devuelven sin cambios / `null` is distinguished from `[]`, `[0]`, `[-1]`, returned unchanged |
| Ordenamiento y propiedad: entrada aislada y sin modificar / Sorting and ownership: isolated, unmodified input | Sí / Yes | `check_sort_case/2` (`test:29-41`) | Copia con `copy_term/2`, compara con `==` y verifica `Fresh == Input` y `msort/2` como oráculo / Copies via `copy_term/2`, compares with `==`, checks `Fresh == Input` and `msort/2` as oracle |
| Heap: padre >= hijos tras construir / Parent >= children after building | Sí / Yes | `heap:build_makes_max_heap` (`test:111-116`) con `max_heap/2` (`test:78-81`) | 10 entradas, longitudes par e impar / 10 inputs, even and odd lengths |
| Heap: sufijo ordenado y prefijo <= sufijo tras cada extracción / Sorted suffix and prefix <= suffix after each extraction | Sí / Yes | `heap:each_extract..p_and_sorted_suffix` (`test:118-123`) con `state_ok/2` y `extract_all/2` (`test:92-107`) | Reaplica `sift_down/4` paso a paso / Reapplies `sift_down/4` step by step |
| Árbol: invariantes tras cada inserción / Tree: invariants after each insertion | Sí / Yes | `red_black:invaria..fter_each_insertion` (`test:167-170`) con `rb_valid/5` (`test:139-152`) | Orden ABB con límites, raíz negra, sin rojo-rojo, hijo derecho negro (LLRB), igual altura negra, contadores positivos y suma = inserciones / BST bounds, black root, no red-red, black right child (LLRB), equal black height, positive counts summing to insertions |
| Árbol: casos pequeños de referencia / Tree: small reference cases | Sí / Yes | `rb_case/2` (`test:129-134`) | `[1,2]`, `[3,2,1]`, `[3,1,2]`, `[1..7]`, inversa y `[2,2,1,3,2]` / all six LLRB cases |
| Árbol: contadores de duplicados / Tree: duplicate counts | Sí / Yes | `red_black:counts_merge_duplicate_keys` (`test:172-174`) | El nodo de la clave 2 queda con `Count = 3` / Key 2 keeps `Count = 3` |
| Inspección: helpers de paso declarados (Vía B) / Inspection: declared step helpers (Path B) | Sí / Yes | `heap_build/2` (`src:302`), `sift_down/4` (`src:313`), `rb_insert/3` (`src:324`), `rb_to_sequence/2` (`src:329`) | Sin booleanos opacos en `src/`; precondiciones documentadas en `src:291-300` / No opaque booleans in `src/`; preconditions documented at `src:291-300` |

---

## ⚠️ Limitaciones conocidas / Known limitations

| Limitación / Limitation | Impacto / Impact | Alternativa o plan / Workaround or plan |
|---|---|---|
| `quick_sort/2` puede alcanzar pila $O(n)$: dos llamadas recursivas sobre particiones y pivote determinista / `quick_sort/2` can reach $O(n)$ stack: two recursive partitions and a deterministic pivot | Entradas ya ordenadas de gran tamaño con pivote central siguen admitiendo $O(n^2)$ comparaciones y profundidad lineal / Large sorted inputs under a middle pivot still admit $O(n^2)$ comparisons and linear depth | La guía (§3.3) lo advierte para listas inmutables; una pila explícita de tareas o recurrir solo sobre la partición menor queda fuera del alcance de 08 / The guide (§3.3) warns about this for immutable lists; an explicit task stack or recursing only on the smaller partition is outside 08's scope |
| `merge_sort/2` no usa acumulador: `merge_lists/3` no es de cola / `merge_sort/2` uses no accumulator: `merge_lists/3` is not tail-recursive | Pila proporcional a la longitud de la salida durante la fusión / Stack proportional to output length during merging | Misma asíntota temporal $O(n\log n)$; el acumulador invertido de la guía (§4.2) es una alternativa documentada, no necesaria para el contrato / Same $O(n\log n)$ time bound; the guide's reversed accumulator (§4.2) is a documented alternative, not required by the contract |
| Conversión lista ↔ `v/N` en los bordes del heap / List ↔ `v/N` conversion at the heap edges | $O(n)$ adicional por ordenamiento y memoria viva $O(n)$ para vector y salida / Additional $O(n)$ per sort and $O(n)$ live memory for vector and output | Se mantiene la invariancia prefijo-heap/sufijo ordenado y las escrituras internas son $O(1)$; el coste se declara en _Algoritmos y operaciones_ / The heap-prefix/sorted-suffix invariant holds and internal writes are $O(1)$; the cost is declared under _Algorithms & Operations_ |
| Ninguna operación ordena in-place / No operation sorts in place | La entrada y la salida son contenedores distintos aunque compartan celdas / Input and output are distinct containers even if they share cells | Autorizado por la variante V2/V4 de la especificación; los valores de entrada no se modifican nunca / Authorised by the spec's V2/V4 variant; input values are never modified |
| La suite no prueba llamadas inválidas a `sift_down/4` ni a los helpers de árbol / The suite does not test invalid calls to `sift_down/4` or the tree helpers | La regla «devuelve `null` / falla sin mutar» se verificó por inspección de código, no por un caso de la especificación / The "returns `null` / fails without mutating" rule was checked by code inspection, not by a specification case | La especificación exige esas pruebas solo «si expones rotaciones»; las rotaciones (`rotate_left/2`, `rotate_right/2`) no son públicas. Los filtros de `sift_down/4` están en `src:313-322` / The spec requires those tests only "if you expose rotations"; rotations (`rotate_left/2`, `rotate_right/2`) are not public. The `sift_down/4` guards are at `src:313-322` |
| Los grupos de árbol y heap reutilizan los valores de la tabla de casos / Tree and heap groups reuse the test-case table values | No hay entradas aleatorias ni tamaños grandes en la suite / There are no random inputs or large sizes in the suite | Los 10 casos de la especificación cubren paridad, duplicados, negativos, ordenados y vacío; el contrato no exige más / The 10 spec cases cover parity, duplicates, negatives, sorted input, and empty; the contract requires no more |

---

## 📝 Notas de implementación / Implementation Notes

- **ES:** El nodo del árbol es propio: `node(Color, Key, Count, Left, Right)` con `Color` en `red`/`black` y `empty` como hoja ausente (negra). El contador pertenece a la clave y viaja con ella en `rotate_left/2`, `rotate_right/2` y `flip_colors/2`; `blacken/2` ennegrece la raíz al cerrar cada inserción.
- **EN:** The tree node is the module's own: `node(Color, Key, Count, Left, Right)` with `Color` in `red`/`black` and `empty` as the absent (black) leaf. The count belongs to the key and travels with it through `rotate_left/2`, `rotate_right/2`, and `flip_colors/2`; `blacken/2` blackens the root at the end of each insertion.
- **ES:** El heap usa el término `v/N`: `list_to_vector/2` crea el funtor de aridad $n$ y `fill_vector/3` lo rellena; `arg/3` lee y `setarg/3` escribe en $O(1)$. `setarg/3` es asignación destructiva local a un término creado dentro de la misma llamada, sin exposición a backtracking; `vector_to_list/2` recupera la lista con `=../2`.
- **EN:** The heap uses the `v/N` term: `list_to_vector/2` creates the arity-$n$ functor and `fill_vector/3` fills it; `arg/3` reads and `setarg/3` writes in $O(1)$. `setarg/3` is destructive assignment local to a term created inside the same call, with no backtracking exposure; `vector_to_list/2` recovers the list with `=../2`.
- **ES:** La emisión del árbol usa lista de diferencias (`in_order_sequence/3` + `repeat_key/4`): cada elemento se consa una vez y no hay concatenaciones repetidas, por lo que cuesta $\Theta(n)$.
- **EN:** Tree emission uses a difference list (`in_order_sequence/3` + `repeat_key/4`): each element is consed once and there are no repeated concatenations, so it costs $\Theta(n)$.
- **ES:** Recursión de cola con LCO en `partition_acc/8`, `fill_vector/3`, `sift_loop/4`, `build_loop/3`, `heap_extract_loop/2`, `rb_insert_all_sequence/3` y `repeat_key/4`; no son de cola `quick_list/2`, `merge_lists/3`, `insert_node/3` ni `in_order_sequence/3`, y su coste de pila se declara en la tabla de operaciones y en _Limitaciones_.
- **EN:** Tail recursion with LCO in `partition_acc/8`, `fill_vector/3`, `sift_loop/4`, `build_loop/3`, `heap_extract_loop/2`, `rb_insert_all_sequence/3`, and `repeat_key/4`; `quick_list/2`, `merge_lists/3`, `insert_node/3`, and `in_order_sequence/3` are not tail-recursive, and their stack cost is declared in the operations table and under _Limitations_.
- **ES:** Propiedad y copias: no se copia ningún contenedor. Los términos de Prolog son inmutables y los enteros no requieren clonado, así que compartir celdas entre entrada y salida es seguro; `test/` lo comprueba con `copy_term/2` y comparación `==`.
- **EN:** Ownership and copying: no container is copied. Prolog terms are immutable and integers need no cloning, so sharing cells between input and output is safe; `test/` checks it with `copy_term/2` and `==` comparison.
- **ES:** Superficie de prueba: `heap_build/2`, `sift_down/4`, `rb_insert/3` y `rb_to_sequence/2` son helpers de paso e inspección declarados en `src:291-300` con sus precondiciones, no API de dominio adicional. `test/` verifica las invariantes con `max_heap/2`, `state_ok/2` y `rb_valid/5`; ningún predicado de `src/` devuelve un booleano opaco de validez.
- **EN:** Test surface: `heap_build/2`, `sift_down/4`, `rb_insert/3`, and `rb_to_sequence/2` are step and inspection helpers declared at `src:291-300` with their preconditions, not extra domain API. `test/` verifies invariants with `max_heap/2`, `state_ok/2`, and `rb_valid/5`; no predicate in `src/` returns an opaque validity boolean.
- **ES:** Organización de las pruebas: un fichero con tres grupos plunit y 10 tests; los cuatro algoritmos comparten los casos de `sort_case/3` mediante `forall/2`, de modo que un caso nuevo se añade una sola vez. No hay directiva `:- initialization(run_tests(...), main).`: el runner es la invocación de `swipl`, que ejecuta todos los grupos y propaga el fallo por el código de salida.
- **EN:** Test organisation: one file with three plunit groups and 10 tests; the four algorithms share the `sort_case/3` cases through `forall/2`, so a new case is added only once. There is no `:- initialization(run_tests(...), main).` directive: the runner is the `swipl` invocation, which executes every group and propagates failure through the exit code.
- **ES:** No se importan otros módulos del monorepo ni se usa ordenamiento o árbol balanceado de biblioteca dentro de la implementación, cumpliendo la independencia exigida por la especificación.
- **EN:** No other monorepo modules are imported and no library sorting or balanced tree is used inside the implementation, satisfying the spec's independence requirement.

**ES:** Este proyecto también está implementado en otros lenguajes. Explora el repositorio principal para consultar las demás versiones.

**EN:** This project is also implemented in other languages. Explore the main repository to see the other versions.

---

## 🔍 Checklist de validación / Validation checklist

- [x] **ES:** La suite nativa se ejecutó y su salida real está copiada en este README. / **EN:** The native suite ran and its real output is copied in this README.
- [x] **ES:** _Algoritmos y operaciones_ incluye explicación teórica (idea, invariantes, terminación, coste) y ejemplo razonado. / **EN:** _Algorithms & Operations_ includes theoretical explanation (idea, invariants, termination, cost) and a worked example.
- [x] **ES:** Cada caso de la especificación tiene su fila en _Cobertura de pruebas_. / **EN:** Every specification case has its row in _Test coverage_.
- [x] **ES:** Cada desviación del pseudocódigo, de la representación de `absent` o de la ubicación esperada está en _Adaptaciones idiomáticas_. / **EN:** Every deviation from pseudocode, `absent` representation, or expected location is in _Idiomatic adaptations_.
- [x] **ES:** Cada operación con fallo posible y su coste real/mutabilidad están en _Indicadores de fallo_ y _Algoritmos y operaciones_. / **EN:** Every fallible operation and its actual cost/mutability is in _Failure indicators_ and _Algorithms & Operations_.
- [x] **ES:** No hay rutas absolutas del autor, credenciales ni salidas inventadas. / **EN:** No author absolute paths, credentials, or invented outputs.
- [x] **ES:** Los enlaces relativos resuelven dentro del repositorio y el documento es bilingüe. / **EN:** Relative links resolve inside the repository and the document is bilingual.
- [x] **ES:** Ninguna sección repite en bloque lo que ya dice la especificación. / **EN:** No section copies the specification verbatim.

---

## 📚 Referencias / References

| Tipo / Kind | Referencia / Reference |
|---|---|
| Especificación / Specification | [`08_Efficient_Sort.md`](../../../../docs/core/algorithms/08_Efficient_Sort.md) |
| Guía por familias / Family guide | [`08_Efficient_Sort.md`](../../../../docs/implementations/08_Efficient_Sort.md) |
| Primera base del lenguaje / First language reference | `data_structures_basics` — [`../data_structures_basics/`](../data_structures_basics/) |
| Segunda base del lenguaje / Second language reference | `numbers` — [`../../foundations/numbers/`](../../foundations/numbers/) |
| Acta de evidencia / Evidence record | [`docs/evidence/algorithms/efficient_sort/prolog.md`](../../../../docs/evidence/algorithms/efficient_sort/prolog.md) |
| Guía de inicialización / Initialisation guide | [`core/00_Project_Initialization_Guide.md`](../../../../docs/core/00_Project_Initialization_Guide.md) |
| Adaptaciones idiomáticas / Idiomatic adaptations | [`AGENT_Template.md`](../../../../docs/AGENT_Template.md) |
| Validación de la documentación / Documentation validation | [`WORKFLOW.md`](../../../../docs/WORKFLOW.md) |
| Documentación oficial del lenguaje / Language official docs | [SWI-Prolog — Documentation & PLUnit](https://www.swi-prolog.org/pldoc/doc_for?object=section(%27packages/plunit.html%27)) |
