# H&M Customer Intelligence: Understanding Purchasing Behaviour, Customer Segmentation, and Product Preferences

## Project Overview

This project explores historical purchasing data from H&M to understand customer behaviour, identify meaningful customer segments, and investigate product preferences.

The objective is to transform transactional data into actionable customer intelligence through descriptive and diagnostic analytics. By combining customer characteristics, product attributes, and historical purchasing records, the project investigates purchasing patterns, customer value, product preferences, repeat purchasing, and customer retention.

Beyond traditional data analysis, the project aims to develop a **local AI-powered Data Analyst Agent** that can interact with the analytical infrastructure, execute approved analytical workflows, interpret results, and generate data-driven explanations and visualisations.

The analytical foundation is built using PostgreSQL, dbt, and Python. The AI layer uses Ollama, local language models, smolagents, and the Model Context Protocol (MCP). Streamlit and Plotly provide the application interface and data visualisations.

The project follows a structured development approach, beginning with data preparation and analytical modelling before introducing AI-assisted analytical workflows.

**Current scope:** Descriptive and diagnostic analytics. Predictive modelling is deferred to a potential future development phase.

---

## Main Research Question

**How can historical purchasing behaviour be analysed to understand H&M customers' preferences, identify valuable customer segments, and support data-driven customer retention and product-related recommendations?**

## Sub-Research Questions

### RQ1 – Customer Purchasing Behaviour

How do H&M customers behave in terms of purchase frequency, recency, and spending patterns?

### RQ2 – Product and Colour Preferences

Which products, product categories, and colours are most frequently purchased, and how do these preferences differ across customers and customer segments?

### RQ3 – Customer Segmentation and Value

Which customer segments can be identified based on historical purchasing behaviour, and how do these segments differ in purchasing value and product preferences?

### RQ4 – Customer Retention and Purchasing Patterns Over Time

How does customer purchasing behaviour change over time, and what patterns can be observed in repeat purchasing, cohort retention, and historical customer inactivity?

### RQ5 – Business Recommendations

How can the identified customer segments and product preferences inform data-driven CRM and product-related recommendations?

---

## Analytical Scope and Methodology

The initial analytical phase focuses on understanding historical customer behaviour rather than predicting future outcomes.

The analysis includes:

| Analytical area | Methods and techniques |
|---|---|
| Exploratory Data Analysis | Distribution analysis, missing values, duplicates, descriptive statistics |
| Sales Analysis | Revenue trends, transaction volumes, product and category performance |
| Customer Analysis | Customer activity, spending patterns, purchasing frequency |
| RFM Segmentation | Recency, Frequency, Monetary value |
| Customer Segmentation | Behavioural segmentation and customer value analysis |
| Cohort Analysis | First-purchase cohorts and customer activity over time |
| Retention Analysis | Repeat purchasing, cohort retention, historical inactivity |
| Product Preferences | Product, category, colour, and customer-segment preferences |
| Statistical Analysis | Descriptive statistics and appropriate diagnostic comparisons |
| Business Intelligence | KPI development, dashboards, analytical reporting |

**Important methodological consideration:** The transaction dataset does not contain a confirmed order identifier. Therefore, distinct customer-date combinations may be used as a proxy for purchasing occasions, but must not be interpreted as confirmed orders.

Predictive modelling, propensity scores, future purchase predictions, and automated recommendation algorithms are outside the current project scope.

---

## Dataset

The project uses the **H&M Personalized Fashion Recommendations** dataset, originally published on Kaggle.

