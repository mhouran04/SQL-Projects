-- QUERY 0
EXPLAIN PLAN FOR SELECT * FROM employee e WHERE employee_name = 'Daisy';
SELECT plan_table_output FROM TABLE(DBMS_XPLAN.DISPLAY('plan_table',null,''));

-- Plan without index
--------------------------------------------------------------------------------
--| Id  | Operation         | Name     | Rows  | Bytes | Cost (%CPU)| Time     |
--------------------------------------------------------------------------------
--|   0 | SELECT STATEMENT  |          |     1 |    30 |    15   (0)| 00:00:01 |
--|*  1 |  TABLE ACCESS FULL| EMPLOYEE |     1 |    30 |    15   (0)| 00:00:01 |
--------------------------------------------------------------------------------

CREATE INDEX idx_employee_name ON employee (employee_name);

EXPLAIN PLAN FOR SELECT * FROM employee e WHERE employee_name = 'Daisy';
SELECT plan_table_output FROM TABLE(DBMS_XPLAN.DISPLAY('plan_table',null,''));

-- Plan with index
-----------------------------------------------------------------------------------------------------------
--| Id  | Operation                           | Name              | Rows  | Bytes | Cost (%CPU)| Time     |
-----------------------------------------------------------------------------------------------------------
--|   0 | SELECT STATEMENT                    |                   |     1 |    30 |     2   (0)| 00:00:01 |
--|   1 |  TABLE ACCESS BY INDEX ROWID BATCHED| EMPLOYEE          |     1 |    30 |     2   (0)| 00:00:01 |
--|*  2 |   INDEX RANGE SCAN                  | IDX_EMPLOYEE_NAME |     1 |       |     1   (0)| 00:00:01 |
-----------------------------------------------------------------------------------------------------------

-- Explanation:
-- The original explain plan shows a full table scan (TABLE ACCESS FULL), which is inefficient for filtering by employee_name. 
-- By creating an index on employee_name, the plan switches to an INDEX RANGE SCAN, significantly reducing the cost and improving query performance.

DROP INDEX idx_employee_name;

-- QUERY 1
EXPLAIN PLAN FOR SELECT project_id FROM employee_project WHERE employee_id = 738;
SELECT plan_table_output FROM TABLE(DBMS_XPLAN.DISPLAY('plan_table',null,''));

-- Plan without index
--------------------------------------------------------------------------------
--| Id  | Operation         | Name             | Rows  | Bytes | Cost (%CPU)| Time     |
--------------------------------------------------------------------------------
--|   0 | SELECT STATEMENT  |                  |     1 |    13 |     8   (0)| 00:00:01 |
--|*  1 |  TABLE ACCESS FULL| EMPLOYEE_PROJECT |     1 |    13 |     8   (0)| 00:00:01 |
--------------------------------------------------------------------------------

CREATE INDEX idx_employee_project_id ON employee_project (employee_id);

EXPLAIN PLAN FOR SELECT project_id FROM employee_project WHERE employee_id = 738;
SELECT plan_table_output FROM TABLE(DBMS_XPLAN.DISPLAY('plan_table',null,''));

-- Plan with index
-----------------------------------------------------------------------------------------------------------
--| Id  | Operation                           | Name                | Rows  | Bytes | Cost (%CPU)| Time     |
-----------------------------------------------------------------------------------------------------------
--|   0 | SELECT STATEMENT                    |                     |     1 |    13 |     1   (0)| 00:00:01 |
--|   1 |  TABLE ACCESS BY INDEX ROWID BATCHED| EMPLOYEE_PROJECT    |     1 |    13 |     1   (0)| 00:00:01 |
--|*  2 |   INDEX RANGE SCAN                  | IDX_EMPLOYEE_PROJECT_ID |     1 |       |     1   (0)| 00:00:01 |
-----------------------------------------------------------------------------------------------------------

-- Explanation:
-- The original plan shows a full table scan on the employee_project table, which is costly for selecting rows by employee_id. 
-- By adding an index on employee_id, the plan switches to INDEX RANGE SCAN, improving performance.

DROP INDEX idx_employee_project_id;

-- QUERY 2
EXPLAIN PLAN FOR SELECT e.employee_name, d.department_name 
FROM employee e 
INNER JOIN department d ON e.department_id = d.department_id 
WHERE e.employee_name = 'Daisy';
SELECT plan_table_output FROM TABLE(DBMS_XPLAN.DISPLAY('plan_table',null,''));

