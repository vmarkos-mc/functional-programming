module Rewind where

fac :: Integer -> Integer
fac = go 1
    where
        go :: Integer -> Integer -> Integer
        go acc 0 = acc
        go acc n = go (acc * n) (n - 1)


-- The bang pattern evaluates the first layer of wrapping
fac' :: Integer -> Integer
fac' = go 1
    where
        go :: Integer -> Integer -> Integer
        go !acc 0 = acc
        go !acc n = go (acc * n) (n - 1)