% Contrato: secuencias de enteros concretas o null como entrada ausente.
% La salida es una secuencia nueva o null; [] es una secuencia presente.
% Nodo rojo-negro propio: node(Color, Key, Count, Left, Right).
% Color es red o black; empty representa una hoja ausente negra.
%
% quick_sort(+SequenceOrNull, -SortedOrNull)
% merge_sort(+SequenceOrNull, -SortedOrNull)
% heap_sort(+SequenceOrNull, -SortedOrNull)
% red_black_tree_sort(+SequenceOrNull, -SortedOrNull)
%
% Adaptacion declarada (V2 funcional): las listas de Prolog son inmutables, asi
% que las cuatro operaciones devuelven una lista nueva y no tocan la entrada.
%   * quick_sort: tres grupos (menor, igual, mayor) sobre la lista, con pivote
%     obtenido por recorrido al medio. El grupo igual no se ordena.
%   * merge_sort: division a la mitad y fusion estable (la izquierda gana).
%   * heap_sort: max-heap plano sobre un **vector interno** (termino compuesto
%     v/N con lectura arg/3 y escritura setarg/3 en O(1)); la lista se convierte
%     en los bordes. No se degrada el heap a una lista indexada por recorrido.
%   * red_black_tree_sort: LLRB 2-3 persistente; cada insercion reconstruye
%     O(log d) nodos y la emision usa lista de diferencias, Theta(n).
% La superficie de prueba (heap_build, sift_down, rb_insert, rb_to_sequence) no
% es API de dominio adicional.

% ===== Quick Sort: tres grupos sobre listas =====

quick_sort(null, null) :- !.
quick_sort(Seq, Sorted) :-
    (   is_list(Seq)
    ->  quick_list(Seq, Sorted)
    ;   Sorted = null
    ).

quick_list([], []) :- !.
quick_list([X], [X]) :- !.
quick_list(List, Sorted) :-
    list_middle(List, Pivot),
    partition3(List, Pivot, Less, Equal, Greater),
    quick_list(Less, SortedLess),
    quick_list(Greater, SortedGreater),
    % Los intervalos de valores no se solapan: concatenar no reordena nada.
    append(SortedLess, Equal, Tail),
    append(Tail, SortedGreater, Sorted).

% Pivote por recorrido al medio: O(n) por llamada, sin acceso indexado constante.
list_middle(List, Middle) :-
    length(List, N),
    Half is N // 2,
    nth0(Half, List, Middle).

partition3(List, Pivot, Less, Equal, Greater) :-
    partition_acc(List, Pivot, [], LessRev, [], EqualRev, [], GreaterRev),
    reverse(LessRev, Less),
    reverse(EqualRev, Equal),
    reverse(GreaterRev, Greater).

partition_acc([], _, Less, Less, Equal, Equal, Greater, Greater) :- !.
partition_acc([X|Xs], Pivot, LessAcc, Less, EqualAcc, Equal, GreaterAcc, Greater) :-
    (   X < Pivot
    ->  partition_acc(Xs, Pivot, [X|LessAcc], Less, EqualAcc, Equal, GreaterAcc, Greater)
    ;   X > Pivot
    ->  partition_acc(Xs, Pivot, LessAcc, Less, EqualAcc, Equal, [X|GreaterAcc], Greater)
    ;   partition_acc(Xs, Pivot, LessAcc, Less, [X|EqualAcc], Equal, GreaterAcc, Greater)
    ).

% ===== Merge Sort: division a la mitad y fusion estable =====

merge_sort(null, null) :- !.
merge_sort(Seq, Sorted) :-
    (   is_list(Seq)
    ->  merge_sort_list(Seq, Sorted)
    ;   Sorted = null
    ).

merge_sort_list([], []) :- !.
merge_sort_list([X], [X]) :- !.
merge_sort_list(List, Sorted) :-
    length(List, N),
    Half is N // 2,
    split_at(Half, List, Left, Right),
    merge_sort_list(Left, SortedLeft),
    merge_sort_list(Right, SortedRight),
    merge_lists(SortedLeft, SortedRight, Sorted).

split_at(0, List, [], List) :- !.
split_at(N, [X|Xs], [X|Left], Right) :-
    N > 0,
    N1 is N - 1,
    split_at(N1, Xs, Left, Right).

% La izquierda gana en igualdad: fusion estable.
merge_lists([], Right, Right) :- !.
merge_lists(Left, [], Left) :- !.
merge_lists([A|As], [B|Bs], Sorted) :-
    (   A =< B
    ->  Sorted = [A|Tail],
        merge_lists(As, [B|Bs], Tail)
    ;   Sorted = [B|Tail],
        merge_lists([A|As], Bs, Tail)
    ).

