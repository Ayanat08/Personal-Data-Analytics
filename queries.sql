-- 1. Жалақысы 1 500 000 теңгеден жоғары белсенді қызметкерлерді табу
SELECT * FROM employees WHERE salary > 1500000 AND status = 'Active';

-- 2. Python/Django стегінде жұмыс істейтін Senior мамандарды таңдау
SELECT * FROM employees WHERE tech_stack = 'Python/Django' AND grade = 'Senior';

-- 3. Жұмыстан шығып кеткен қызметкерлердің тізімі
SELECT full_name, resign_date FROM employees WHERE status = 'Resigned';

-- 4. 2025 жылдан кейін жұмысқа қабылданғандар
SELECT full_name, hire_date FROM employees WHERE hire_date >= '2025-01-01';

-- 5. Аты 'John' деп басталатын қызметкерлерді іздеу
SELECT full_name, salary FROM employees WHERE full_name LIKE 'John%';

-- 6. Орташа жалақысы 1 200 000-нан асатын грейдтерді анықтау
SELECT grade, AVG(salary) as avg_sal FROM employees GROUP BY grade HAVING AVG(salary) > 1200000;

-- 7. Қызметкерлер саны 100-ден асатын технологиялық стектер
SELECT tech_stack, COUNT(*) as emp_count FROM employees GROUP BY tech_stack HAVING COUNT(*) > 100;

-- 8. Жұмыстан шыққандар саны 20-дан асатын бөлімдер (тек ID бойынша)
SELECT dept_id, COUNT(*) FROM employees WHERE status = 'Resigned' GROUP BY dept_id HAVING COUNT(*) > 20;

-- 9. Ең төменгі жалақысы 400 000-нан асатын стектер
SELECT tech_stack, MIN(salary) FROM employees GROUP BY tech_stack HAVING MIN(salary) > 400000;

-- 10. Максималды жалақысы 2 400 000-нан асатын грейдтер
SELECT grade, MAX(salary) FROM employees GROUP BY grade HAVING MAX(salary) > 2400000;

-- 11. Қызметкердің аты және оның бөлім атауы
SELECT e.full_name, d.dept_name FROM employees e JOIN departments d ON e.dept_id = d.dept_id;

-- 12. Бөлімдер бойынша орташа жалақы
SELECT d.dept_name, AVG(e.salary) FROM employees e JOIN departments d ON e.dept_id = d.dept_id GROUP BY d.dept_name;

-- 13. Вакансиялардың қай бөлімдерге тиесілі екенін көру
SELECT v.title, d.dept_name FROM vacancies v JOIN departments d ON v.dept_id = d.dept_id;

-- 14. Әлі жабылмаған бос орындар және олардың бөлімі
SELECT v.title, d.dept_name FROM vacancies v JOIN departments d ON v.dept_id = d.dept_id WHERE v.closed_date IS NULL;

-- 15. Бөлімдер бойынша жұмыстан шыққандардың нақты саны
SELECT d.dept_name, COUNT(e.emp_id) FROM departments d LEFT JOIN employees e ON d.dept_id = e.dept_id AND e.status = 'Resigned' GROUP BY d.dept_name;

-- 16. Frontend бөліміндегі Senior мамандардың тізімі
SELECT e.full_name, e.salary FROM employees e JOIN departments d ON e.dept_id = d.dept_id WHERE d.dept_name = 'Frontend' AND e.grade = 'Senior';

-- 17. Әр бөлімдегі ең жоғары жалақы
SELECT d.dept_name, MAX(e.salary) FROM employees e JOIN departments d ON e.dept_id = d.dept_id GROUP BY d.dept_name;

-- 18. Вакансия саны 25-тен асатын бөлімдер атауы
SELECT d.dept_name, COUNT(v.vacancy_id) FROM departments d JOIN vacancies v ON d.dept_id = v.dept_id GROUP BY d.dept_name HAVING COUNT(v.vacancy_id) > 25;

-- 19. Белсенді қызметкері жоқ немесе аз бөлімдерді тексеру (LEFT JOIN мысалы)
SELECT d.dept_name, COUNT(e.emp_id) FROM departments d LEFT JOIN employees e ON d.dept_id = e.dept_id WHERE e.status = 'Active' GROUP BY d.dept_name;

-- 20. Бос орындары ең жылдам жабылған бөлімді анықтау үшін біріктіру
SELECT d.dept_name, AVG(v.closed_date - v.created_date) as open_days FROM vacancies v JOIN departments d ON v.dept_id = d.dept_id WHERE v.closed_date IS NOT NULL GROUP BY d.dept_name;

-- 21. Әр қызметкердің өз бөліміндегі орташа жалақымен салыстырмалы айырмашылығы
SELECT full_name, dept_id, salary, AVG(salary) OVER(PARTITION BY dept_id) as dept_avg FROM employees;

-- 22. Әр бөлім ішінде жалақы бойынша қызметкерлерді ранжирлеу (DENSE_RANK)
SELECT full_name, dept_id, salary, DENSE_RANK() OVER(PARTITION BY dept_id ORDER BY salary DESC) as rank_in_dept;

-- 23. Әр стек бойынша жалпы жалақы қорының кумулятивті қосындысы (Running Total)
SELECT tech_stack, full_name, salary, SUM(salary) OVER(PARTITION BY tech_stack ORDER BY hire_date) as running_total;

-- 24. Бөлім бойынша ең бірінші жұмысқа кірген адамды анықтау
SELECT full_name, dept_id, hire_date, FIRST_VALUE(full_name) OVER(PARTITION BY dept_id ORDER BY hire_date) as first_emp_in_dept FROM employees;

-- 25. Әр грейдтегі қызметкерлер санын жалпы баған ретінде қоса көрсету
SELECT full_name, grade, COUNT(*) OVER(PARTITION BY grade) as total_grade_count FROM employees;

-- 26. Компаниядағы жалпы орташа жалақыдан жоғары алатын қызметкерлер (Subquery)
SELECT full_name, salary FROM employees WHERE salary > (SELECT AVG(salary) FROM employees);

-- 27. Ең көп бос жұмыс орнын ашқан бөлімнен шыққан қызметкерлер (Subquery)
SELECT full_name FROM employees WHERE dept_id = (SELECT dept_id FROM vacancies GROUP BY dept_id ORDER BY COUNT(*) DESC LIMIT 1);

-- 28. CTE арқылы әр бөлімнің жалақы қорын есептеп, кейін орташа мәнін табу
WITH DeptSalary AS (
    SELECT dept_id, SUM(salary) as total_sal FROM employees GROUP BY dept_id
)
SELECT AVG(total_sal) as avg_department_budget FROM DeptSalary;

-- 29. CTE арқылы жұмыстан шығу көрсеткіші ең жоғары стектерді табу
WITH ResignRate AS (
    SELECT tech_stack,
           COUNT(CASE WHEN status = 'Resigned' THEN 1 END)::float / COUNT(*) * 100 as rate
    FROM employees GROUP BY tech_stack
)
SELECT * FROM ResignRate WHERE rate > 15;

-- 30. CTE арқылы вакансиялардың орташа жабылу уақытын есептеу
WITH VacTime AS (
    SELECT vacancy_id, (closed_date - created_date) as days_open FROM vacancies WHERE closed_date IS NOT NULL
)
SELECT AVG(days_open) as avg_days_to_close FROM VacTime;