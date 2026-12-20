CREATE TABLE IF NOT EXISTS mesures (
    id SERIAL PRIMARY KEY,
    salle VARCHAR(50)  NOT NULL,
    temperature REAL NOT NULL,
    humidity INT NOT NULL,
    co2 int NOT NULL,
    ventilation VARCHAR(10) NOT NULL,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS evenements (
    id SERIAL PRIMARY KEY,
    salle VARCHAR(50) NOT NULL,
    type_event VARCHAR(100) NOT NULL,
    created_at TIMESTAMPTZ DEFAULT NOW()
);
