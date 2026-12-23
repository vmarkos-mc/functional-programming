module Calc where

import Parser ( parseExp )

data ExprT  = Lit Integer
            | Add ExprT ExprT
            | Mul ExprT ExprT
    deriving (Show, Eq)


class Expr a where
    lit :: Integer -> a
    add :: a -> a -> a
    mul :: a -> a -> a


instance Expr ExprT where
    lit = Lit
    add = Add
    mul = Mul


eval :: ExprT -> Integer
eval (Lit n)      = n
eval (Add a b)    = (eval a) + (eval b)
eval (Mul a b)    = (eval a) * (eval b)


evalStr :: String -> Maybe Integer
evalStr = fmap eval . (parseExp Lit Add Mul)