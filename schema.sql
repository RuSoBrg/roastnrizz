CREATE TABLE users (
  user_id TEXT PRIMARY KEY,
  credits INTEGER,
  last_reset TEXT
);

CREATE TABLE api_requests (
  request_id TEXT PRIMARY KEY,
  user_id TEXT NOT NULL,
  status TEXT NOT NULL CHECK (status IN ('processing', 'complete')),
  response_status INTEGER,
  response_json TEXT,
  created_at TEXT NOT NULL
);

CREATE INDEX api_requests_created_at_idx ON api_requests (created_at);

CREATE TABLE reward_transactions (
  transaction_id TEXT PRIMARY KEY,
  user_id TEXT NOT NULL,
  created_at TEXT NOT NULL
);
