-- 1. Top 5 Accounts by Total Transaction Value
SELECT 
    AccountID,
    SUM(TransactionAmount) AS TotalTransactionValue
FROM 
    `financial transactions`
GROUP BY 
    AccountID
ORDER BY 
    TotalTransactionValue DESC
LIMIT 5;

-- 2. Number of Transactions by Year
SELECT 
    YEAR(STR_TO_DATE(`Timestamp`, '%Y-%m-%d')) AS Year,
    COUNT(*) AS NumberOfTransactions
FROM 
    `financial transactions`
GROUP BY 
    Year
ORDER BY 
    Year;
    
-- 3. Account with the Lowest Final Balance
SELECT 
    AccountID,
    AccountBalance
FROM 
    `financial transactions`
ORDER BY 
    AccountBalance ASC
LIMIT 1;

-- 4. Transactions with Above-Average Amount
SELECT 
    TransactionID,
    AccountID,
    TransactionType,
    TransactionAmount,
    Timestamp
FROM 
    `financial transactions`
WHERE 
    TransactionAmount > (
        SELECT AVG(TransactionAmount) 
        FROM `financial transactions`
    )
ORDER BY 
    TransactionAmount DESC;
    
-- -- 5. Monthly Transaction Count for Each Account
SELECT 
    AccountID,
    YEAR(STR_TO_DATE(`Timestamp`, '%Y-%m-%d')) AS Year,
    MONTH(STR_TO_DATE(`Timestamp`, '%Y-%m-%d')) AS Month,
    COUNT(*) AS TransactionCount
FROM 
    `financial transactions`
GROUP BY 
    AccountID, Year, Month
ORDER BY 
    AccountID, Year, Month;
    
-- 6. Percentage of Each Transaction Type
SELECT 
    TransactionType,
    COUNT(*) AS TransactionCount,
    ROUND(
        (COUNT(*) * 100.0 / (SELECT COUNT(*) FROM `financial transactions`)), 
        2
    ) AS PercentageShare
FROM 
    `financial transactions`
GROUP BY 
    TransactionType
ORDER BY 
    PercentageShare DESC;

-- 7. Accounts with a Consistent Transaction Pattern
SELECT 
    AccountID
FROM 
    `financial transactions`
WHERE 
    TransactionType IN ('deposit', 'withdrawal', 'transfer', 'payment')
GROUP BY 
    AccountID
HAVING 
    COUNT(DISTINCT TransactionType) = 4;
    
    
-- 8. Total Amount of Withdrawals Per Quarter
SELECT 
    YEAR(STR_TO_DATE(`Timestamp`, '%Y-%m-%d')) AS Year,
    QUARTER(STR_TO_DATE(`Timestamp`, '%Y-%m-%d')) AS Quarter,
    SUM(TransactionAmount) AS TotalWithdrawals
FROM 
    `financial transactions`
WHERE 
    TransactionType = 'withdrawal'
GROUP BY 
    Year, Quarter
ORDER BY 
    Year, Quarter;
    
-- 9. Accounts with a Drastic Drop in Balance
WITH BalanceChanges AS (
    SELECT 
        t.AccountID,
        t.TransactionID,
        t.TransactionType,
        t.TransactionAmount,
        t.AccountBalance,
        t.Timestamp,
        LAG(t.AccountBalance) OVER (PARTITION BY t.AccountID ORDER BY STR_TO_DATE(t.Timestamp, '%Y-%m-%d %H:%i:%s')) AS PrevBalance
    FROM 
        `financial transactions` t
)
SELECT 
    AccountID,
    TransactionID,
    TransactionType,
    PrevBalance,
    AccountBalance,
    (PrevBalance - AccountBalance) AS BalanceDrop,
    Timestamp
FROM 
    BalanceChanges
WHERE 
    (PrevBalance - AccountBalance) > 50000
ORDER BY 
    BalanceDrop DESC;
    
-- 10. Ranking of Accounts by Total Deposits
SELECT 
    AccountID,
    SUM(TransactionAmount) AS TotalDeposits,
    RANK() OVER (ORDER BY SUM(TransactionAmount) DESC) AS DepositRank
FROM 
    `financial transactions`
WHERE 
    TransactionType = 'deposit'
GROUP BY 
    AccountID
ORDER BY 
    DepositRank;