**Dataset source:** [H&M Personalized Fashion Recommendations – Kaggle](https://www.kaggle.com/competitions/h-and-m-personalized-fashion-recommendations/data)

The dataset contains three main data sources:

| File | Description | Analytical purpose |
|---|---|---|
| `customers.csv` | Customer characteristics and membership information | Customer profiling and segmentation |
| `articles.csv` | Product descriptions, categories, colours, and other product attributes | Product analysis and preference identification |
| `transactions_train.csv` | Historical purchasing records | Purchasing behaviour and customer-product analysis |

### Sampling Methodology

To make local data processing more manageable, the project uses a reproducible 5% simple random sample of customers.

The sampling procedure:

1. Randomly selects 5% of the original customer population using a fixed random seed (`42`).
2. Retains all available transaction records belonging to the selected customers.
3. Retains all articles referenced by the sampled transactions.

This approach preserves the observed transaction histories of the selected customers rather than randomly removing individual transaction records.

**Current sampled dataset:**

| Dataset | Number of records |
|---|---:|
| Customers | 68,599 |
| Transactions | 1,568,256 |
| Articles | 76,863 |

The article sample represents all articles referenced by the sampled transactions, not a separate random 5% sample of the original article catalogue.

### Data Coverage

- First recorded transaction: 20 September 2018
- Last recorded transaction: 22 September 2020
- One complete calendar year: 2019
- 2018 and 2020 are partial calendar years.

The sampled dataset is used for customer-level behavioural analysis. Results are interpreted with consideration of the sampling methodology and data coverage.

---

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

The expected data grain is:

| Dataset | Data grain |
|---|---|
| Customers | One row per customer |
| Articles | One row per article variant |
| Transactions | One row per transaction line item |

---

## Technical Architecture

The project combines a traditional analytical data stack with a locally operated AI agent.

### Data Infrastructure

| Technology | Purpose |
|---|---|
| PostgreSQL | Relational database and analytical storage |
| dbt Core | Data transformation, modelling, and testing |
| Python | Data preparation, analytical calculations, and statistical analysis |
| Pandas / NumPy | Data manipulation and numerical operations |
| SciPy / Statsmodels | Statistical analysis |

### AI Agent and Integration Layer

| Technology | Purpose |
|---|---|
| Ollama | Local language model runtime |
| Qwen | Local language model candidates for reasoning and tool selection |
| smolagents | Agent orchestration using a ToolCallingAgent |
| MCP (Model Context Protocol) | Standardised integration between the agent and approved analytical tools |
| Pydantic | Tool argument validation and structured data validation |

### Application and Visualisation

| Technology | Purpose |
|---|---|
| Streamlit | Interactive analytical application |
| Plotly | Interactive charts and data visualisations |
| Git / GitHub | Version control and project documentation |

### Planned AI Agent Architecture

```text
                 User
                  |
                  v
             Streamlit
                  |
                  v
          smolagents Agent
             ToolCallingAgent
                  |
                  v
          Ollama + Local Qwen
                  |
                  v
          Python MCP Server
                  |
          Approved MCP Tools
                  |
       +----------+----------+
       |          |          |
       v          v          v
   PostgreSQL    dbt       Python
       |          |          |
       +----------+----------+
                  |
                  v
       Structured Analytical Results
                  |
                  v
           Plotly Visualisations
                  |
                  v
           Streamlit Reports
```

### Agent Design Principles

The AI agent is designed as an analytical interface, not as an autonomous system responsible for performing unrestricted data analysis.

Its responsibilities include:

- Interpreting analytical questions.
- Selecting appropriate approved analytical tools.
- Requesting structured analytical results.
- Explaining findings using returned evidence.
- Presenting analytical results and visualisations.

The deterministic analytical functions are responsible for calculations, SQL execution, statistical methods, and data transformations.

The agent will operate with controlled permissions, read-only database access where appropriate, validated tool arguments, and explicit execution constraints.

Local model candidates will be benchmarked for tool-selection accuracy, argument validity, execution success, and response quality before final model selection.

**Infrastructure and inference:** The final application is designed to operate locally without requiring paid Claude or OpenAI inference APIs.

---

## Development Roadmap

The project will be developed in structured stages.

### Phase 1 – Data Understanding and Staging

- Inspect the original datasets and sampling methodology.
- Understand table relationships and data grain.
- Establish PostgreSQL staging tables.
- Build and review dbt staging models.
- Investigate data quality and integrity.

### Phase 2 – dbt Intermediate Models and Analytical Marts

- Develop intermediate transformation models.
- Build customer-level analytical datasets.
- Build product and category analytical datasets.
- Develop transaction-level and time-based analytical models.
- Implement dbt tests and data quality checks.

### Phase 3 – Analytical Functions

- Implement reusable SQL and Python analytical functions.
- Develop RFM calculations and customer segmentation.
- Implement cohort and retention analysis.
- Develop product preference analysis.
- Validate calculations and analytical outputs.

### Phase 4 – Local AI Agent

- Evaluate local language model candidates using Ollama.
- Develop a Python MCP server.
- Expose approved database and analytical tools.
- Integrate MCP with smolagents.
- Implement structured tool schemas and argument validation.

### Phase 5 – Agent Harness, Security, and Verification

- Implement controlled tool execution.
- Establish read-only database permissions.
- Add SQL and Python execution safeguards.
- Implement error handling and verification.
- Evaluate agent behaviour and analytical reliability.

### Phase 6 – Analytical Application

- Develop the Streamlit interface.
- Integrate Plotly visualisations.
- Connect the application to the local analytical agent.
- Present customer segments, purchasing patterns, product preferences, and retention insights.

### Phase 7 – Evaluation and Local Deployment

- Evaluate tool-selection accuracy.
- Validate numerical and statistical correctness.
- Test analytical workflows and failure handling.
- Evaluate response quality and consistency.
- Package the application for local execution.

Predictive modelling and advanced multi-agent orchestration may be considered in future extensions, subject to project requirements and evaluation results.

---

## Project Objectives and Expected Outcomes

The project aims to deliver two complementary outcomes.

**1. Customer Intelligence and Business Analytics**

- A structured analytical data model.
- Reproducible customer segmentation and RFM analysis.
- Cohort and retention analysis.
- Product and customer preference insights.
- Interactive dashboards and analytical reports.
- Evidence-based CRM and product-related recommendations.

**2. Local AI Data Analyst Agent**

- A locally operated analytical agent.
- Reusable analytical functions and controlled MCP tools.
- Integration with PostgreSQL and dbt.
- Automated selection of approved analytical workflows.
- Structured, evidence-based explanations.
- An interactive Streamlit application.

The final outcome is a reproducible customer intelligence platform combining conventional data analytics with a locally operated AI-assisted analytical interface.

---

## Current Limitations

The findings must be interpreted within the limitations of the available dataset and project scope.

- The analysis uses a 5% customer sample rather than the complete original customer population.
- The available transaction records do not include a confirmed order identifier.
- Distinct customer-date combinations are therefore only a proxy for purchasing occasions.
- The available transaction price values are normalised dataset values and should not automatically be interpreted as EUR.
- The dataset does not provide complete information about promotions, stock availability, returns, or marketing campaign exposure.
- Historical purchasing patterns cannot establish the causal reasons behind customer behaviour.
- Predictive modelling and future purchasing predictions are not included in the current analytical phase.

---

## Project Status

**Current stage:** Data preparation and dbt staging review.

The PostgreSQL staging tables have been established, the sampling methodology has been reviewed, and the three initial dbt staging models have been inspected.

The next development milestone is the construction of intermediate dbt models and analytical marts.

