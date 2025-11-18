
CREATE TABLE employees (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100),
    position VARCHAR(100),
    salary NUMERIC(15,2)
);


CREATE TABLE employees_log (
    log_id SERIAL PRIMARY KEY,
    employee_id INT,
    operation VARCHAR(10),
    old_data JSONB,
    new_data JSONB,
    change_time TIMESTAMP DEFAULT NOW()
);

-- VIẾT FUNCTION TRIGGER
CREATE OR REPLACE FUNCTION fn_log_employee_changes()
RETURNS TRIGGER AS $$
BEGIN
    -- INSERT
    IF TG_OP = 'INSERT' THEN
        INSERT INTO employees_log(employee_id, operation, old_data, new_data)
        VALUES (NEW.id, 'INSERT', NULL, to_jsonb(NEW));
        RETURN NEW;
    END IF;

    -- UPDATE
    IF TG_OP = 'UPDATE' THEN
        INSERT INTO employees_log(employee_id, operation, old_data, new_data)
        VALUES (NEW.id, 'UPDATE', to_jsonb(OLD), to_jsonb(NEW));
        RETURN NEW;
    END IF;

    -- DELETE
    IF TG_OP = 'DELETE' THEN
        INSERT INTO employees_log(employee_id, operation, old_data, new_data)
        VALUES (OLD.id, 'DELETE', to_jsonb(OLD), NULL);
        RETURN OLD;
    END IF;

    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

-- TẠO TRIGGER GẮN VỚI employees

CREATE TRIGGER trg_log_employee_changes
AFTER INSERT OR UPDATE OR DELETE ON employees
FOR EACH ROW
EXECUTE FUNCTION fn_log_employee_changes();

-- INSERT dữ liệu
INSERT INTO employees(name, position, salary)
VALUES ('Nguyen Van A', 'Dev', 1000);

INSERT INTO employees(name, position, salary)
VALUES ('Tran Thi B', 'Tester', 800);

-- UPDATE dữ liệu
UPDATE employees
SET salary = 1500
WHERE id = 1;

UPDATE employees
SET position = 'Senior Tester'
WHERE id = 2;

-- DELETE dữ liệu
DELETE FROM employees
WHERE id = 1;

SELECT * FROM employees_log ORDER BY log_id;
