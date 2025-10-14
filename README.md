# ☕ Coffee Sales Data Cleaning in SQL  

> **A Complete End-to-End SQL Data Cleaning Project**  
> *Transforming raw, messy café sales data into a clean, structured, and analysis-ready dataset.*  

---

## 📝 Project Overview  

This **Café Sales Dataset** consists of **10,000 rows** of synthetic sales transactions from a coffee shop.  
It was intentionally designed as a **“dirty dataset”**, containing:  
- Missing values  
- Inconsistent data formats  
- Duplicate rows  
- Extra whitespaces and typographical errors  

The goal of this project was to simulate a **real-world data cleaning scenario** using **SQL**, preparing the dataset for **Exploratory Data Analysis (EDA)** and future **Power BI dashboarding**.  

---

## 🧭 Step-by-Step Data Cleaning Workflow  

### 1️⃣ Create a Working Copy  
To preserve the original dataset, a **duplicate table** was created for cleaning:  

    CREATE TABLE dataset_copy LIKE dataset_main;
    INSERT INTO dataset_copy
    SELECT * FROM dataset_main;

✅ **Preserve Original Dataset**  
This ensures the `dataset_main` remains untouched during the cleaning process.

2️⃣ **Ensure Uniqueness & Add Primary Key**  
Checked for duplicate rows and added a primary key for better indexing and data integrity:

    ALTER TABLE dataset_copy 
    CHANGE `Transaction ID` `Transaction_id` VARCHAR(255) PRIMARY KEY;
    
🔍 **Benefit:** Helps in efficient querying and avoids duplication issues.

3️⃣ **Initial Data Audit**  
Performed a full dataset review to identify:

- Duplicate entries
- Null and blank values
- Inconsistent date/time formats
- Irregular column cases
- Whitespace and formatting errors

🧠 **Note:** This stage mimics a data profiling process — similar to Pandas’ `df.info()` or `df.describe()` but executed via SQL queries.

4️⃣ **Data Standardization & Transformation**  
Cleaned and standardized all columns:

- 🧹 Removed extra whitespaces
- 🔄 Converted all blanks into `NULL` for consistent handling
- 🧩 Applied column-wise null imputation logic (based on business context)
- 🔠 Normalized text casing and data formats (e.g., dates, categories)

💡 **Note:** Each column was treated with a custom cleaning logic depending on its data type and content relevance.

5️⃣ **Data Type Optimization**  
After cleaning, all columns were converted into their appropriate SQL data types for:

- ✅ Better storage efficiency
- ⚡ Optimized query performance
- 🛡️ Improved data integrity

🛠️ **Tools & Technologies**

  | Category            | Tool / Platform                                                                                                                                          |
  | ------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------- |
  | **Database Engine** | 🗄️ MySQL 8.0 CE                                                                                                                                        	 |
  | **Interface / IDE** | 💻 MySQL Workbench                                                                                                                                       |
  | **Dataset Source**  | [☕ Café Sales – Dirty Data for Cleaning Training (Kaggle)](https://www.kaggle.com/datasets/ahmedmohamed2003/cafe-sales-dirty-data-for-cleaning-training)|

📚 **Key Learnings & Highlights**

- ✅ Real-world SQL data cleaning pipeline implementation
- 🧠 Applied data standardization & normalization principles
- ⚙️ Demonstrated strong problem-solving & data wrangling skills
- 📊 Built a clean, structured dataset ready for EDA and Power BI visualization
- 🚀 Showcased end-to-end data quality assurance using SQL only

🌟 *“Good analysis starts with clean data — and SQL is where that story begins.”*


