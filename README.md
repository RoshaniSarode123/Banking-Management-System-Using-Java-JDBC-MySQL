# Banking-Management-System-Using-Java-JDBC-MySQL
The **Banking Management System** is a console-based Java project using Core Java, JDBC, and MySQL. It allows users to register customers, create bank accounts, deposit, withdraw, transfer money, check balances, and view transaction history while maintaining secure and consistent database records.
Console application for customer accounts, deposits, withdrawals, and transfers. Data is stored in MySQL. Money movement uses JDBC transactions so a transfer is saved completely or not at all.

## Architecture

```text
Main
  |-- BankingService          customers, accounts, statements, reports
  |     |-- CustomerDAO
  |     |-- AccountDAO
  |     `-- TransactionDAO
  `-- TransactionService      deposit, withdraw, transfer, balance
        |-- AccountDAO
        `-- TransactionDAO
              |
              `-- DBConnection --> MySQL banking_db
```

| Concept | Where it is used |
|---|---|
| Encapsulation | Private fields and getters/setters on `Customer`, `Account`, `Transaction` |
| Abstraction | `Account` is an abstract class |
| Inheritance | `SavingsAccount` extends `Account` |
| Polymorphism | A `SavingsAccount` is used through an `Account` reference. `deposit`, `withdraw`, and `getProductName` run the savings implementation |
| Interface | `BankOperations`, implemented by `TransactionService` |
| Collections | `ArrayList` for query results, `HashMap` for the bank report and statement totals |
| Custom exceptions | `InsufficientBalanceException`, `AccountNotFoundException`, `InactiveAccountException`, `ValidationException` |
| File handling | `logs/banking.log` and `statements/account_<number>_statement.txt` |
| JDBC | `PreparedStatement` and `ResultSet` for every query |
| SQL JOIN | Account screens load `accounts` joined to `customers` |
| Transactions | `setAutoCommit(false)`, then `commit` or `rollback` |

A transfer locks the two account rows in account-number order, checks that both are active and the source has enough money, updates both balances, and inserts `TRANSFER_OUT` and `TRANSFER_IN`. If any step fails, `rollback` undoes the whole transfer.

## Database

1. Install MySQL 8 and start the server.
2. Run `database.sql` in MySQL Workbench or with the `mysql` client.
3. Open `db.properties` and set your MySQL user and password. The file is set to `root` / `root` by default.

Tables:

- `customers` — one row per customer. `email` is unique.
- `accounts` — savings accounts. `customer_id` references `customers`.
- `transactions` — one row per deposit, withdrawal, or transfer leg. `account_number` references `accounts`.

Relationship: one customer has many accounts, and one account has many transactions.

## Run

Requirements: JDK 11 or newer, Maven, MySQL 8.

From this folder:

```text
mvn clean package
java -jar target\banking-management-system-1.0.0.jar
```

On Windows you can double-click `run.bat` after the Maven package command has succeeded. The program must be started from this folder so it can read `db.properties`.

## Menu

Registration, customer search and update, savings-account opening, deposit, withdrawal, transfer, balance, history (with a type filter), account statement, and bank totals. Choice 15 closes the program. Any other choice prints an invalid-choice message.

## Validation

- Duplicate email addresses are rejected.
- Mobile numbers must be 10 digits and start with 6, 7, 8, or 9.
- Deposit, withdrawal, transfer, and opening amounts must be greater than zero.
- Unknown account numbers are rejected.
- A withdrawal or transfer larger than the balance is rejected and does not change either balance.
- A transfer to the same account is rejected.
- Deposit, withdrawal, and transfer are rejected when an account is `INACTIVE`.

## Sample output

See `SAMPLE_CONSOLE_OUTPUT.txt` for a full walk-through of the required test scenario, including the rejected withdrawal and the rejected transfer.

