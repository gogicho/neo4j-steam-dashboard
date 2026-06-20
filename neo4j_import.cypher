// Neo4j Import script. Run these blocks one at a time as queries. CSV file must be placed in Neo4j's import folder.
// Separator for multi-value fields (developers, publishers, genres, tags): |


MATCH (n) DETACH DELETE n;


// Create constraints and indexes

CREATE CONSTRAINT game_id IF NOT EXISTS
FOR (g:Game) REQUIRE g.app_id IS UNIQUE;

CREATE CONSTRAINT developer_name IF NOT EXISTS
FOR (d:Developer) REQUIRE d.name IS UNIQUE;

CREATE CONSTRAINT publisher_name IF NOT EXISTS
FOR (p:Publisher) REQUIRE p.name IS UNIQUE;

CREATE CONSTRAINT genre_name IF NOT EXISTS
FOR (g:Genre) REQUIRE g.name IS UNIQUE;

CREATE CONSTRAINT tag_name IF NOT EXISTS
FOR (t:Tag) REQUIRE t.name IS UNIQUE;


// Create game nodes

LOAD CSV WITH HEADERS FROM 'file:///steam_filtered.csv' AS row
MERGE (g:Game {app_id: toInteger(row.app_id)})
SET
  g.name             = row.name,
  g.release_year     = toInteger(row.release_year),
  g.price            = toFloat(row.price),
  g.approval_rating  = toFloat(row.approval_rating),
  g.avg_playtime     = toInteger(row.avg_playtime),
  g.owners           = toInteger(row.owners),
  g.positive_reviews = toInteger(row.positive_reviews),
  g.negative_reviews = toInteger(row.negative_reviews),
  g.achievements     = toInteger(row.achievements),
  g.windows          = (row.windows = 'True'),
  g.mac              = (row.mac = 'True'),
  g.linux            = (row.linux = 'True'),
  g.is_indie         = (row.is_indie = 'True');


// Create genre nodes and relationships

LOAD CSV WITH HEADERS FROM 'file:///steam_filtered.csv' AS row
WITH row WHERE row.genres IS NOT NULL AND row.genres <> ''
MATCH (g:Game {app_id: toInteger(row.app_id)})
WITH g, split(row.genres, '|') AS genres
UNWIND genres AS genre
WITH g, trim(genre) AS genreName
WHERE genreName <> ''
MERGE (ge:Genre {name: genreName})
MERGE (g)-[:BELONGS_TO]->(ge);


// Create tag nodes and relationships

LOAD CSV WITH HEADERS FROM 'file:///steam_filtered.csv' AS row
WITH row WHERE row.tags IS NOT NULL AND row.tags <> ''
MATCH (g:Game {app_id: toInteger(row.app_id)})
WITH g, split(row.tags, '|') AS tags
UNWIND tags AS tag
WITH g, trim(tag) AS tagName
WHERE tagName <> ''
MERGE (t:Tag {name: tagName})
MERGE (g)-[:TAGGED_WITH]->(t);


// Create developer nodes and DEVELOPED relationships. Relationship carries release_year as a property

LOAD CSV WITH HEADERS FROM 'file:///steam_filtered.csv' AS row
WITH row WHERE row.developers IS NOT NULL AND row.developers <> ''
MATCH (g:Game {app_id: toInteger(row.app_id)})
WITH g, row, split(row.developers, '|') AS devs
UNWIND devs AS dev
WITH g, row, trim(dev) AS devName
WHERE devName <> ''
MERGE (d:Developer {name: devName})
MERGE (d)-[r:DEVELOPED]->(g)
SET r.year = toInteger(row.release_year);


// Create publisher nodes and PUBLISHED relationships. Relationship carries is_indie as a property

LOAD CSV WITH HEADERS FROM 'file:///steam_filtered.csv' AS row
WITH row WHERE row.publishers IS NOT NULL AND row.publishers <> ''
MATCH (g:Game {app_id: toInteger(row.app_id)})
WITH g, row, split(row.publishers, '|') AS pubs
UNWIND pubs AS pub
WITH g, row, trim(pub) AS pubName
WHERE pubName <> ''
MERGE (p:Publisher {name: pubName})
MERGE (p)-[r:PUBLISHED]->(g)
SET r.is_indie = (row.is_indie = 'True');


