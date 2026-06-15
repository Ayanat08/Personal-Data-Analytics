import datetime
import matplotlib.pyplot as plt
import numpy as np
import pandas as pd
from faker import Faker
import seaborn as sns
from sqlalchemy import create_engine, text


print("1. Деректер базасын тазалау және кестелерді құру...")


engine = create_engine("postgresql://postgres:123456789@127.0.0.1:5433/hr_analytics")



print("\n2. Тесттік деректерді генерациялау басталды...")
fake = Faker()

depts = ["Frontend", "Backend", "Data Science", "DevOps", "QA", "Mobile Dev", "HR", "Product Management"]
df_departments = pd.DataFrame({"dept_name": depts})


df_departments.to_sql("departments", engine, if_exists="append", index=False)

tech_stacks = ["React", "Python/Django", "Java/Spring", "Go", "Flutter", "Manual/Automation", "Kubernetes/AWS"]
grades = ["Junior", "Middle", "Senior", "Lead"]
statuses = ["Active", "Resigned"]

employees_data = []
for i in range(1, 1001):
    hire_date = fake.date_between(start_date="-4y", end_date="-1y")
    status = np.random.choice(statuses, p=[0.8, 0.2])
    resign_date = fake.date_between(start_date=hire_date, end_date="today") if status == "Resigned" else None

    employees_data.append({
        "full_name": fake.name(),
        "dept_id": np.random.randint(1, len(depts) + 1),
        "grade": np.random.choice(grades, p=[0.3, 0.4, 0.2, 0.1]),
        "tech_stack": np.random.choice(tech_stacks),
        "salary": int(np.random.randint(300000, 2500000)),
        "hire_date": hire_date,
        "status": status,
        "resign_date": resign_date
    })

df_employees = pd.DataFrame(employees_data)
df_employees.to_sql("employees", engine, if_exists="append", index=False)

vacancies_data = []
for i in range(1, 201):
    created_date = fake.date_between(start_date="-3y", end_date="today")
    closed_date = created_date + datetime.timedelta(days=int(np.random.randint(10, 90)))

    vacancies_data.append({
        "title": np.random.choice(grades) + " " + np.random.choice(tech_stacks) + " Developer",
        "dept_id": np.random.randint(1, len(depts) + 1),
        "created_date": created_date,
        "closed_date": closed_date if created_date < datetime.date(2026, 5, 1) else None
    })

df_vacancies = pd.DataFrame(vacancies_data)
df_vacancies.to_sql("vacancies", engine, if_exists="append", index=False)
print("-> Деректер кестелерге сәтті жазылды!")



print("\n3. Pandas арқылы деректерді оқу және жиынтық кесте құру...")

df_emp_db = pd.read_sql("SELECT * FROM employees", engine)
df_vac_db = pd.read_sql("SELECT * FROM vacancies", engine)

df_emp_db["hire_date"] = pd.to_datetime(df_emp_db["hire_date"])
df_vac_db["created_date"] = pd.to_datetime(df_vac_db["created_date"])
df_vac_db["closed_date"] = pd.to_datetime(df_vac_db["closed_date"])

df_emp_db["hire_month"] = df_emp_db["hire_date"].dt.to_period("M")
hire_trend = df_emp_db.groupby("hire_month").size().to_frame("hired_count")
hire_trend["rolling_avg"] = hire_trend["hired_count"].rolling(window=3, min_periods=1).mean()

pivot_salary = df_emp_db.pivot_table(values="salary", index="tech_stack", columns="grade", aggfunc="mean").round(0)

print("\n" + "=" * 75)
print("    ГРЕЙД ПЕН СТЕКТЕР БОЙЫНША ОРТАША ЖАЛАҚЫ КЕСТЕСІ (мың теңгемен)")
print("=" * 75)
pd.set_option("display.max_columns", None)
pd.set_option("display.width", 1000)
print((pivot_salary / 1000).round(0).astype(str) + " k")
print("=" * 75)



print("\n4. Графиктерді дайындау...")
plt.style.use("ggplot")
fig, axes = plt.subplots(3, 2, figsize=(16, 18))
fig.suptitle("IT-компанияның HR-analytics есебі", fontsize=20, fontweight="bold")


hire_trend_plot = hire_trend.to_timestamp()
axes[0, 0].plot(hire_trend_plot.index, hire_trend_plot["hired_count"], label="Нақты саны", color="skyblue", marker="o")
axes[0, 0].plot(hire_trend_plot.index, hire_trend_plot["rolling_avg"], label="3-айлық сырғымалы орташа", color="red", linestyle="--")
axes[0, 0].set_title("Уақыт өте келе жұмысқа алу динамикасы")
axes[0, 0].legend()


top_stacks = df_emp_db["tech_stack"].value_counts().head(5)
axes[0, 1].bar(top_stacks.index, top_stacks.values, color="teal")
axes[0, 1].set_title("ТОП-5 Ең танымал технологиялық стектер")
axes[0, 1].tick_params(axis="x", rotation=15)


status_counts = df_emp_db["status"].value_counts()
axes[1, 0].pie(status_counts, labels=["Active", "Resigned"], autopct="%1.1f%%", colors=["forestgreen", "crimson"], startangle=90)
axes[1, 0].set_title("Кадрлардың тұрақтамау үлесі (Turnover Rate)")


df_vac_closed = df_vac_db.dropna(subset=["closed_date"]).copy()
df_vac_closed["days_to_close"] = (df_vac_closed["closed_date"] - df_vac_closed["created_date"]).dt.days
axes[1, 1].scatter(df_vac_closed["created_date"], df_vac_closed["days_to_close"], alpha=0.6, color="purple")
axes[1, 1].set_title("Вакансилардың жабылу уақыты (күнмен)")


axes[2, 0].hist(df_emp_db["salary"] / 1000, bins=20, color="orange", edgecolor="black")
axes[2, 0].set_title("Қызметкерлердің жалақы бойынша таралуы")
axes[2, 0].set_xlabel("Жалақы (мың теңге)")

fig.delaxes(axes[2, 1])
plt.tight_layout(rect=[0, 0.03, 1, 0.95])
print("-> График терезесі ашылды!")
plt.show()