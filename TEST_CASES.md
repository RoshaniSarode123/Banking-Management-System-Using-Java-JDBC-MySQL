# Test cases

Run these from the menu after importing `database.sql`. Account numbers below are examples. The program generates a new account number each time you open an account. Use the numbers it prints.

## Required scenario

| # | Steps | Expected result |
|---|---|---|
| 1 | Register Riya Sharma (`riya.sharma@example.com`, `9876543210`) and Arjun Mehta (`arjun.mehta@example.com`, `9123456780`) | Two customer ids are printed. Both appear in View All Customers |
| 2 | Create a savings account for each customer. Open Riya with 10000 and Arjun with 2000 | Two account numbers are printed. Each history starts with one `DEPOSIT` for the opening amount |
| 3 | Deposit 5000 into Riya's account | Balance becomes 15000.00. A second `DEPOSIT` row is stored |
| 4 | Transfer 4000 from Riya's account to Arjun's account | Transfer successful. Riya 11000.00, Arjun 6000.00 |
| 5 | Check both balances | Same figures as step 4 |
| 6 | Withdraw 20000 from Riya's account | `Transaction rejected: Insufficient balance. Available: 11000.00, Requested: 20000.00` |
| 7 | Check Riya's balance and history | Balance is still 11000.00. No `WITHDRAWAL` row was inserted |
| 8 | Transfer 50000 from Riya to Arjun | Rejected. Riya stays 11000.00 and Arjun stays 6000.00. No transfer rows are inserted |
| 9 | View transaction history and generate the statement for Riya's account | Three rows: opening deposit 10000, deposit 5000, transfer out 4000. Statement file is written under `statements/` |

## More checks

| Case | Input | Expected result |
|---|---|---|
| Duplicate email | Register again with `riya.sharma@example.com` | `Email address is already registered.` |
| Invalid mobile | Mobile `12345` | `Enter a valid 10-digit mobile number starting with 6, 7, 8, or 9.` |
| Zero opening amount | Initial deposit `0` | `Amount must be greater than zero.` No account row is created |
| Unknown account | Deposit to account `999` | `No account found with number: 999` |
| Same-account transfer | From and to are the same number | `Transfer to the same account is not allowed.` Balance unchanged |
| Inactive account | Set `status = 'INACTIVE'` in MySQL, then deposit | `Account <number> is inactive. Transactions are not allowed.` |
| Invalid menu | Choice `99` or `abc` | `Invalid choice. Please enter a number between 1 and 15.` |
| Type filter | History type `DEPOSIT` | Only deposit rows are listed |
| Bank report | Menu 14 after the required scenario | Customers 2, active accounts 2, total balance 17000.00 |

## Why a failed transfer cannot change one account only

`TransactionService.transfer` turns auto-commit off, locks both rows, updates both balances, and inserts both transaction rows. `commit` runs only after all four writes succeed. Any failure calls `rollback`, so MySQL discards the balance updates and the transaction rows together.
