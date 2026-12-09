module Party where

import Employee
import Data.Tree ( Tree(Node) )
import qualified Control.Applicative as X


{-
<-              : Takes impurity on the right and returns a pure value.
let ... = ...   : Takes purity and binds it to other purity

return          : "Returns" a value in the corresponding monad (no break statement).
pure            : Same as return, just modern.
-}

main :: IO ()
main = do
    company <- readFile "company.txt"
    let companyTree = read company :: Tree Employee
    let guestList = maxFun companyTree
    putStrLn $ show guestList


-- stringifyGL :: GuestList -> String
-- stringifyGL (GL emps fun) = 
--     "Total Fun: " ++ show fun ++ "\n"
--     ++ unlines (map (\(Emp n _) -> n) emps)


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

instance Semigroup GuestList where
    (<>) (GL e1 f1) (GL e2 f2) = GL (e1 ++ e2) (f1 + f2)


instance Monoid GuestList where
    mempty = GL [] 0


instance Show GuestList where
    show (GL emps fun) = 
        "Total Fun: " ++ show fun ++ "\n"
        ++ unlines (map (\(Emp n _) -> n) emps)


moreFun :: GuestList -> GuestList -> GuestList
moreFun a b = if (compare a b) == LT then b else a


treeFold :: Monoid b => (a -> [b] -> b) -> [b] -> Tree a -> b
treeFold bind acc (Node boss subF) =
    bind boss $ map (treeFold bind acc) subF


nextLevel :: Employee -> [(GuestList, GuestList)] -> (GuestList, GuestList)
nextLevel boss gls = (
    -- With boss, without sub-bosses
    glCons boss $ foldr (<>) mempty $ map snd gls
    -- Without boss, with sub-bosses
    , foldr (<>) mempty $ map fst gls
    )


maxFun :: Tree Employee -> GuestList
maxFun = (uncurry moreFun) . (treeFold nextLevel [])
