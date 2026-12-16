module Calc where

data ExprT  = Lit Integer
            | Add ExprT ExprT
            | Mul ExprT ExprT
    deriving (Show, Eq)


eval :: ExprT -> Integer
eval (Lit n)      = n
eval (Add a b)    = (eval a) + (eval b)
eval (Mul a b)    = (eval a) * (eval b)


evalStr :: String -> Maybe Integer
evalStr = ...