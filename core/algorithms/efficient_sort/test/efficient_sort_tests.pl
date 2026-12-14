:- use_module(library(plunit)).
:- consult('../src/efficient_sort.pl').

% Casos de prueba de la especificacion 08_Efficient_Sort.md.
%
% Adaptacion: Prolog usa listas inmutables; la identidad/propiedad de
% contenedores mutables no es observable, asi que se verifica que la entrada
% conserva su contenido. `null` es la entrada/salida ausente (distinta de []).
% La fila "Secuencia de tamano impar y par", "Dos elementos" y "Un solo
% elemento y vacia" agrupan varias entradas en una fila: se ejecutan como un
% unico caso con todas sus entradas.

sort_case(unordered_sequence, [[12, 11, 13, 5, 6, 7]], [[5, 6, 7, 11, 12, 13]]).
sort_case(sequence_with_duplicates, [[4, 10, 3, 5, 1, 4]], [[1, 3, 4, 4, 5, 10]]).
sort_case(all_equal, [[5, 5, 5]], [[5, 5, 5]]).
sort_case(ascending, [[1, 2, 3, 4, 5]], [[1, 2, 3, 4, 5]]).
sort_case(reverse_ordered_sequence, [[9, 8, 7, 6, 5, 4]], [[4, 5, 6, 7, 8, 9]]).
sort_case(odd_and_even_sized_sequences, [[3, 1, 2], [4, 2, 1, 3]], [[1, 2, 3], [1, 2, 3, 4]]).
sort_case(sequence_with_negatives, [[0, -5, 7, -2, 3]], [[-5, -2, 0, 3, 7]]).
sort_case(two_elements, [[2, 1], [1, 2], [1, 1]], [[1, 2], [1, 2], [1, 1]]).
sort_case(repeated_negatives, [[-1, 0, -1]], [[-1, -1, 0]]).
sort_case(single_element_and_empty, [[1], []], [[1], []]).

sort_algorithm(quick_sort).
sort_algorithm(merge_sort).
sort_algorithm(heap_sort).
sort_algorithm(red_black_tree_sort).

check_sort_case(Algorithm, Name) :-
    sort_case(Name, Inputs, Expected),
    forall(nth0(I, Inputs, Input),
           ( nth0(I, Expected, Want),
             copy_term(Input, Fresh),
             call(Algorithm, Fresh, Got),
             (   Got == Want, Fresh == Input,
                 msort(Input, Sorted), Sorted == Got
             ->  true
             ;   format(user_error, "~w should sort ~w in case ~w as ~w but got ~w~n",
                        [Algorithm, Input, Name, Want, Got]),
                 fail
             ))).

check_absent(Algorithm) :-
    call(Algorithm, null, Out),
    Out == null,
    forall(member(Seq, [[], [0], [-1]]),
           ( call(Algorithm, Seq, R), R \== null, R == Seq )).

:- begin_tests(sorting).

test(quick_sort_cases, [forall(sort_case(Name, _, _))]) :-
    check_sort_case(quick_sort, Name).
test(merge_sort_cases, [forall(sort_case(Name, _, _))]) :-
    check_sort_case(merge_sort, Name).
test(heap_sort_cases, [forall(sort_case(Name, _, _))]) :-
    check_sort_case(heap_sort, Name).
test(red_black_tree_sort_cases, [forall(sort_case(Name, _, _))]) :-
    check_sort_case(red_black_tree_sort, Name).

test(absent_input_is_distinct_from_present_values, [forall(sort_algorithm(A))]) :-
    check_absent(A).

:- end_tests(sorting).

% ---- Heap: invariantes comprobadas en test/ ----

heap_case([12, 11, 13, 5, 6, 7]).
heap_case([4, 10, 3, 5, 1, 4]).
heap_case([9, 8, 7, 6, 5, 4]).
heap_case([0, -5, 7, -2, 3]).
heap_case([3, 1, 2]).
heap_case([4, 2, 1, 3]).
heap_case([5, 5, 5]).
heap_case([1]).
heap_case([2, 1]).
heap_case([]).

