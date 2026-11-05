% a) Definir el predicado `unico(+L,-U)` que es verdadero cuando `U` aparece una sola vez
% en la lista `L`. Resolver sin contar apariciones. Por ejemplo:
% ?- unico([a,b,c,a,a,b,d],U).
% U = c ; U = d ; false.


% unico([U], U).
% unico([H], U) :- H \= U.
% unico([U | T], U) :- not(member(T, U)), delete(T, U, T_sin_U), unico(T_sin_U, U).
% unico([H | T], U) :- H \= U, delete(T, H, T_sin_H), unico(T_sin_H, U).

unico(L, U) :-
    member(U, L),
    not((append(L1, L2, L), member(U, L1), member(U, L2))).

unico2([U | T], U) :- not(member(U, T)).
unico2([H | T], U) :- delete(T, H, T_sin_H), unico2(T_sin_H, U).

% b) Definir el predicado `sinRepetidos(+L)` que represente la siguiente propiedad:
% una lista L hace verdadero a sinRepetidos si todos sus elementos son únicos.

sinRepetidos(L) :- not((member(U, L), not(unico(L, U)))).

% c) En este inciso vamos a representar a un subconjunto de las fórmulas de lógica proposicional
% con negación e implicación.
% Los átomos utilizados serán `neg(P)` e `imp(P,Q)`, con `P` y `Q` fórmulas.
% Definir el predicado `formula(+VS,-F)` que instancia en `F` **todas** las fórmulas que
% usan las variables proposicionales que aparecen en la lista `VS`. Por ejemplo:

/*
?- formula([p,q],F).
F = p;
F = q;
F = neg(p);
F = neg(q);
F = neg(neg(p));
F = neg(neg(q));
F = imp(p,p);
F = imp(p,q);
...
F = neg(imp(q,q));
F = imp(p,neg(p));
...
F = imp(neg(q),imp(neg(p),p));
...

Sugerencia: prestar atención al orden en que se devuelven los resultados.
No es necesario que se mantenga el orden del ejemplo, pero sí que se instancien todas las fórmulas.
*/

desde(X,X).
desde(X,Y) :- N is X+1, desde(N,Y).

formula(VS, F) :- desde(1,N), formulaLargo(VS, N, F).

% Largo N es la cantidad de variables y predicados unarios o binarios
% Ej:   largo(p) = 1
%       largo(neg(p)) = 2
%       largo(imp(p,q)) = 3
formulaLargo(VS, 1, V) :- member(V, VS).

formulaLargo(VS, N, neg(F)) :-
    N > 1,
    M is N-1, % neg consume largo 1, F tiene que tener largo N-1
    formulaLargo(VS, M, F).

formulaLargo(VS, N, imp(F1, F2)) :-
    N > 2,
    M is N-1, % imp consume largo 1
    between(1, M, NF1),
    NF2 is M-NF1, % si NF2 = 0, no unifica y se skipea
    formulaLargo(VS, NF1, F1),
    formulaLargo(VS, NF2, F2).

% d) ¿El predicado anterior es reversible en `F`? Justificar brevemente.

% No es reversible en F.
% Con F instanciada, formula(+VS, +F) genera fórmulas por tamaño creciente
% y las compara con F.
% - Si F es una fórmula sobre VS, la encuentra y responde true, pero deja
%   puntos de elección abiertos: si se piden más soluciones con ;, N sigue
%   creciendo sin cota y no termina (debería dar false).
% - Si F no es una fórmula sobre VS (por ejemplo neg(z) con VS = [p,q]),
%   nunca se genera, N crece sin cota y no termina (debería dar false).