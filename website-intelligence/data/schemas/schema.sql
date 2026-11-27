-- Database Schema for Website Intelligence & Reverse Engineering System

CREATE TABLE IF NOT EXISTS projects (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  target_url TEXT NOT NULL,
  environment TEXT NOT NULL,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS routes (
  id TEXT PRIMARY KEY,
  project_id TEXT NOT NULL,
  url TEXT NOT NULL,
  path TEXT NOT NULL,
  query_params TEXT,
  parent_route_id TEXT,
  title TEXT,
  status TEXT NOT NULL, -- DISCOVERED, IN_PROGRESS, COMPLETED, BLOCKED
  auth_required INTEGER DEFAULT 0,
  created_at TEXT NOT NULL,
  FOREIGN KEY (project_id) REFERENCES projects(id)
);

CREATE TABLE IF NOT EXISTS pages (
  id TEXT PRIMARY KEY,
  route_id TEXT NOT NULL,
  title TEXT,
  layout_type TEXT,
  meta_description TEXT,
  is_spa INTEGER DEFAULT 1,
  dom_summary TEXT,
  status TEXT NOT NULL,
  inspected_at TEXT,
  FOREIGN KEY (route_id) REFERENCES routes(id)
);

CREATE TABLE IF NOT EXISTS navigation_items (
  id TEXT PRIMARY KEY,
  project_id TEXT NOT NULL,
  label TEXT NOT NULL,
  target_route_id TEXT,
  nav_type TEXT NOT NULL, -- bottom_nav, sidebar, header, tab
  icon TEXT,
  order_index INTEGER DEFAULT 0
);

CREATE TABLE IF NOT EXISTS components (
  id TEXT PRIMARY KEY,
  page_id TEXT,
  name TEXT NOT NULL,
  semantic_role TEXT NOT NULL,
  selector TEXT,
  category TEXT, -- button, modal, form, card, tab, dropdown, table
  is_reusable INTEGER DEFAULT 0,
  attributes TEXT,
  created_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS component_states (
  id TEXT PRIMARY KEY,
  component_id TEXT NOT NULL,
  state_name TEXT NOT NULL, -- default, hover, active, focused, disabled, expanded, error
  visual_evidence TEXT,
  css_summary TEXT,
  observed INTEGER DEFAULT 1,
  FOREIGN KEY (component_id) REFERENCES components(id)
);

CREATE TABLE IF NOT EXISTS interactions (
  id TEXT PRIMARY KEY,
  component_id TEXT NOT NULL,
  interaction_type TEXT NOT NULL, -- click, input, toggle, select, hover
  trigger_condition TEXT,
  resulting_behavior TEXT,
  network_triggered INTEGER DEFAULT 0,
  evidence_ref TEXT,
  FOREIGN KEY (component_id) REFERENCES components(id)
);

CREATE TABLE IF NOT EXISTS forms (
  id TEXT PRIMARY KEY,
  page_id TEXT NOT NULL,
  title TEXT,
  business_purpose TEXT,
  selector TEXT,
  submit_action TEXT,
  is_destructive INTEGER DEFAULT 0,
  validation_type TEXT,
  status TEXT NOT NULL,
  FOREIGN KEY (page_id) REFERENCES pages(id)
);

CREATE TABLE IF NOT EXISTS form_fields (
  id TEXT PRIMARY KEY,
  form_id TEXT NOT NULL,
  name TEXT NOT NULL,
  label TEXT,
  field_type TEXT NOT NULL,
  placeholder TEXT,
  default_value TEXT,
  is_required INTEGER DEFAULT 0,
  constraints TEXT,
  validation_rules TEXT,
  FOREIGN KEY (form_id) REFERENCES forms(id)
);

CREATE TABLE IF NOT EXISTS form_dependencies (
  id TEXT PRIMARY KEY,
  form_id TEXT NOT NULL,
  trigger_field_id TEXT NOT NULL,
  target_field_id TEXT NOT NULL,
  condition TEXT NOT NULL,
  effect TEXT NOT NULL, -- show, hide, require, disable
  FOREIGN KEY (form_id) REFERENCES forms(id)
);

CREATE TABLE IF NOT EXISTS form_scenarios (
  id TEXT PRIMARY KEY,
  form_id TEXT NOT NULL,
  scenario_name TEXT NOT NULL,
  input_data TEXT NOT NULL,
  expected_outcome TEXT,
  actual_outcome TEXT,
  status TEXT NOT NULL,
  FOREIGN KEY (form_id) REFERENCES forms(id)
);

CREATE TABLE IF NOT EXISTS api_endpoints (
  id TEXT PRIMARY KEY,
  project_id TEXT NOT NULL,
  method TEXT NOT NULL,
  url_pattern TEXT NOT NULL,
  category TEXT, -- rest, graphql, websocket, static, cdn
  confidence TEXT NOT NULL, -- DIRECT_OBSERVED, INFERRED, UNKNOWN
  description TEXT
);

CREATE TABLE IF NOT EXISTS api_requests (
  id TEXT PRIMARY KEY,
  endpoint_id TEXT,
  url TEXT NOT NULL,
  method TEXT NOT NULL,
  headers TEXT,
  body TEXT,
  initiator TEXT,
  timestamp TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS api_responses (
  id TEXT PRIMARY KEY,
  request_id TEXT NOT NULL,
  status_code INTEGER NOT NULL,
  headers TEXT,
  body TEXT,
  content_type TEXT,
  latency_ms REAL,
  timestamp TEXT NOT NULL,
  FOREIGN KEY (request_id) REFERENCES api_requests(id)
);

CREATE TABLE IF NOT EXISTS user_flows (
  id TEXT PRIMARY KEY,
  project_id TEXT NOT NULL,
  title TEXT NOT NULL,
  description TEXT,
  goal TEXT,
  entry_point TEXT,
  exit_point TEXT,
  created_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS flow_steps (
  id TEXT PRIMARY KEY,
  flow_id TEXT NOT NULL,
  step_number INTEGER NOT NULL,
  description TEXT NOT NULL,
  action_type TEXT NOT NULL,
  component_id TEXT,
  screenshot_id TEXT,
  resulting_state TEXT,
  FOREIGN KEY (flow_id) REFERENCES user_flows(id)
);

CREATE TABLE IF NOT EXISTS screenshots (
  id TEXT PRIMARY KEY,
  page_id TEXT,
  file_path TEXT NOT NULL,
  viewport TEXT NOT NULL,
  caption TEXT,
  element_selector TEXT,
  created_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS assets (
  id TEXT PRIMARY KEY,
  project_id TEXT NOT NULL,
  asset_type TEXT NOT NULL, -- icon, font, image, svg, manifest
  url TEXT,
  local_path TEXT,
  mime_type TEXT,
  metadata TEXT
);

CREATE TABLE IF NOT EXISTS observations (
  id TEXT PRIMARY KEY,
  project_id TEXT NOT NULL,
  category TEXT NOT NULL,
  classification TEXT NOT NULL, -- OBSERVED, INFERRED, UNKNOWN, BLOCKED
  statement TEXT NOT NULL,
  evidence_ref TEXT,
  created_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS issues (
  id TEXT PRIMARY KEY,
  project_id TEXT NOT NULL,
  severity TEXT NOT NULL, -- CRITICAL, HIGH, MEDIUM, LOW, INFO
  title TEXT NOT NULL,
  description TEXT NOT NULL,
  reproduction_steps TEXT,
  evidence_ref TEXT,
  created_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS exploration_tasks (
  id TEXT PRIMARY KEY,
  task_type TEXT NOT NULL,
  target_id TEXT,
  status TEXT NOT NULL, -- DISCOVERED, IN_PROGRESS, COMPLETED, PARTIALLY_COMPLETED, BLOCKED
  evidence_count INTEGER DEFAULT 0,
  notes TEXT,
  updated_at TEXT NOT NULL
);

