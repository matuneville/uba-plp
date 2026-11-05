/*
a) Implementar el predicado caminoDesde(+P, -C) que es verdadero cuando C es un camino en un
tablero infinito a partir de una posicion inicial P. Representaremos a los caminos como una lista de
posiciones (X,Y), donde X e Y son numeros enteros. En cada paso hay cuatro direcciones posibles:
arriba, abajo, izquierda y derecha.

Por ejemplo
?- caminoDesde((0,0),C).
C = [(0, 0)] ;
C = [(0, 0), (0, 1)] ;
C = [(0, 0), (0, -1)] ;
C = [(0, 0), (1, 0)] ;
C = [(0, 0), (-1, 0)] ;
C = [(0, 0), (0, 1), (0, 2)] ;
C = [(0, 0), (0, 1), (0, 0)] ;
C = [(0, 0), (0, 1), (1, 1)] ;
C = [(0, 0), (0, 1), (-1, 1)] ;
C = [(0, 0), (0, -1), (0, 0)] ;
C = [(0, 0), (0, -1), (0, -2)] ;
...
*/
desde(X,X).
desde(X,Y) :- N is X+1, desde(N,Y).

caminoDesde(P, C) :- desde(0, N), caminoDesdeHasta(P, N, C).

% caminoDesdeHasta(+P, +N, -C)
caminoDesdeHasta(P, 0, [P]).
caminoDesdeHasta(P, N, [P | C]) :-
    N > 0,
    movimiento(P, NuevoP),
    NResto is N-1,
    caminoDesdeHasta(NuevoP, NResto, C).

movimiento(P, Q) :- arriba(P, Q).
movimiento(P, Q) :- abajo(P, Q).
movimiento(P, Q) :- izquierda(P, Q).
movimiento(P, Q) :- derecha(P, Q).

arriba((X1,Y1),(X1,Y2)) :- Y2 is Y1 + 1.
abajo((X1,Y1),(X1,Y2)) :- Y2 is Y1 - 1.
izquierda((X1,Y1),(X2,Y1)) :- X2 is X1 - 1.
derecha((X1,Y1),(X2,Y1)) :- X2 is X1 + 1.

/*
b) Trabajaremos con el conocido problema de optimizacion de la mochila. Consideremos definidos los
hechos objeto(?Id,?P,?V) que instancian diversos objetos con identificador Id, peso P y valor V.
Implementar el predicado mochila(+C,-L) que es verdadero cuando L es una lista de identificadores
de objetos que al guardarlos en la mochila no supera su capacidad C.

Por ejemplo, supongamos definidos los siguientes objetos:
objeto(1,50,10).
objeto(2,75,15).
objeto(3,60,5).
objeto(4,10,1).
Luego, podemos realizar la siguiente consulta:
?- mochila(70,L).
L = [] ;
L = [1] ;
L = [1, 4] ;
L = [3] ;
L = [3, 4] ;
L = [4] ;
false.

Notar que consideramos a las listas como conjuntos, por lo tanto no se deben devolver soluciones
repetidas, es decir, listas que contengan los mismos elementos en distinto orden. El orden de los
elementos dentro de la lista es arbitrario.
*/

objeto(1,50,10).
objeto(2,75,15).
objeto(3,60,5).
objeto(4,10,1).

mochila(_, []).
mochila(C, [Id | L]) :-
    C >= 0,
    objeto(Id, Peso, _),
    PesoRestante is C - Peso,
    PesoRestante >= 0,
    mochila(PesoRestante, L),
    idMayorQueTodos(Id, L).

idMayorQueTodos(Id, L) :- not((member(Id2, L), Id2 >= Id)).


/*
c) Analizar la reversibilidad de los parametros C y L del predicado anterior.

C no es reversible (-C) ya que la linea "C >= 0," requiere un C instanciado

L sí es reversible ya que chequea que sus Id cumplan los requisitos y, al mismo tiempo,
va haciendo recursion disminuyendo C, hasta llegar al caso base.
*/


/*
d) Definir el predicado mejorMochila(+C,-L) que es verdadero cuando L es una lista de identificadores
de objetos que se pueden guardar en la mochila tal que no superen la capacidad C y maximicen el
valor. Puede haber mas de una solucion.

Por ejemplo:
?- mejorMochila(70,L).
L = [1, 4] ;
false.
*/

valorTotal([], 0).
valorTotal([IdH | IdT], V) :- objeto(IdH, _, V1), valorTotal(IdT, V2), V is V1 + V2.

mejorMochila(C, L) :- mochila(C, L), valorTotal(L, V), not((mochila(C, L2), valorTotal(L2, V2), V2 > V)).