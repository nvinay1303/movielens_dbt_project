
# MovieLens dbt Project

## Overview
This project builds an end-to-end data pipeline using the MovieLens dataset, loading raw data into Snowflake and transforming it using dbt (data build tool).

---

## Broad Methodology

### Step 1: Download Source Data
Download the MovieLens dataset from the [MovieLens website](https://grouplens.org/datasets/movielens/). Extract the compressed archive to obtain the raw CSV files (e.g., `movies.csv`, `ratings.csv`, `tags.csv`, `links.csv`).

---

### Step 2: Load Data to AWS S3
Upload the extracted CSV files to an AWS S3 bucket. S3 serves as the staging area (data lake) before the data is ingested into Snowflake. This decouples raw storage from the data warehouse.

---

### Step 3: Snowflake Setup
Create the necessary infrastructure in Snowflake specifically scoped to this project:
- A dedicated **role** (e.g., `Transform`) with the appropriate permissions
- A **virtual warehouse** (e.g., `COMPUTE_WH`) for query compute
- A **user** (e.g., `dbt`) assigned to the role
- A **database** (`MOVIELENS`) and **schema** (`RAW`) to house the raw data

---

### Step 4: Connect AWS S3 to Snowflake
Establish a connection between the S3 bucket and Snowflake using `CREATE STAGE`, providing the S3 bucket path and AWS credentials (access key and secret). This external stage allows Snowflake to read files directly from S3.

---

### Step 5: Load Data into Snowflake
Create tables in the `RAW` schema corresponding to each source CSV file. Use Snowflake's `COPY INTO` command to load the data from the S3 stage into the respective tables, making the raw data queryable within the warehouse.

---

### Step 6: Configure dbt and Connect to Snowflake
Install dbt with the Snowflake adapter and initialize a new project:

```bash
dbt init netflix_project
```

Configure the connection by answering the setup prompts. The configuration is saved to `~/.dbt/profiles.yml` with the following details:

| Parameter   | Value           |
|-------------|-----------------|
| Platform    | Snowflake       |
| Account     | BEHPHBA-MD52575 |
| User        | dbt             |
| Auth Type   | Password        |
| Role        | Transform       |
| Warehouse   | COMPUTE_WH      |
| Database    | MOVIELENS       |
| Schema      | RAW             |
| Threads     | 1               |

Validate the connection by running:
```bash
dbt debug
```

---

## Key Learnings

### 1. Materializations in dbt

dbt supports four materialization strategies that control how a model is persisted in the data warehouse:

| Materialization | Behaviour |
|----------------|-----------|
| `table` | Drops and recreates the object as a physical table on every `dbt run`. Data is stored on disk; fast to query but slower to build for large datasets. |
| `view` | Creates a virtual view and no data is stored. The underlying SQL runs at query time, so it always reflects the latest source data but adds compute cost on every read. |
| `incremental` | On the first run, builds a full table. On subsequent runs, only processes and merges new/changed rows. Useful for large event-style tables (e.g., ratings, logs) and Slowly Changing Dimensions (SCDs) where you want to insert new rows or update existing ones without reprocessing everything. |
| `ephemeral` | Never materializes to the database. dbt compiles the model into a CTE and injects it inline wherever it is referenced. Useful for reusable logic that does not need to exist as a standalone object. |

**table vs view — key difference:** A table stores the query result physically, so reads are fast but you pay the build cost on each run. A view stores only the query definition, so there is zero storage cost but every downstream query re-executes the SQL against the source.

---

### 2. Seeds

Seeds allow you to load static CSV files directly into your data warehouse via dbt. Place a `.csv` file in the `seeds/` directory and run:

```bash
dbt seed
```

dbt creates a table from the CSV in your target schema. Seeds are ideal for small reference datasets that change infrequently — for example, movie release dates or country code mappings — where managing a separate ingestion pipeline would be overkill.