-- Query 1: Find Employees Who Aren't Assigned to Any Projects
SELECT e.employee_name
FROM employee e
LEFT JOIN employee_project ep ON e.employee_id = ep.employee_id
WHERE ep.employee_id IS NULL;

-- Query 2: Find Employees Who Have Worked on Multiple Projects
SELECT e.employee_name
FROM employee e
JOIN employee_project ep ON e.employee_id = ep.employee_id
GROUP BY e.employee_name
HAVING COUNT(ep.project_id) > 1;

-- Query 3: Find Employees in HR Hired Before 2023
SELECT e.employee_name, e.hired_date
FROM employee e
JOIN department d ON e.department_id = d.department_id
WHERE d.department_name = 'HR'
AND e.hired_date < TO_DATE('2023-01-01', 'YYYY-MM-DD');

-- Query 4: Count Projects For Every Department
SELECT d.department_name, COUNT(DISTINCT ep.project_id) AS project_count
FROM department d
LEFT JOIN employee e ON d.department_id = e.department_id
LEFT JOIN employee_project ep ON e.employee_id = ep.employee_id
GROUP BY d.department_name
ORDER BY project_count DESC, d.department_name;

-- Query 5: Count Managers on Each Project
SELECT p.project_name, COUNT(DISTINCT e.employee_id) AS manager_count
FROM project p
LEFT JOIN employee_project ep ON p.project_id = ep.project_id
LEFT JOIN employee e ON ep.employee_id = e.employee_id
WHERE e.manager_employee_id IS NOT NULL
GROUP BY p.project_name;

-- Query 6: List all potential teams with UNION ALL
SELECT it.employee_name AS it_employee_name, 
       finance.employee_name AS finance_employee_name, 
       hr.employee_name AS hr_employee_name
FROM employee it
JOIN department it_dep ON it.department_id = it_dep.department_id
JOIN employee finance ON finance.department_id = 2 -- Finance department
JOIN employee hr ON hr.department_id = 1 -- HR department
WHERE it.department_id = 3 -- IT department
UNION ALL
-- Query 6B: Including Daisy in the teams using UNION
SELECT it.employee_name AS it_employee_name, 
       finance.employee_name AS finance_employee_name, 
       'Daisy' AS hr_employee_name
FROM employee it
JOIN department it_dep ON it.department_id = it_dep.department_id
JOIN employee finance ON finance.department_id = 2 -- Finance department
WHERE finance.employee_name <> 'Daisy'
AND it.department_id = 3; -- IT department

COMMIT;

-- Drop tables when necessary
-- DROP TABLE employee_project;
-- DROP TABLE employee;
-- DROP TABLE project;
-- DROP TABLE department;
