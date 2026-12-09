%formula(+F)
formula(X) :- atom(X).
formula(not(P)) :- formula(P).
formula(and(P,Q)) :- formula(P), formula(Q).
formula(or(P,Q)) :- formula(P), formula(Q).

desde(X,X).
desde(X,Y) :- N is X+1, desde(N,Y).

%formula(+XS, -F)
formula(XS, F) :- desde(1,N), formula_largo(XS, N, F).

%formula_largo(+XS, +N, -F)
formula_largo(XS, 1, F) :- member(F, XS).
formula_largo(XS, N, not(F)) :-
    N > 1,
    N2 is N-1,
    formula_largo(XS, N2, F).
formula_largo(XS, N, and(P, Q)) :- 
    N > 2,          % largo(P) >= 1, largo(Q) >= 1, largo(AND) = 1. requiere N > 2
    N2 is N - 2,    % dejo 1 que consume AND y al menos 1 para Q
    between(1, N2, LargoP),
    LargoQ is N - 1 - LargoP, % dejo 1 que consume AND
    formula_largo(XS, LargoP, P),
    formula_largo(XS, LargoQ, Q).
formula_largo(XS, N, or(P, Q)) :- 
    N > 2,          % largo(P) >= 1, largo(Q) >= 1, largo(AND) = 1. requiere N > 2
    N2 is N - 2,    % dejo 1 que consume AND y al menos 1 para Q
    between(1, N2, LargoP),
    LargoQ is N - 1 - LargoP, % dejo 1 que consume AND
    formula_largo(XS, LargoP, P),
    formula_largo(XS, LargoQ, Q).


%---------------------

% generarRompecabezas(+S, -R)
generarRompecabezas(S, R) :-
    composiciones(S, LS),
    permutation(LS, R).
    


%composiciones(+S, -LS)
composiciones(S, [S]) :- length(S, N), N >= 2.
composiciones(S, [S1 | LS2]) :-
    length(S, NS1),
    MS1 is NS1 - 1,
    between(2, MS1, N),
    componer(S, N, S1, S2),
    composiciones(S2, LS2).

%componer(+S, -S1, -S2)
componer(S, NS1, S1, [X | S2]) :-
    append(S1, S2, S),
    length(S1, NS1),
    append(_, [X], S1),
    S2 \= [].

/*
%composiciones(+S, -LS)
composiciones(S, [S]) :- length(S, N), N >= 2.
composiciones(S, [S1 | LS2]) :-
    componer(S, S1, S2),
    composiciones(S2, LS2).
    

%componer(+S, -S1, -S2)
componer(S, S1, [X | S2]) :-
    append(S1, S2, S),
    S1 = [_, _ | _],
    append(_, [X], S1),
    S2 \= [].
    */

% ---------------------

% variablesLibresAux(+M, -FV)
variablesLibresAux(M, FV) :-
	variablesLigadas(M, BV),
  variables(M, V),
	diferencia(V, BV, FVList),
  list_to_set(FVList, FV).

% variablesLibres(+M, -FV)
variablesLibres(app(M,N), FV) :-
  variablesLibresAux(M, FVM), variablesLibresAux(N, FVN),
  append(FVM, FVN, FVList),
  list_to_set(FVList, FV).

variablesLibres(M, FV) :-
  M \= app(_,_),
  variablesLibresAux(M, FV).

% variablesLigadas(+M, -BV)
variablesLigadas(var(_), []).
variablesLigadas(lam(X, M), [X | BVM]) :- variablesLigadas(M, BVM).
variablesLigadas(app(M, N), BV) :-
  variablesLigadas(M, BVM),
  variablesLigadas(N, BVN),
  append(BVM, BVN, BV).

% variables(+M, -V)
variables(var(X), [X]).
variables(lam(X, M), [X | VM]) :- variables(M, VM).
variables(app(M, N), V) :-
  variables(M, VM),
  variables(N, VN),
  append(VM, VN, V).

% diferencia(+L1, +L2, L3)
diferencia([], _, []).
diferencia([X | T1], L2, [X | T3]) :- not(member(X, L2)), diferencia(T1, L2, T3).
diferencia([X | T1], L2, L3) :- member(X, L2), diferencia(T1, L2, L3).

% tamano(+M, -T)
tamano(var(_), 1).
tamano(lam(_, M), T) :-
  tamano(M, TM),
  T is 1 + TM.
tamano(app(M, N), T) :-
  tamano(M, TM),
  tamano(N, TN),
  T is 1 + TM + TN.


% generarLambdaTerminos(+XS, -M)
generarLambdaTerminos(XS, M) :-
    XS = [_ | _], % tiene al menos 1 natural para usar
    desde(1, L),
    generarLambdaLargo(XS, L, M).

% generarLambdaLargo(+XS, +L, -M)
generarLambdaLargo(XS, 1, var(X)) :- member(X, XS).

generarLambdaLargo(XS, L, lam(X, M)) :-
    L >= 2,      % λ consume 1 variable y se deja al menos 1 para M
    L2 is L - 1, % λ consume 1 variable en X
    member(X, XS),
    generarLambdaLargo(XS, L2, M).

generarLambdaLargo(XS, L, app(M, N)) :-
    L >= 2,      % app no consume variable pero se deja al menos 1 para cada término
    L2 is L - 1, % dejo al menos 1 variable para N
    between(1, L2, LM),
    LN is L - LM,
    generarLambdaLargo(XS, LM, M),
    generarLambdaLargo(XS, LN, N).