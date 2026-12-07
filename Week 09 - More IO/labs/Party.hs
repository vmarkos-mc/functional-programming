module Party where

import Employee
import Data.Tree ( Tree(Node) )
import qualified Control.Applicative as X

glCons :: Employee -> GuestList -> GuestList
glCons emp@(Emp _ f) (GL emps fun) = GL (emp:emps) (fun + f)
-- Named alternative
-- glCons (Emp { empName = _, empFun = f}) (emps, fun) = GL (emp:emps) (fun + f)

{-
In algebra, a Monoid is a set, X, with an operation, *, such that:

1. There exists an element e in X such that e*x = x*e = x for each x in X.
2. For each x, y, z in X: x * (y * z) = (x * y) * z, so we can just write x * y * z.

Besides + and * in numbers, function composition is also an operator with those properties on the 
set of all valid Haskell types.

Consider, lists, for example, i.e., let L(a) = { x is a list in Haskell of type a }. In this case:

* e == [] (of type a)
* * == ++, i.e., a * b ==  a ++ b, i.e., we concatenate two lists.

It is trivial to verify that:

* [] ++ x == x == x ++ [].
* x ++ (y ++ z) == (x ++ y) ++ z.

So, the set of all lists of type a, L(a), is a Monoid.
-}

{-
If we want to declare that a list is an instance of Semigroup:

instance Semigroup List where
    <> = ++
-}

instance Semigroup GuestList where
    (<>) (GL l1 f1) (GL l2 f2) = GL (l1 ++ l2) (f1 + f2)

instance Monoid GuestList where
    mempty = GL [] 0

moreFun :: GuestList -> GuestList -> GuestList
moreFun a b = if compare a b == GT then a else b


treeFold :: Monoid b => (a -> [b] -> b) -> [b] -> Tree a -> b
treeFold bind acc (Node x subF) = foldr (<>) mempty
    $ (bind x acc) : (map (treeFold bind acc) subF)


nextLevel :: Employee -> [(GuestList, GuestList)] -> (GuestList, GuestList)
nextLevel boss@(Emp _ f) gls = (
    -- Keep boss, drop sub-bosses
    glCons boss (foldr (<>) mempty (map snd gls))
    -- Drop boss, keep sub-bosses
    , foldr (<>) mempty (map fst gls)
    )


maxFun :: Tree Employee -> GuestList
maxFun = (uncurry moreFun) . (treeFold nextLevel [])