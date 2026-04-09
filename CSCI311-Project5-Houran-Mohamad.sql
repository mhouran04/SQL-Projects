-- Task 1: Create person and deleted_person tables and a delete trigger. Q1 Answer: While creating the delete trigger, I initially faced an issue where the trigger was not correctly inserting the deleted records into the deleted_person table. The problem stemmed from referencing the :OLD values improperly or not using the correct context for the trigger. To resolve this, I ensured that I was using the :OLD qualifier correctly within the trigger body to capture the values of the record being deleted. 
BEGIN
    -- Drop existing objects if they exist
    BEGIN
        EXECUTE IMMEDIATE 'DROP TRIGGER trg_delete_person';
    EXCEPTION
        WHEN OTHERS THEN NULL;  -- Ignore errors if the trigger does not exist
    END;

    BEGIN
        EXECUTE IMMEDIATE 'DROP TABLE deleted_person CASCADE CONSTRAINTS';
    EXCEPTION
        WHEN OTHERS THEN NULL;  -- Ignore errors if the table does not exist
    END;

    BEGIN
        EXECUTE IMMEDIATE 'DROP TABLE person CASCADE CONSTRAINTS';
    EXCEPTION
        WHEN OTHERS THEN NULL;  -- Ignore errors if the table does not exist
    END;

    -- Create person table
    EXECUTE IMMEDIATE 'CREATE TABLE person (id INT PRIMARY KEY, name VARCHAR2(20))';

    -- Create deleted_person table
    EXECUTE IMMEDIATE 'CREATE TABLE deleted_person (id INT, name VARCHAR2(20), deleted_date TIMESTAMP)';

    -- Create delete trigger
    EXECUTE IMMEDIATE 'CREATE OR REPLACE TRIGGER trg_delete_person
    BEFORE DELETE ON person
    FOR EACH ROW
    BEGIN
        INSERT INTO deleted_person (id, name, deleted_date)
        VALUES (:OLD.id, :OLD.name, SYSTIMESTAMP);
    END trg_delete_person;';
END;
/

-- Task 2: Create department and employee tables and a procedure. Q2 Answer: The department_id should be an IN parameter because it is used to specify which department's employees should be deleted, and we need to provide this value when calling the procedure. The deleted_count should be an OUT parameter because it is used to return the number of records that were deleted by the procedure.
BEGIN
    -- Drop existing objects if they exist
    BEGIN
        EXECUTE IMMEDIATE 'DROP TRIGGER trg_delete_department';
    EXCEPTION
        WHEN OTHERS THEN NULL;  -- Ignore errors if the trigger does not exist
    END;

    BEGIN
        EXECUTE IMMEDIATE 'DROP TABLE employee CASCADE CONSTRAINTS';
    EXCEPTION
        WHEN OTHERS THEN NULL;  -- Ignore errors if the table does not exist
    END;

    BEGIN
        EXECUTE IMMEDIATE 'DROP TABLE department CASCADE CONSTRAINTS';
    EXCEPTION
        WHEN OTHERS THEN NULL;  -- Ignore errors if the table does not exist
    END;

    -- Create department table with primary key
    EXECUTE IMMEDIATE 'CREATE TABLE department (id INT PRIMARY KEY, name VARCHAR2(20))';

    -- Create employee table
    EXECUTE IMMEDIATE 'CREATE TABLE employee (id INT, name VARCHAR2(20), department_id INT,
    FOREIGN KEY (department_id) REFERENCES department(id))';

    -- Create procedure to delete employees by department_id
    EXECUTE IMMEDIATE 'CREATE OR REPLACE PROCEDURE delete_employees_by_dept(
        p_department_id IN INT,
        p_deleted_count OUT INT
    ) AS
    BEGIN
        DELETE FROM employee WHERE department_id = p_department_id;
        p_deleted_count := SQL%ROWCOUNT; -- Get number of deleted records
    END delete_employees_by_dept;';
END;
/

-- Task 3: Create delete trigger for department. Q3 Answer: This should be a BEFORE trigger. The purpose of the trigger is to delete all employees associated with a department before the department itself is deleted. Using a BEFORE trigger ensures that the dependent records (employees) are removed first, preventing any foreign key constraint violations that would occur if the department was deleted first.
BEGIN
    -- Drop existing trigger if it exists
    BEGIN
        EXECUTE IMMEDIATE 'DROP TRIGGER trg_delete_department';
    EXCEPTION
        WHEN OTHERS THEN NULL;  -- Ignore errors if the trigger does not exist
    END;

    -- Create delete trigger for department
    EXECUTE IMMEDIATE 'CREATE OR REPLACE TRIGGER trg_delete_department
    BEFORE DELETE ON department
    FOR EACH ROW
    DECLARE
        v_deleted_count INT;
    BEGIN
        -- Call procedure to delete employees before department deletion
        delete_employees_by_dept(:OLD.id, v_deleted_count);
    END trg_delete_department;';
END;
/
