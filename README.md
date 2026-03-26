# Zomato Comprehensive Data Analysis using SQL

## Project Overview
This project performs an end-to-end analysis of a Zomato-like food delivery dataset using Advanced SQL. It explores customer behavior, restaurant performance, and rider efficiency.

## Database Schema
The project uses a **Snowflake Schema** consisting of:
- **Customers**: User demographic data.
- **Restaurants**: Branch locations and hours.
- **Orders**: Main transactions table.
- **Riders**: Logistics personnel details.
- **Deliveries**: Status and timing of order completions.
![](docs/erd_diagram.png)


## Key Technical Skills Demonstrated
- **Complex Joins & CTEs**
- **Window Functions**: `RANK()`, `DENSE_RANK()`, `LAG()`
- **Date/Time Functions**: Interval arithmetic and `EXTRACT`
- **Conditional Logic**: `CASE` statements for segmentation
- **Data Cleaning**: Handling nulls and data type constraints

## Business Problems Solved
1. **Top 5 Dishes for Specific Users**
2. **2-Hour Peak Time Slot Identification**
3. **Customer Segmentation (Gold/Silver)**
4. **Rider Rating System Implementation**
... (List all 20 questions here)

## How to Run
1. Create the database using `scripts/schema.sql`.
2. Import the CSV files from the `datasets/` folder.
3. Run the analysis queries in `scripts/analysis.sql`.