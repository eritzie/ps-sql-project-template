# T-SQL Coding Standards

## Formatting

- UPPER CASE for all T-SQL keywords: `SELECT`, `FROM`, `WHERE`, `JOIN`, `ON`, `AS`, `WITH`, `BEGIN`, `END`
- lower_snake_case or PascalCase for identifiers — be consistent within the project
- 4-space indentation inside `BEGIN`/`END` blocks
- One clause per line:

```sql
SELECT
    c.CustomerID,
    c.Name,
    o.OrderDate
FROM dbo.Customers AS c
INNER JOIN dbo.Orders AS o ON o.CustomerID = c.CustomerID
WHERE c.IsActive = 1
ORDER BY o.OrderDate DESC;
```

## Naming

- Always qualify with schema: `dbo.TableName` — never bare `TableName`
- Stored procs: `usp_VerbNoun` (e.g. `usp_GetCustomerOrders`)
- Views: `vw_Name`
- Scalar functions: `fn_Name`
- Table-valued functions: `tvf_Name`
- No Hungarian notation in column names (`intAmount` → `Amount`)

## Safety

- **No `SELECT *`** — always list columns explicitly
- **No unfiltered DML** — every `UPDATE`/`DELETE` needs a `WHERE` clause; comment if intentionally full-table
- `SET NOCOUNT ON` at the top of all stored procedures
- Wrap multi-statement DML in explicit transactions:

```sql
BEGIN TRANSACTION;
BEGIN TRY
    UPDATE dbo.Orders SET Status = 'Shipped' WHERE OrderID = @OrderID;
    INSERT INTO dbo.AuditLog (Action, OrderID) VALUES ('Shipped', @OrderID);
    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    ROLLBACK TRANSACTION;
    THROW;
END CATCH;
```

## Performance

- Avoid scalar UDFs in `WHERE` clauses and `JOIN` conditions (prevent parallelism)
- Use `EXISTS` instead of `COUNT(*)` for existence checks
- Comment non-obvious query plans or index hints
- Test complex queries with `SET STATISTICS IO, TIME ON` before committing

## SSDT / Deployment

- All objects defined in `.sql` files under schema-named folders (`dbo/Tables/`, `dbo/StoredProcedures/`)
- Pre-deployment scripts: `Script.PreDeployment.sql`
- Post-deployment scripts: `Script.PostDeployment.sql`
- Reference/seed data via idempotent `MERGE` or `IF NOT EXISTS INSERT` in post-deployment
- Never put environment-specific connection strings in source-controlled files
