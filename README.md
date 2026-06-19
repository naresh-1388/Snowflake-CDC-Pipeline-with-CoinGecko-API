# Snowflake-CDC-Pipeline-with-CoinGecko-API

# 🚀 Real-Time Cryptocurrency Data Pipeline using CoinGecko API, Python & Snowflake

## 📌 Project Overview

This project demonstrates an end-to-end Data Engineering pipeline that extracts cryptocurrency market data from the CoinGecko API, loads it into Snowflake, processes semi-structured JSON data using VARIANT and LATERAL FLATTEN, implements Change Data Capture (CDC) using Streams, and automates data processing using Snowflake Tasks.

---

## 🏗️ Architecture

```text
                 CoinGecko API
                        │
                        ▼
                 Python Script
                        │
                        ▼
              RAW_CRYPTO (VARIANT)
                        │
          ┌─────────────┴─────────────┐
          ▼                           ▼
    CRYPTO_STREAM            CURATED_STREAM
          │                           │
          ▼                           ▼
   CRYPTO_HISTORY          CRYPTO_CURATED
          ▲                           ▲
          │                           │
          └────── Snowflake Tasks ────┘
```

---

## 🔄 Data Flow

### Step 1

Python calls CoinGecko API.

```text
CoinGecko API
      ↓
Python Requests
```

### Step 2

JSON response is loaded into Snowflake RAW table.

```text
Python
      ↓
RAW_CRYPTO (VARIANT)
```

### Step 3

Semi-structured JSON is transformed using:

```sql
LATERAL FLATTEN()
```

### Step 4

Curated business-friendly data is loaded into:

```text
CRYPTO_CURATED
```

### Step 5

Snowflake Stream captures new incoming records.

```text
RAW_CRYPTO
      ↓
CRYPTO_STREAM
```

### Step 6

Snowflake Tasks automatically process new data.

```text
CRYPTO_STREAM
      ↓
CRYPTO_HISTORY
```

---

## 🛠️ Technologies Used

- Python
- Requests
- Snowflake
- SQL
- VARIANT Data Type
- LATERAL FLATTEN
- Snowflake Streams
- Snowflake Tasks
- CDC (Change Data Capture)
- CoinGecko API

---

## 📂 Project Structure

```text
Crypto_API_Project
│
├── crypto_api.py
├── requirements.txt
├── .env
├── .gitignore
└── README.md
```

---

## 📊 Snowflake Objects

### Database

```sql
CRYPTO_DB
```

### Schema

```sql
CRYPTO_SCHEMA
```

### Tables

```sql
RAW_CRYPTO
CRYPTO_CURATED
CRYPTO_HISTORY
```

### Streams

```sql
CRYPTO_STREAM
CRYPTO_CURATED_STREAM
```

### Tasks

```sql
CRYPTO_TASK
CRYPTO_CURATED_TASK
```

---

## 🔥 Features Implemented

### API Integration

Extract cryptocurrency market data from CoinGecko API.

### Semi-Structured Data Processing

Store JSON data using:

```sql
VARIANT
```

### JSON Transformation

Transform JSON arrays using:

```sql
LATERAL FLATTEN
```

### Change Data Capture (CDC)

Track newly loaded records using:

```sql
STREAMS
```

### Automation

Automatically process incoming data using:

```sql
TASKS
```

### Historical Tracking

Store all API snapshots in:

```sql
CRYPTO_HISTORY
```

---

## 📈 Sample Business Queries

### Top 10 Cryptocurrencies

```sql
SELECT
COIN_NAME,
CURRENT_PRICE,
MARKET_CAP_RANK
FROM CRYPTO_CURATED
ORDER BY MARKET_CAP_RANK
LIMIT 10;
```

### Highest Trading Volume

```sql
SELECT
COIN_NAME,
TOTAL_VOLUME
FROM CRYPTO_CURATED
ORDER BY TOTAL_VOLUME DESC
LIMIT 10;
```

### Latest Bitcoin Price

```sql
SELECT *
FROM CRYPTO_CURATED
WHERE COIN_NAME='Bitcoin'
ORDER BY LOAD_TS DESC
LIMIT 1;
```

---

## 🎯 Key Learnings

- API Data Extraction
- Snowflake VARIANT Data Type
- JSON Processing
- LATERAL FLATTEN
- CDC using Streams
- Task Scheduling
- Data Pipeline Automation
- Historical Data Tracking
- End-to-End Data Engineering Pipeline

---

## 👨‍💻 Author

Naresh Mayari

Data Engineering Project
