
# H&M Customer Spending Intelligence

A focused, locally running demo combining customer spending analytics
with a controlled, local AI analyst agent.

## Project Overview

This project uses the H&M Personalized Fashion Recommendations dataset
to demonstrate an end-to-end customer intelligence workflow: from
PostgreSQL data storage and reproducible analytics to a REST API, an
interactive application, and a locally operated LLM agent.

The demo is deliberately centred on **one business use case:
understanding customer spending**. It is not a broad collection of
independent sales, product, cohort, retention, and recommendation
analyses.

### Main business question

**How is customer spending distributed, how concentrated is it among
higher-spending customers, and what useful differences can be observed
between customer groups?**

The demo focuses on three connected analytical capabilities:

1. **Spending profile:** describe the distribution of recorded customer
   spending.
2. **Spending concentration:** quantify the share of spending
   contributed by the highest-spending customers.
3. **Customer-group comparison:** compare spending between available
   customer groups using appropriate statistical methods and
   uncertainty estimates.

A compact RFM-style view may be included only if it directly supports
this same customer-spending use case. Frequency must be treated
carefully because the dataset has no confirmed order identifier.

The local AI agent provides a natural-language interface to these
approved analytical capabilities. It does not replace the analytical
methods or independently invent calculations.

**Current analytical scope:** descriptive and diagnostic analytics.
Predictive modelling, automated recommendations, broad
product-preference research, cohort analysis, and multi-agent
orchestration are outside the initial demo.

---

## Dataset

