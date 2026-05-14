# Technical Assessment — Data Engineer

**Estimated time for completion:** 3 hours

**Format:** Take-home — submit a ZIP folder

**Location:** London (Remote)

**Sections:** Python, SQL, PHP

**Submission:** Email Riaz with your completed ZIP folder

---

> **Before You Begin**
>
> - Read all three sections before starting.
> - You do not need to complete every section perfectly. Partial, well-reasoned work is valued.
> - Code quality and clarity matter as much as correctness.
> - An OpenWeatherMap API key is provided in the `.env` file.
> - Use of AI tools is permitted; we are interested in your reasoning.

---

## Section 1 — Python Data Pipeline

Build a production-grade Python script that fetches weather data from the OpenWeatherMap API and stores it as a CSV file.

### 1.1 Fetch the data

Using the free OpenWeatherMap Current Weather API, fetch the current weather for the following five cities:

- London, GB
- Manchester, GB
- Edinburgh, GB
- Birmingham, GB
- Bristol, GB

The API endpoint:

```
https://api.openweathermap.org/data/2.5/weather?lat={lat}&lon={lon}&appid={API_KEY}
```

Documentation: https://openweathermap.org/api/current?collection=current_forecast

### 1.2 Transform and save

Extract the following fields from each API response and write them to a single CSV file named `weather_data.csv`:

- `city`
- `temperature`
- `feels_like`
- `pressure`
- `humidity`
- `wind_speed`

### Deliverables

Include your script(s) and any supporting files needed to run them in the `/section1_python` folder.

---

## Section 2 — SQL

Write your SQL assuming standard SQL or a Snowflake-compatible dialect, and include comments explaining your logic.

### A note on dbt

Do not set up a dbt project for this exercise — plain `.sql` files are fine. Reference tables using dbt's `ref()` function, for example:

```sql
select * from {{ ref('raw_orders') }}        -- section2_sql/raw_orders.csv
select * from {{ ref('raw_customers') }}     -- section2_sql/raw_customers.csv
```

You are given two raw tables representing e-commerce order and customer data. Write SQL transformations — as plain `.sql` files — to answer the business questions below.

### 2.1 Source tables

**Table: `raw_orders`**

```sql
order_id      VARCHAR   -- unique order identifier
customer_id   VARCHAR
order_date    DATE
status        VARCHAR   -- 'completed', 'returned'
total_amount  DECIMAL
updated_at    TIMESTAMP
loaded_at     TIMESTAMP
```

**Table: `raw_customers`**

```sql
customer_id  VARCHAR    -- unique customer identifier
first_name   VARCHAR
last_name    VARCHAR
email        VARCHAR
created_at   TIMESTAMP
updated_at   TIMESTAMP
loaded_at    TIMESTAMP
```

### 2.2 Sample data

The full datasets are included in the `/section2_sql` folder as CSV files. A sample is shown below for reference.

**`raw_orders`**

```
order_id,customer_id,order_date,status,total_amount,updated_at,loaded_at
24658-220,eaed07ff-38b1-41f0-90e2-76dc81e1b003,2026-01-10,pending,40.69,2025-09-23T18:52:54Z,2025-10-24T20:08:14Z
```

**`raw_customers`**

```
customer_id,first_name,last_name,email,created_at,updated_at,loaded_at
eaed07ff-38b1-41f0-90e2-76dc81e1b003,Margalit,Hulbert,mhulbert0@indiatimes.com,2026-01-13T23:24:13Z,2025-04-08T04:49:17Z,2025-08-14T06:22:43Z
```

### 2.3 Tasks

**Task A — Clean and stage the orders data**

The raw orders table contains data quality issues. Write a staging model that cleans the data before any analysis.

**Task B — Customer order summary**

Join your cleaned orders to `raw_customers` to produce one row per customer containing:

- `customer_id`
- `full_name` (first + last)
- `email`
- `total_revenue` — sum of `total_amount`

**Task C — Conceptual loading**

The `raw_orders` table in production contains millions of rows and grows daily.

Describe how you would load this table incrementally. Think about how you would avoid reprocessing data you have already loaded.

> There is no single right answer — we are looking for your reasoning.
> Add your answer as a `loading_approach.md` file in your `/section2_sql` folder.

### Deliverables

Place your `.sql` files and any supporting files in the `/section2_sql` folder.

---

## Section 3 — PHP OOP

Our team uses PHP to sync data from third-party sources. Prior PHP experience is not required — this section tests your ability to read unfamiliar code, understand a class structure, and extend it.

### 3.1 The existing class

In `section3_php/sync.php` you will find the following class:

```php
<?php

class Sync
{
    private array $data = [];

    public function load(): void
    {
        $path = 'orders.json';
        $this->data = json_decode(file_get_contents($path), true);
    }

    public function format(): array
    {
        // TODO: transform data as required
        return $this->data;
    }

    public function print(): void
    {
        echo json_encode($this->data, JSON_PRETTY_PRINT);
    }
}

$sync = new Sync();
$sync->load();
// $sync->format(); // Uncomment when format method is implemented
$sync->print();
```

### 3.2 Your task

**Implement the `format()` method**

The `orders.json` file contains nested JSON. Implement the `format()` method to flatten the data into a simple array ready for export.

### Notes

- Plain PHP 8.1+ is fine — no Laravel or web server needed.

### Deliverables

Amend `sync.php` with your changes and place it in the `/section3_php` folder.

---

## Submission

Use separate folders: `/section1_python`, `/section2_sql`, `/section3_php`