max_heap(Heap, Size) :-
    forall(( between(1, Size, Child0), Child is Child0 - 1, Child > 0 ),
           ( Parent is (Child - 1) // 2,
             nth0(Parent, Heap, P), nth0(Child, Heap, C), P >= C )).

swap(List, I, J, Swapped) :-
    nth0(I, List, A), nth0(J, List, B),
    length(List, N), N1 is N - 1,
    findall(X, ( between(0, N1, K), nth0(K, List, V),
                 ( K =:= I -> X = B ; K =:= J -> X = A ; X = V ) ), Swapped).

prefix_suffix(Heap, Active, Prefix, Suffix) :-
    length(Prefix, Active), append(Prefix, Suffix, Heap).

state_ok(Heap, Active) :-
    prefix_suffix(Heap, Active, Prefix, Suffix),
    max_heap(Prefix, Active),
    msort(Suffix, SortedSuffix), Suffix == SortedSuffix,
    forall(( member(P, Prefix), member(S, Suffix) ), P =< S).

extract_all(Heap, Active) :-
    Active =< 1, !,
    state_ok(Heap, Active).
extract_all(Heap, Active) :-
    Last is Active - 1,
    swap(Heap, 0, Last, Swapped),
    sift_down(Swapped, Last, 0, Next),
    Next \== null,
    state_ok(Next, Last),
    extract_all(Next, Last).

:- begin_tests(heap).

test(build_makes_max_heap, [forall(heap_case(Seq))]) :-
    heap_build(Seq, Heap),
    Heap \== null,
    length(Seq, N), length(Heap, N),
    msort(Seq, S), msort(Heap, S),
    max_heap(Heap, N).

test(each_extraction_keeps_heap_and_sorted_suffix, [forall(heap_case(Seq))]) :-
    heap_build(Seq, Heap),
    length(Heap, N),
    state_ok(Heap, N),
    extract_all(Heap, N),
    true.

:- end_tests(heap).

% ---- Rojo-negro: invariantes tras cada insercion completa ----

rb_case(left_rotation, [1, 2]).
rb_case(right_rotation_and_colors, [3, 2, 1]).
rb_case(combined_rotations, [3, 1, 2]).
rb_case(propagation_ascending, [1, 2, 3, 4, 5, 6, 7]).
rb_case(propagation_descending, [7, 6, 5, 4, 3, 2, 1]).
rb_case(counts, [2, 2, 1, 3, 2]).

rb_color(empty, black).
rb_color(node(C, _, _, _, _), C).

% rb_valid(+Tree, +Low, +High, -BlackHeight, -CountSum)
rb_valid(empty, _, _, 1, 0).
rb_valid(node(Color, Key, Count, L, R), Low, High, BH, Sum) :-
    memberchk(Color, [red, black]),
    integer(Count), Count > 0,
    ( Low == none -> true ; Key > Low ),
    ( High == none -> true ; Key < High ),
    ( Color == red -> rb_color(L, black), rb_color(R, black) ; true ),
    rb_color(R, RColor), RColor == black,
    rb_valid(L, Low, Key, BHL, SL),
    rb_valid(R, Key, High, BHR, SR),
    BHL =:= BHR,
    ( Color == black -> BH is BHL + 1 ; BH = BHL ),
    Sum is SL + SR + Count.

rb_insert_all([], _, Tree, Tree).
rb_insert_all([V|Vs], N0, Tree0, Tree) :-
    rb_insert(Tree0, V, Tree1),
    Tree1 \== null,
    N is N0 + 1,
    Tree1 \== empty,
    rb_color(Tree1, black),
    rb_valid(Tree1, none, none, _, Sum),
    Sum =:= N,
    rb_insert_all(Vs, N, Tree1, Tree).

:- begin_tests(red_black).

test(invariants_after_each_insertion, [forall(rb_case(_, Seq))]) :-
    rb_insert_all(Seq, 0, empty, Tree),
    rb_to_sequence(Tree, Out),
    msort(Seq, Out).

test(counts_merge_duplicate_keys) :-
    rb_insert_all([2, 2, 1, 3, 2], 0, empty, Tree),
    Tree = node(_, 2, 3, _, _).

test(empty_tree_is_empty_sequence) :-
    rb_to_sequence(empty, Out),
    Out == [].

:- end_tests(red_black).