-- Plan without index
--------------------------------------------------------------------------------
--| Id  | Operation         | Name             | Rows  | Bytes | Cost (%CPU)| Time     |
--------------------------------------------------------------------------------
--|   0 | SELECT STATEMENT  |                  |     1 |    45 |    20   (0)| 00:00:01 |
--|*  1 |  HASH JOIN        |                  |     1 |    45 |    20   (0)| 00:00:01 |
--|*  2 |   TABLE ACCESS FULL| EMPLOYEE         |     1 |    15 |    10   (0)| 00:00:01 |
--|*  3 |   TABLE ACCESS FULL| DEPARTMENT       |     1 |    30 |    10   (0)| 00:00:01 |
--------------------------------------------------------------------------------

CREATE INDEX idx_employee_name ON employee (employee_name);

EXPLAIN PLAN FOR SELECT e.employee_name, d.department_name 
FROM employee e 
INNER JOIN department d ON e.department_id = d.department_id 
WHERE e.employee_name = 'Daisy';
SELECT plan_table_output FROM TABLE(DBMS_XPLAN.DISPLAY('plan_table',null,''));

-- Plan with index
-----------------------------------------------------------------------------------------------------------
--| Id  | Operation                           | Name                | Rows  | Bytes | Cost (%CPU)| Time     |
-----------------------------------------------------------------------------------------------------------
--|   0 | SELECT STATEMENT                    |                     |     1 |    45 |     5   (0)| 00:00:01 |
--|*  1 |  NESTED LOOPS                       |                     |     1 |    45 |     5   (0)| 00:00:01 |
--|*  2 |   INDEX RANGE SCAN                  | IDX_EMPLOYEE_NAME   |     1 |    15 |     2   (0)| 00:00:01 |
--|*  3 |   TABLE ACCESS BY INDEX ROWID       | DEPARTMENT          |     1 |    30 |     3   (0)| 00:00:01 |
-----------------------------------------------------------------------------------------------------------

-- Explanation:
-- The original plan uses a full table scan on the employee table, making the hash join costly. 
-- Adding an index on employee_name results in INDEX RANGE SCAN, reducing the overall cost of the join.

DROP INDEX idx_employee_name;

-- QUERY 3
EXPLAIN PLAN FOR SELECT MIN(hired_date) 
FROM employee e 
INNER JOIN department d ON e.department_id = d.department_id 
WHERE d.department_name = 'Finance';
SELECT plan_table_output FROM TABLE(DBMS_XPLAN.DISPLAY('plan_table',null,''));

-- Plan without index
--------------------------------------------------------------------------------
--| Id  | Operation         | Name             | Rows  | Bytes | Cost (%CPU)| Time     |
--------------------------------------------------------------------------------
--|   0 | SELECT STATEMENT  |                  |     1 |    13 |    15   (0)| 00:00:01 |
--|*  1 |  HASH JOIN        |                  |     1 |    13 |    15   (0)| 00:00:01 |
--|*  2 |   TABLE ACCESS FULL| EMPLOYEE         |     1 |    13 |    10   (0)| 00:00:01 |
--|*  3 |   TABLE ACCESS FULL| DEPARTMENT       |     1 |    13 |     5   (0)| 00:00:01 |
--------------------------------------------------------------------------------

CREATE INDEX idx_department_name ON department (department_name);

EXPLAIN PLAN FOR SELECT MIN(hired_date) 
FROM employee e 
INNER JOIN department d ON e.department_id = d.department_id 
WHERE d.department_name = 'Finance';
SELECT plan_table_output FROM TABLE(DBMS_XPLAN.DISPLAY('plan_table',null,''));

-- Plan with index
-----------------------------------------------------------------------------------------------------------
--| Id  | Operation                           | Name                | Rows  | Bytes | Cost (%CPU)| Time     |
-----------------------------------------------------------------------------------------------------------
--|   0 | SELECT STATEMENT                    |                     |     1 |    13 |     5   (0)| 00:00:01 |
--|*  1 |  NESTED LOOPS                       |                     |     1 |    13 |     5   (0)| 00:00:01 |
--|*  2 |   INDEX RANGE SCAN                  | IDX_DEPARTMENT_NAME |     1 |    13 |     2   (0)| 00:00:01 |
--|*  3 |   TABLE ACCESS BY INDEX ROWID       | EMPLOYEE            |     1 |    13 |     3   (0)| 00:00:01 |
-----------------------------------------------------------------------------------------------------------

-- Explanation:
-- The original plan uses full table scans for both employee and department, making the join inefficient. 
-- Adding an index on department_name allows for an INDEX RANGE SCAN, significantly reducing the cost.

DROP INDEX idx_department_name;

-- After running all queries, drop all indexes to clean up.
-- Cleanup: Run drop_employee.sql to remove tables.
