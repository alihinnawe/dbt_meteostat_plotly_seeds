
# H&M Customer Intelligence: Understanding Purchasing Behaviour, Customer Segmentation, and Product Preferences

## Project Overview

This project explores historical purchasing data from H&M to understand customer behaviour, identify meaningful customer segments, and investigate product preferences.

The objective is to transform transactional data into actionable customer intelligence. By combining customer information, product attributes, and purchase histories, the project aims to examine how customers purchase, which products they prefer, how purchasing behaviour differs between customer segments, and what these findings can reveal about customer retention.

The project follows a data-driven approach, beginning with descriptive and diagnostic analysis of historical purchasing behaviour. Predictive analytics will be introduced in a later phase to investigate whether historical purchasing patterns can help predict future customer purchasing activity.

## Main Research Question

**How can historical purchasing behaviour be analysed to understand H&M customers' preferences, identify valuable customer segments, and support data-driven customer retention and product recommendations?**

## Sub-Research Questions

### RQ1 – Customer Purchasing Behaviour

How do H&M customers behave in terms of purchase frequency, recency, and spending patterns?

### RQ2 – Product and Colour Preferences

Which products, product categories, and colours are most frequently purchased, and how do these preferences differ across customers?

### RQ3 – Customer Segmentation and Value

Which customer segments can be identified based on historical purchasing behaviour, and how do these segments differ in purchasing value and product preferences?

### RQ4 – Customer Retention and Purchasing Patterns Over Time

How does customer purchasing behaviour change over time, and what patterns can be observed in repeat purchasing and customer inactivity?

### RQ5 – Business Recommendations

How can the identified customer segments and product preferences inform data-driven CRM and product-related recommendations?

## Dataset

The project uses the **H&M Personalized Fashion Recommendations** dataset, originally published on Kaggle.

**Dataset source:** [H&amp;M Personalized Fashion Recommendations – Kaggle](https://www.kaggle.com/competitions/h-and-m-personalized-fashion-recommendations/data)

The dataset contains three main data sources:

| File                       | Description                                                             | Analytical purpose                                  |
| -------------------------- | ----------------------------------------------------------------------- | --------------------------------------------------- |
| `customers.csv`          | Customer characteristics and membership information                     | Customer profiling and segmentation                 |
| `articles.csv`           | Product descriptions, categories, colours, and other product attributes | Product analysis and preference identification      |
| `transactions_train.csv` | Historical purchasing records                                           | Purchasing behaviour and customer–product analysis |

## Data Relationships

The three datasets are connected through two identifiers:

- `customer_id`: connects customer records with purchasing records.
- `article_id`: connects purchasing records with product information.

The central analytical relationship is:

```text
Customers
    |
    | customer_id
    |
Transactions
    |
    | article_id
    |
Articles
```

This relationship allows the project to connect:

- **Who purchased:** customer characteristics and customer segments.
- **What they purchased:** articles, product categories, and colours.
- **When they purchased:** historical transaction dates and purchasing patterns.

By combining these datasets, we can investigate customer purchasing behaviour alongside product performance and customer preferences.
