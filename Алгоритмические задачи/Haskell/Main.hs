merge :: Ord a => [a] -> [a] -> [a]
merge [] ys = ys
merge xs [] = xs
merge (x:xs) (y:ys)
    | x <= y    = x : merge xs (y:ys)
    | otherwise = y : merge (x:xs) ys

mergeSort :: Ord a => [a] -> [a]
mergeSort [] = []
mergeSort [x] = [x]
mergeSort xs =
    let (left, right) = splitAt (length xs `div` 2) xs
    in merge (mergeSort left) (mergeSort right)

main :: IO ()
main = do
    let values = [8, -2, 5, 8, 0, 3] :: [Int]
        result = mergeSort values
    if result /= [-2, 0, 3, 5, 8, 8] || mergeSort ([] :: [Int]) /= []
        then error "sort failed"
        else print result
