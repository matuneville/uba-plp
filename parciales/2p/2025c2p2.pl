% En este ejercicio trabajaremos con melodías. Se cuenta con el predicado
% nota(?N) que es verdadero cuando N es una nota (do,re,mi,etc). Las
% melodías pueden ser notas o construirse con el término sec(M1,M2), que
% representa una secuencia de dos melodías. Así, un ejemplo de melodía
% podría ser sec(sec(do,fa),la), que representa la melodía do,fa,la.

% nota(?N)
nota(do).
nota(re).
% nota(mi).

% sec(M1, M2)
sec(M1, M2) :- nota(M1), nota(M2).

% a) Definir el predicado listaAMelodía(+L,-M) que es verdadero cuando M es % una melodía que contiene en orden las notas de la lista L.


% listaAMelodía(+L,-M)
listaAMelodia([N], N).
listaAMelodia(L, sec(M1, M2)) :-
    length(L, LargoL), LargoL > 1,
    append(L1, L2, L),
    L1 \= [], L2 \= [],
    listaAMelodia(L1, M1), listaAMelodia(L2, M2).

% b) Definir el predicado submelodía(+M,-S) que es verdadero cuando S es una
% subsecuencia de M. Una melodía S es subsecuencia de una melodía M cuando S
% es un subtérmino dentro de la estructura de M, obtenido siguiendo algún
% camino de sec sin reordenar ni omitir partes. Es decir, la melodía
% sec(do, sec(re,mi)) tiene como subsecuencias a sec(re,mi) y sec(do,sec(re,mi)),
% pero no son subsecuencias sec(do,re), sec(do,mi), do, re ni mi. Por ejemplo:

% submelodía(+M,-S) 
submelodia(sec(M1,M2), sec(M1,M2)).
submelodia(sec(M1,_), S) :- submelodia(M1,S).
submelodia(sec(_,M2), S) :- submelodia(M2,S).

% El predicado es reversible en `S` (`?S`).
% Al estar `M` totalmente instanciado (`+M`), representa una estructura de término finita.
% Sobre `S` únicamente se realizan unificaciones puras, las cuales operan como generador
% si `S` está libre (`-S`) o como test de igualdad estructural si `S` esta instanciado (`+S`).
% Como cada llamada recursiva evalúa una subestructura estrictamente menor (`M1` o `M2`),
% la profundidad del árbol de búsqueda de Prolog es finita, garantizando la terminación
% completa del proceso en ambos casos

% c) Definir el predicado sinSubmelodíasEnComun(+M1,+M2) que es verdadero cuando M1 y M2
% no tienen submelodías en común.

% sinSubmelodiasEnComun(+M1,+M2)
sinSubmelodíasEnComun(M1,M2) :-
    % submelodia(M1,S1), submelodia(M2,S2), S1 \= S2.
    % esta mal eso ya que devuelve muchos true o false, para cualquier par de submelodias
    not((submelodia(M1,S1), submelodia(M2,S2), S1 = S2)).

% d) Definir el predicado melodía(-M) que instancia en M todas las melodías.
% No se permite definir melodía en función de listaAMelodía, debe definirse generando las
% estructuras en cada paso.

desde(X,X).
desde(X,Y) :- N is X+1, desde(N,Y).

% melodia(-M)
melodia(M) :-
    desde(0, N),
    melodiaProfundidad(N, M).

melodiaProfundidad(0, M) :- nota(M).
melodiaProfundidad(N, sec(M1, M2)) :-
    N > 0, N2 is N-1,
    between(0, N2, N3),
    N4 is N2-N3,
    melodiaProfundidad(N3, M1), melodiaProfundidad(N4, M2).
    
