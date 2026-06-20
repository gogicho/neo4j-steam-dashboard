# Steam Games Analytics Dashboard

A [NeoDash](https://neodash.graphapp.io) dashboard for exploring Steam games data as a graph in [Neo4j](https://neo4j.com). Modeling games, genres, developers, publishers, and tags as a graph makes it easy to study relationships that are hard to comprehend in flat tables, such as shared developers across genres, tag overlap between games, or publisher portfolios. Especially easy to navigate and read for people outside of tech industry.

## Contents

| File | Purpose |
|---|---|
| `dashboard.json` | NeoDash dashboard definition - import this into NeoDash |
| `steam_filtered.csv` | Source dataset |
| `neo4j_import.cypher` | Cypher queries that build the graph (nodes + relationships) from the CSV |


## Prerequisites

- A Neo4j instance — [Neo4j Desktop](https://neo4j.com/download/) (local) or a free [Neo4j Aura](https://neo4j.com/cloud/aura/) instance
- [NeoDash](https://neodash.graphapp.io) (hosted) or run it locally

## Setup

1. **Create a Neo4j instance** and note its connection URI, username, and password.
2. **Load the dataset.** Place `steam_filtered.csv` somewhere Neo4j can read it (e.g. the `import/` folder for local instances, or load via `LOAD CSV` with a URL for Neo4j Aura).
3. **Build the graph.** Run the queries in `neo4j_import.cypher` against your instance to create the nodes and relationships.
4. **Open NeoDash** and connect it to your Neo4j instance using the credentials from step 1.
5. **Import the dashboard.** In NeoDash, use *Import Dashboard* and select `dashboard.json`.


## Data Model

Adjust this to match your actual schema:

- **Nodes:** `Game`, `Genre`, `Developer`, `Publisher`, `Tag`
- **Relationships:**  `(Developer)-[:DEVELOPED]->(Game)`, `(Publisher)-[:PUBLISHED]->(Game)`, `(Game)-[:BELONGS_TO]->(Genre)`, `(Game)-[:TAGGED_WITH]->(Tag)`

## Usage

Once the dashboard is loaded in NeoDash, use the reports to explore games by genre, developer, publisher, and tag relationships. Dashboard is highly interactable and easy to navigate.