// Verify imports

MATCH (n) RETURN labels(n)[0] AS NodeType, count(n) AS Count ORDER BY Count DESC;

MATCH ()-[r]->() RETURN type(r) AS RelationshipType, count(r) AS Count ORDER BY Count DESC;


// Location inserts

// USA
MATCH (d:Developer) WHERE d.name IN [
  'Valve', 'Respawn', 'Firaxis Games', 'Bethesda Game Studios',
  'Bungie', 'Infinity Ward', 'id Software', 'Gearbox Software',
  'Studio Wildcard', 'Efecto Studios', 'Instinct Games',
  'Virtual Basement LLC', 'Behaviour Interactive Inc.',
  'Avalanche Software', 'Obsidian Entertainment',
  '343 Industries', 'Treyarch', 'Crystal Dynamics',
  'Maxis', 'Facepunch Studios', 'Endnight Games Ltd',
  'Digital Extremes', 'Splash Damage'
] SET d.country = 'United States';

// JAPAN 
MATCH (d:Developer) WHERE d.name IN [
  'FromSoftware, Inc.', 'CAPCOM Co., Ltd.', 'Square Enix',
  'Game Science', 'Pocketpair'
] SET d.country = 'Japan';

// UK 
MATCH (d:Developer) WHERE d.name IN [
  'Rockstar North', 'Feral Interactive (Mac)', 'Feral Interactive (Linux)',
  'CREATIVE ASSEMBLY', 'Relic Entertainment', 'Sports Interactive',
  'Splash Damage'
] SET d.country = 'United Kingdom';

// POLAND 
MATCH (d:Developer) WHERE d.name IN [
  'CD PROJEKT RED', 'Techland'
] SET d.country = 'Poland';

// CANADA 
MATCH (d:Developer) WHERE d.name IN [
  'Behaviour Interactive Inc.', 'Grinding Gear Games'
] SET d.country = 'Canada';

// RUSSIA 
MATCH (d:Developer) WHERE d.name IN [
  'MY.GAMES', 'Gaijin Entertainment', 'Wargaming Group Limited'
] SET d.country = 'Russia';

// SWEDEN 
MATCH (d:Developer) WHERE d.name IN [
  'DICE', 'Avalanche Studios', 'Coffee Stain Studios',
  'Paradox Development Studio', 'OVERKILL - a Starbreeze Studio.'
] SET d.country = 'Sweden';

// AUSTRALIA 
MATCH (d:Developer) WHERE d.name IN [
  'Aspyr (Mac)', 'Aspyr (Linux)'
] SET d.country = 'Australia';

// CZECH REPUBLIC 
MATCH (d:Developer) WHERE d.name IN [
  'Bohemia Interactive', 'Warhorse Studios'
] SET d.country = 'Czech Republic';

// BELGIUM 
MATCH (d:Developer) WHERE d.name IN [
  'Larian Studios'
] SET d.country = 'Belgium';

// FRANCE 
MATCH (d:Developer) WHERE d.name IN [
  'Ubisoft Montreal', 'DONTNOD Entertainment'
] SET d.country = 'France';

// GERMANY 
MATCH (d:Developer) WHERE d.name IN [
  'Crytek', 'SCS Software'
] SET d.country = 'Germany';

// NEW ZEALAND 
MATCH (d:Developer) WHERE d.name IN [
  'Grinding Gear Games'
] SET d.country = 'New Zealand';

// TURKEY 
MATCH (d:Developer) WHERE d.name IN [
  'TaleWorlds Entertainment'
] SET d.country = 'Turkey';

// CANADA (additional)
MATCH (d:Developer) WHERE d.name IN [
  'Klei Entertainment'
] SET d.country = 'Canada';

// USA (additional) 
MATCH (d:Developer) WHERE d.name IN [
  'Arrowhead Game Studios', 'Owlcat Games', 'Saber Interactive',
  'Forgotten Empires', 'Obsidian Entertainment'
] SET d.country = 'United States';

// Verify imports
MATCH (d:Developer)
WHERE d.country IS NOT NULL
RETURN d.country AS Country, count(d) AS Developers
ORDER BY Developers DESC;

