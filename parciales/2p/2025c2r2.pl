subseq(S, SS) :- append(A, _, S), append(_, SS, A), SS \= [].

% subseqDeTodas(+S, +SS)
% Quiero ver que S es subsecuencia de todas las listas de SS.
esSubSeqDeTodas(_, []).
esSubSeqDeTodas(S, [H | T]) :- subseq(H, S), esSubSeqDeTodas(S, T).


% secuenciaRepetida(+M, -S)
secuenciaRepetida([], _).
secuenciaRepetida([HM | TM], SubH) :- subseq(HM, SubH), esSubSeqDeTodas(SubH, TM).

% secuenciaMáxima(+M,-S)
secuenciaMáxima(M, S) :-
    secuenciaRepetida(M, S),
    length(S, N),
    not((secuenciaRepetida(M, S2), length(S2, N2), N2 > N)).

desde(X,X).
desde(X,Y) :- N is X+1, desde(N,Y).


% ------


% todasLasMatrices(-M)
todasLasMatrices(M) :-
    desde(1, N),
	between(1, N, J),
	K is N - J,
    matrizDimNJ(K, J, M).

matrizDimNJ(_, 0, []).
matrizDimNJ(K, J, [F | M]) :-
    J > 0,
    length(F, K),
    J2 is J-1,
    matrizDimNJ(K, J2, M).

/*
% matrizDimNJ(+N, +J, -M).
% N es columnas y J es filas
matrizDimNJ(N, J, M) :- 
	listaConListaCualquiera(J, N, M).

% listaConListaCualquiera(+J, +N, -M)
listaConListaCualquiera(0,_, []).
listaConListaCualquiera(J, N, [L | T]) :-
    listaConElementoCualquiera(N, L),
    J > 0,
    J2 is J-1,
    listaConListaCualquiera(J2,N, T).

% listaConElementoCualquiera(+J, -M)
listaConElementoCualquiera(1, [_]).
listaConElementoCualquiera(J, [_ | T]) :- 
    J > 1,
    J2 is J-1,
    listaConElementoCualquiera(J2, T).

*/