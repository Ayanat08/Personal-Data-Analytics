--  БӨЛІМДЕР КЕСТЕСІ
CREATE TABLE departments (
    dept_id SERIAL PRIMARY KEY,              -- Автоматты түрде өсетін бірегей ID
    dept_name VARCHAR(100) NOT NULL UNIQUE   -- Бөлім атауы (бос болмауы және қайталанбауы тиіс)
);

--  ҚЫЗМЕТКЕРЛЕР КЕСТЕСІ
CREATE TABLE employees (
    emp_id SERIAL PRIMARY KEY,               -- Қызметкердің бірегей ID-і
    full_name VARCHAR(150) NOT NULL,         -- Аты-жөні
    dept_id INT,                             -- Бөлім ID-і (Сыртқы кілт)
    grade VARCHAR(50) NOT NULL,              -- Грейд (Junior, Middle, Senior, Lead)
    tech_stack VARCHAR(100) NOT NULL,        -- Технологиялық стек
    salary INT NOT NULL,                     -- Жалақысы
    hire_date DATE NOT NULL,                 -- Жұмысқа алынған күні
    status VARCHAR(20) DEFAULT 'Active',     -- Күйі (Active немесе Resigned)
    resign_date DATE,                        -- Жұмыстан шыққан күні (шықпаса NULL болады)

    -- Бөлімдер кестесімен байланыс орнату
    CONSTRAINT fk_employee_department
        FOREIGN KEY (dept_id)
        REFERENCES departments(dept_id)
        ON DELETE SET NULL
);


CREATE TABLE vacancies (
    vacancy_id SERIAL PRIMARY KEY,           -- Вакансияның бірегей ID-і
    title VARCHAR(150) NOT NULL,             -- Лауазым атауы
    dept_id INT,                             -- Бөлім ID-і (Сыртқы кілт)
    created_date DATE NOT NULL,              -- Вакансия ашылған күн
    closed_date DATE,                        -- Вакансия жабылған күн (әлі ашық болса NULL)

    -- Бөлімдер кестесімен байланыс орнату
    CONSTRAINT fk_vacancy_department
        FOREIGN KEY (dept_id)
        REFERENCES departments(dept_id)
        ON DELETE SET NULL
);