The project uses the [H&amp;M Personalized Fashion Recommendations dataset
on
Kaggle](https://www.kaggle.com/competitions/h-and-m-personalized-fashion-recommendations/data).

---

  File                       Description             Role in this demo

---

  `customers.csv`            Customer attributes and Customer attributes and
                             membership information  group comparisons

  `articles.csv`             Product and article     Product reference data
                             attributes              where required

`transactions_train.csv`   Historical transaction  Source for customer
                             line items              spending calculations
--------------------------------------------------------------------------

### Downloading the dataset with the Kaggle CLI

The dataset is published as a Kaggle competition. Before downloading it:

1. Sign in to Kaggle and accept the competition rules on the [competition data page](https://www.kaggle.com/competitions/h-and-m-personalized-fashion-recommendations/data).
2. Install and configure your Kaggle API credentials by following the [Kaggle API instructions](https://github.com/Kaggle/kaggle-api).
3. Run these commands from the project directory:

```bash
# Install the Kaggle CLI
pip install kaggle

# Create the raw data directory
mkdir -p data/raw

# Download the competition dataset
kaggle competitions download \\
  -c h-and-m-personalized-fashion-recommendations \\
  -p data/raw

# Extract the downloaded archive
unzip data/raw/h-and-m-personalized-fashion-recommendations.zip -d data/raw
```

The command downloads the competition archive; it does not provide an API for querying individual transaction records. The extracted CSV files can then be loaded into PostgreSQL using the project's data preparation workflow.

**Important:** The project currently uses the documented reproducible 5% customer sample. Keep the existing sample intact when downloading the full competition dataset; do not overwrite or replace it unintentionally.

### Reproducible sample

The local project uses a reproducible 5% simple random sample of
customers:

1. Select 5% of customers using random seed `42`.
2. Retain all available transaction rows for the selected customers.
3. Retain all articles referenced by those transactions.

Current sample:

  Dataset            Records

---

  Customers           68,599
  Transactions     1,568,256
  Articles            76,863

The article count represents articles referenced by sampled
transactions; it is not a separate random 5% sample of the article
catalogue.

### Data coverage

- First recorded transaction: 20 September 2018
- Last recorded transaction: 22 September 2020
- 2019 is the only complete calendar year in the sample period.
- 2018 and 2020 are partial years.

### Data grain and relationships

  Dataset        Grain

---

  Customers      One row per customer
  Articles       One row per article variant
  Transactions   One row per transaction line item

`customer_id` links customers to transactions. `article_id` links
transaction line items to articles.

```text
Customers  1 ─────── * Transactions * ─────── 1 Articles
 customer_id                         article_id
```

### Important interpretation limits

- There is no confirmed order identifier. Distinct customer-date
  combinations may be used as a **proxy for purchasing occasions**,
  but must not be described as confirmed orders.
- Customer frequency based on distinct customer-date combinations is
  therefore a proxy, not a verified order count.
- Transaction prices are normalised dataset values and must not
  automatically be interpreted as euros or reported as EUR revenue.
- The data does not provide complete information about promotions,
  stock availability, returns, or marketing campaign exposure.
- Historical associations do not establish causal explanations for
  customer behaviour.
- Results from the 5% customer sample should be interpreted with the
  sampling design and coverage in mind.

---

## Technical Architecture

The demo uses a modular monolith: one Python codebase with clearly
separated responsibilities. It does not require microservices.

### Architecture overview

```text
                         User
                          |
                          v
                Streamlit Application
             UI, questions, charts, results
                          |
             +------------+------------+
             |                         |
             v                         v
       FastAPI REST API        smolagents ToolCallingAgent
       request/response        agent orchestration
       validation                     |
             |                        v
             |                 Ollama local runtime
             |                        |
             |                 Local LLM candidate
             |                 (Qwen to be benchmarked)
             |                        |
             |                        v
             |                 MCP client integration
             |                        |
             |                        v
             |                  Python MCP Server
             |                 approved tool interface
             |                        |
             +------------+-----------+
                          |
                          v
                Shared Python Services
             spending and group comparison
                  analytical functions
                          |
                          v
                SQLAlchemy Repository
               controlled database access
                          |
                          v
                      PostgreSQL
                          ^
                          |
                       dbt Core
             staging and required customer
                 analytical models
```

**Important:** FastAPI and MCP are separate interfaces, not separate
sources of business logic. FastAPI exposes application operations over
REST. The MCP server exposes approved tools to the agent. Both should
call the same Python service layer so calculations are implemented once
and produce consistent results.

### Components

---

  Component               Technology              Responsibility

---

  Database                PostgreSQL              Store sampled source
                                                  data and analytical
                                                  tables

  Data transformation     dbt Core                Build and test staging
                                                  and analytical models

  Data access             SQLAlchemy              Provide controlled
                                                  access to PostgreSQL

  Business logic          Python                  Implement reusable
                                                  spending calculations

  API                     FastAPI                 Expose application
                                                  functionality through
                                                  REST endpoints

  Schema validation       Pydantic                Validate request
                                                  parameters and
                                                  structured responses

  Agent orchestration     smolagents              Interpret questions and
                          `ToolCallingAgent`      select approved tools

  Local model runtime     Ollama                  Run the language model
                                                  locally

  Model candidate         Qwen, subject to        Support language
                          benchmarking            understanding, tool
                                                  interaction, and
                                                  explanations

  Tool integration        MCP                     Expose approved
                                                  analytical tools to the
                                                  agent

  User interface          Streamlit               Provide the interactive
                                                  demo

  Visualisation           Plotly                  Display analytical
                                                  results

  Testing                 pytest                  Test analytical
                                                  functions, API
                                                  behaviour, and tool
                                                  interfaces

  Packaging               Docker / Docker Compose Make the local demo
                                                  reproducible

  CI                      GitHub Actions          Run automated checks
                                                  and tests

Version control         Git / GitHub            Track code and
                                                  documentation
---------------------------------------------------------------

### Request and execution flow

1. A user asks a question in the Streamlit application.
2. For ordinary application requests, Streamlit calls the relevant
   FastAPI endpoint.
3. For natural-language analytical questions, the smolagents agent
   interprets the request and selects an approved MCP tool.
4. The agent uses the local model served by Ollama for language
   understanding and tool interaction.
5. The MCP server validates the tool request and invokes the shared
   Python service layer.
6. The service layer obtains the required data through SQLAlchemy
   repositories and PostgreSQL.
7. Deterministic Python/SQL functions perform the calculations and
   return structured results.
8. The application presents the results and Plotly visualisations. The
   LLM may explain the returned evidence but must not fabricate
   figures.

The exact internal wiring between the agent, FastAPI, and MCP can be
finalised during implementation. The design requirement is that both
interfaces reuse the same service functions and that the agent cannot
bypass the approved tool boundary.

### Agent design and safety

The LLM is an interface and orchestration component, not the authority
for numerical results.

- Use a `ToolCallingAgent` initially; do not introduce multiple agents
  for this demo.
- Expose only explicitly approved analytical functions.
- Validate tool arguments and structured outputs.
- Use parameterised queries and a read-only database account for
  agent-facing access.
- Apply sensible result limits, query timeouts, and error handling.
- Do not allow unrestricted SQL or arbitrary Python execution by the
  model.
- Benchmark local model candidates before selecting the final model.
  Qwen is an initial candidate, not a confirmed final choice.
- Evaluate tool-selection accuracy, argument validity, execution
  success, numerical correctness, and quality of explanations.
- Run inference locally through Ollama; the demo should not depend on
  paid OpenAI or Anthropic inference APIs.

---

## Analytical Method

The analytical functions are limited to the central customer-spending
use case.

### 1. Customer spending profile

Calculate customer-level recorded spending from transaction line items
and describe its distribution using suitable summary statistics and
visualisations.

The unit of analysis must be explicit: one observation per customer
after aggregating transaction-line prices.

### 2. Spending concentration

Measure how much of total recorded customer spending is contributed by
the highest-spending customers. Report clearly defined customer shares,
such as the top 1%, 5%, 10%, and 20%, where supported by the sample and
calculation.

### 3. Customer-group comparison

Compare customer spending across meaningful groups available in the
customer data. Inspect the actual group categories and their meaning
before selecting a comparison.

Where assumptions and data permit, use an appropriate method such as
Welch's independent-samples t-test, report an estimate and confidence
interval for the difference, and supplement the result with a suitable
effect size or non-parametric analysis when justified. Statistical
significance must not be presented as business importance or causation.

### 4. Optional RFM-style customer view

If included, calculate:

- **Recency:** elapsed days since the customer's latest recorded
  transaction, relative to a documented reference date.
- **Frequency:** distinct customer-date combinations as a proxy for
  purchasing occasions, not confirmed orders.
- **Monetary:** total recorded transaction-line price per customer.

Use transparent, interpretable rules. Do not describe segments as
predictions of future behaviour.

---

## Backend Design

The backend separates HTTP handling, business logic, and database
access.

```text
FastAPI routes
     |
     v
Pydantic request/response schemas
     |
     v
Python service layer
     |
     v
SQLAlchemy repository layer
     |
     v
PostgreSQL
```

Implemented API endpoints:

| Endpoint | Purpose |
|---|---|
| `GET /` | Return API name, running status, and documentation path |
| `GET /health` | Check API and database connectivity |
| `GET /api/v1/customers/spending-summary` | Return spending statistics grouped by membership status |
| `GET /api/v1/customers/spending-concentration` | Return top-customer spending concentration |
| `GET /api/v1/customers/spending` | Return paginated customer spending records, with an optional membership-status filter |

The API uses Pydantic response models and a shared service/repository
structure. The endpoints have been manually exercised; an automated
pytest suite has not yet been implemented or run.

---

## Development Roadmap

The roadmap is ordered to keep the demo small and demonstrable.

### Phase 1 --- Data foundation

- Preserve the reproducible customer sample.
- Maintain PostgreSQL as the database.
- Review the existing dbt staging models.
- Build only the customer-level analytical model(s) required for the
  spending use case.
- Add relevant dbt tests and data-quality checks.

### Phase 2 --- Validate the core analytics

- Finalise the customer spending definition and aggregation.
- Validate the spending distribution analysis.
- Implement spending concentration.
- Validate the customer-group comparison and its assumptions.
- Decide whether the compact RFM-style view adds enough value to
  remain in the demo.

### Phase 3 --- Backend

- Implement the shared Python service functions.
- Implement SQLAlchemy repository functions.
- Expose the functions through FastAPI and Pydantic schemas.
- Add pytest coverage for calculations, edge cases, repositories, and
  API responses.

### Phase 4 --- Local AI agent

- Benchmark local models through Ollama, starting with Qwen as a
  candidate.
- Implement one smolagents `ToolCallingAgent`.
- Implement the MCP server and a small set of approved tools.
- Connect the agent to the shared Python services.
- Test tool selection, argument validation, failures, and numerical
  fidelity.

### Phase 5 --- Streamlit demo and local packaging

- Build a simple Streamlit interface for the spending use case.
- Connect the interface to the FastAPI backend and local agent.
- Present structured answers and Plotly charts.
- Add Docker/Docker Compose for reproducible local execution.
- Add GitHub Actions to run automated tests.

---

## Current Project Status

The status below distinguishes implemented project components from
work that remains planned. Manual checks are not described as automated
tests.

### Implemented

- Reproducible 5% customer sample documented, with sample counts and
  data-coverage details.
- PostgreSQL source/staging tables established.
- dbt staging models for customers, articles, and transactions.
- Customer-level preparation model and spending summary and
  concentration marts.
- Customer monetary-value exploratory analysis.
- Customer spending confidence-interval analysis, including t-based
  and bootstrap approaches.
- FastAPI application with central configuration and logging.
- SQLAlchemy database connection, customer repository, and service
  layer.
- Pydantic response schemas for spending summary, concentration, and
  paginated customer spending records.
- API routes for health, spending summary, spending concentration, and
  customer spending records.

### Prepared but requiring further validation

- Customer-group hypothesis-testing workflow. Confirm the meaning and
  suitability of the available membership-status categories before
  drawing conclusions.
- Database precision and consistency across customer-level spending
  calculations and analytical marts.
- API behaviour beyond the manual endpoint checks already performed.

### Deferred or planned

- Automated pytest coverage. The test suite has not been implemented
  or run.
- Ollama setup and local model benchmarking.
- smolagents `ToolCallingAgent` and MCP server/tools.
- Streamlit interface and Plotly presentation.
- Docker/Docker Compose and GitHub Actions.

---

## Project Objectives

The finished demo should show that one coherent analytical use case can
be delivered end to end:

- Prepare and model a reproducible dataset in PostgreSQL and dbt.
- Calculate and validate customer spending metrics with Python and
  SQLAlchemy.
- Expose the analytics through a tested FastAPI backend.
- Let a locally running LLM agent select approved tools and explain
  their structured results.
- Present the results through a usable Streamlit interface with Plotly
  visualisations.
- Run locally without paid inference services.

The emphasis is on correctness, traceability, controlled tool use, and a
clear demonstration of practical data and backend engineering
skills---not on the number of analyses or technologies included.
