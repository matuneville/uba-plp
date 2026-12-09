data Form =
    Prop String
    | And Form Form
    | Or Form Form
    | Neg Form
    deriving (Show, Eq)

foldForm :: (String -> b) -> (b -> b -> b) -> (b -> b -> b) -> (b -> b) -> Form -> b
foldForm fProp fAnd fOr fNeg form = case form of
    Prop s    -> fProp s
    And f1 f2 -> fAnd (foldForm fProp fAnd fOr fNeg f1) (foldForm fProp fAnd fOr fNeg f2)
    Or f1 f2  -> fOr (foldForm fProp fAnd fOr fNeg f1) (foldForm fProp fAnd fOr fNeg f2)
    Neg f     -> fNeg (foldForm fProp fAnd fOr fNeg f)

{-
fnn (And (Prop "x") (Neg (Or (Prop "y") (Neg (Prop "z"))))) True
  = And (Prop "x") (And (Neg (Prop "y")) (Prop "z"))

fnn (And (Prop "x") (Neg (Or (Prop "y") (Neg (Prop "z"))))) False
  = Or (Neg (Prop "x")) (Or (Prop "y") (Neg (Prop "z")))
-}

fnn :: Form -> Bool -> Form
fnn f True = fnnAux f
fnn f False = fnnAux (Neg f)

fnnAux :: Form -> Form
fnnAux =
    foldForm
    (\s -> Prop s)
    (\rec1 rec2 -> And rec1 rec2)
    (\rec1 rec2 -> Or rec1 rec2)
    negFnn

-- toma el resultado recursivo, que ya está en FNN
negFnn :: Form -> Form
negFnn (Prop s)    = Neg (Prop s)                -- ¬a = ¬a
negFnn (And f1 f2) = Or (negFnn f1) (negFnn f2)  -- ¬(f1 ∧ f2) = ¬f1 ∨ ¬f2
negFnn (Or f1 f2)  = And (negFnn f1) (negFnn f2) -- ¬(f1 ∨ f2) = ¬f1 ∧ ¬f2
negFnn (Neg f)     = f                           -- ¬¬a = a

-- VERSIÓN VIEJA (incorrecta): niega pero sin recursión
negFnn' :: Form -> Form
negFnn' (Prop s)    = Neg (Prop s)
negFnn' (And f1 f2) = Or  (Neg f1) (Neg f2) -- ✗ Neg sin resolver
negFnn' (Or f1 f2)  = And (Neg f1) (Neg f2) -- ✗ Neg sin resolver
negFnn' (Neg f)     = f

{- Por qué no anda:
   Solo pone Neg delante de f1 y f2, pero no empuja la negación hacia los
   átomos. Si f1 o f2 no son átomos, queda una Neg sobre algo que no es
   un átomo, y eso no es FNN.

   negFnn' (Or (Prop "y") (Neg (Prop "z")))
     = And (Neg (Prop "y")) (Neg (Neg (Prop "z")))   -- doble negación
   debería ser: And (Neg (Prop "y")) (Prop "z")
-}