% ===== Heap Sort: max-heap plano sobre un vector interno =====

% Vector de aridad N con argumentos 1..N: lectura y escritura en O(1).
list_to_vector(List, Vector) :-
    length(List, N),
    functor(Vector, v, N),
    fill_vector(1, List, Vector).

fill_vector(_, [], _) :- !.
fill_vector(I, [X|Xs], Vector) :-
    arg(I, Vector, X),
    I1 is I + 1,
    fill_vector(I1, Xs, Vector).

vector_to_list(Vector, List) :-
    Vector =.. [v|List].

vec_get(Vector, Index0, Value) :-
    Index is Index0 + 1,
    arg(Index, Vector, Value).

vec_swap(Vector, I0, J0) :-
    I is I0 + 1,
    J is J0 + 1,
    arg(I, Vector, A),
    arg(J, Vector, B),
    setarg(I, Vector, B),
    setarg(J, Vector, A).

sift_down_vector(Vector, Size, Root) :-
    Half is Size // 2,
    sift_loop(Vector, Size, Half, Root).

sift_loop(Vector, Size, Half, Root) :-
    (   Root < Half
    ->  vec_get(Vector, Root, RootValue),
        Left is 2 * Root + 1,
        vec_get(Vector, Left, LeftValue),
        (   LeftValue > RootValue -> Largest = Left ; Largest = Root ),
        Right is Left + 1,
        (   Right < Size
        ->  vec_get(Vector, Right, RightValue),
            vec_get(Vector, Largest, LargestValue),
            (   RightValue > LargestValue -> Next = Right ; Next = Largest )
        ;   Next = Largest
        ),
        (   Next =:= Root
        ->  true
        ;   vec_swap(Vector, Root, Next),
            sift_loop(Vector, Size, Half, Next)
        )
    ;   true
    ).

build_heap(Vector, Size) :-
    Half is Size // 2,
    Start is Half - 1,
    build_loop(Vector, Size, Start).

build_loop(Vector, Size, Index) :-
    (   Index >= 0
    ->  sift_down_vector(Vector, Size, Index),
        Next is Index - 1,
        build_loop(Vector, Size, Next)
    ;   true
    ).

heap_extract_loop(Vector, Last) :-
    (   Last >= 1
    ->  vec_swap(Vector, 0, Last),
        sift_down_vector(Vector, Last, 0),
        Next is Last - 1,
        heap_extract_loop(Vector, Next)
    ;   true
    ).

heap_sort(null, null) :- !.
heap_sort(Seq, Sorted) :-
    (   is_list(Seq)
    ->  list_to_vector(Seq, Vector),
        length(Seq, N),
        build_heap(Vector, N),
        Last is N - 1,
        heap_extract_loop(Vector, Last),
        vector_to_list(Vector, Sorted)
    ;   Sorted = null
    ).

% ===== Red-Black Tree Sort: LLRB 2-3 persistente =====

node_color(empty, black) :- !.
node_color(node(Color, _, _, _, _), Color).

is_red(Tree) :-
    node_color(Tree, Color),
    Color == red.

left_of(node(_, _, _, Left, _), Left) :- !.
left_of(empty, empty).

right_of(node(_, _, _, _, Right), Right) :- !.
right_of(empty, empty).

opposite(red, black).
opposite(black, red).

% Rotacion izquierda: reconstruye dos nodos y transfiere el color del enlace.
rotate_left(node(Color, Key, Count, Left, node(_, RightKey, RightCount, RightLeft, RightRight)),
            node(Color, RightKey, RightCount, node(red, Key, Count, Left, RightLeft), RightRight)) :- !.

% Rotacion derecha: reconstruye dos nodos y transfiere el color del enlace.
rotate_right(node(Color, Key, Count, node(_, LeftKey, LeftCount, LeftLeft, LeftRight), Right),
             node(Color, LeftKey, LeftCount, LeftLeft, node(red, Key, Count, LeftRight, Right))) :- !.

% Cambio de colores: el nodo y sus dos hijos rojos invierten su color.
flip_colors(node(Color, Key, Count, Left, Right),
            node(NewColor, Key, Count, NewLeft, NewRight)) :-
    opposite(Color, NewColor),
    recolor(Left, NewLeft),
    recolor(Right, NewRight).

