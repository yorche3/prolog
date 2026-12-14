% Contrato: secuencias de enteros concretas o null como entrada ausente.
% La salida es una secuencia nueva o null; [] es una secuencia presente.
% Nodo rojo-negro propio: node(Color, Key, Count, Left, Right).
% Color es red o black; empty representa una hoja ausente negra.
%
% quick_sort(+SequenceOrNull, -SortedOrNull)
% merge_sort(+SequenceOrNull, -SortedOrNull)
% heap_sort(+SequenceOrNull, -SortedOrNull)
% red_black_tree_sort(+SequenceOrNull, -SortedOrNull)

quick_sort(_, null).

merge_sort(_, null).

heap_sort(_, null).

red_black_tree_sort(_, null).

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

heap_build(_, null).

sift_down(_, _, _, null).

rb_insert(_, _, null).

rb_to_sequence(_, null).