recolor(node(Color, Key, Count, Left, Right),
        node(NewColor, Key, Count, Left, Right)) :-
    opposite(Color, NewColor).

% Tres reglas locales en orden; puede devolver una raiz roja.
repair(Node, Repaired) :-
    (   right_of(Node, Right0),
        is_red(Right0),
        left_of(Node, Left0),
        \+ is_red(Left0)
    ->  rotate_left(Node, AfterLeft)
    ;   AfterLeft = Node
    ),
    left_of(AfterLeft, Left1),
    (   is_red(Left1),
        left_of(Left1, LeftLeft),
        is_red(LeftLeft)
    ->  rotate_right(AfterLeft, AfterRight)
    ;   AfterRight = AfterLeft
    ),
    left_of(AfterRight, Left2),
    right_of(AfterRight, Right2),
    (   is_red(Left2), is_red(Right2)
    ->  flip_colors(AfterRight, Repaired)
    ;   Repaired = AfterRight
    ).

insert_node(empty, Value, Repaired) :- !,
    repair(node(red, Value, 1, empty, empty), Repaired).
insert_node(node(Color, Key, Count, Left, Right), Value, Repaired) :-
    (   Value < Key
    ->  insert_node(Left, Value, NewLeft),
        Node = node(Color, Key, Count, NewLeft, Right)
    ;   Value > Key
    ->  insert_node(Right, Value, NewRight),
        Node = node(Color, Key, Count, Left, NewRight)
    ;   NewCount is Count + 1,
        Node = node(Color, Key, NewCount, Left, Right)
    ),
    repair(Node, Repaired).

blacken(empty, empty) :- !.
blacken(node(_, Key, Count, Left, Right), node(black, Key, Count, Left, Right)).

% Emision in-order con lista de diferencias: cada elemento se consa una vez.
in_order_sequence(empty, Tail, Tail) :- !.
in_order_sequence(node(_, Key, Count, Left, Right), List, Tail) :-
    in_order_sequence(Left, List, Mid),
    repeat_key(Count, Key, Mid, Mid2),
    in_order_sequence(Right, Mid2, Tail).

repeat_key(0, _, Tail, Tail) :- !.
repeat_key(N, Key, [Key|T], Tail) :-
    N > 0,
    N1 is N - 1,
    repeat_key(N1, Key, T, Tail).
rb_insert_all_sequence([], Tree, Tree) :- !.
rb_insert_all_sequence([Value|Rest], Tree0, Tree) :-
    rb_insert(Tree0, Value, Tree1),
    rb_insert_all_sequence(Rest, Tree1, Tree).

red_black_tree_sort(null, null) :- !.
red_black_tree_sort(Seq, Sorted) :-
    (   is_list(Seq)
    ->  rb_insert_all_sequence(Seq, empty, Tree),
        rb_to_sequence(Tree, Sorted)
    ;   Sorted = null
    ).

% Superficie interna para comprobar invariantes con consult/1.
% Heap y UpdatedHeap son secuencias planas; Root es un indice desde cero.
% sift_down requiere 0 =< Root < Size =< longitud de Heap.
% Tree y UpdatedTree son empty o terminos node/5; rb_insert completa
% la insercion y deja negra la raiz.
%
% heap_build(+Sequence, -HeapOrNull)
% sift_down(+Heap, +Size, +Root, -UpdatedHeapOrNull)
% rb_insert(+Tree, +Value, -UpdatedTreeOrNull)
% rb_to_sequence(+Tree, -SequenceOrNull)

heap_build(null, null) :- !.
heap_build(Seq, Heap) :-
    (   is_list(Seq)
    ->  list_to_vector(Seq, Vector),
        length(Seq, N),
        build_heap(Vector, N),
        vector_to_list(Vector, Heap)
    ;   Heap = null
    ).

% Una llamada invalida devuelve null sin mutar la secuencia.
sift_down(Heap, Size, Root, Updated) :-
    (   is_list(Heap),
        integer(Size), integer(Root),
        Size > 0, Root >= 0, Root < Size,
        length(Heap, Length), Size =< Length
    ->  list_to_vector(Heap, Vector),
        sift_down_vector(Vector, Size, Root),
        vector_to_list(Vector, Updated)
    ;   Updated = null
    ).

rb_insert(null, _, null) :- !.
rb_insert(Tree, Value, Updated) :-
    insert_node(Tree, Value, Repaired),
    blacken(Repaired, Updated).

rb_to_sequence(null, null) :- !.
rb_to_sequence(Tree, Sequence) :-
    in_order_sequence(Tree, Sequence, []).
