import { DatabaseSync } from 'node:sqlite';
import * as fs from 'node:fs';
import * as path from 'node:path';

export class EvidenceDatabase {
  private db: DatabaseSync;

  constructor(dbPath: string = path.join(__dirname, '../../data/exploration.db')) {
    const dir = path.dirname(dbPath);
    if (!fs.existsSync(dir)) {
      fs.mkdirSync(dir, { recursive: true });
    }
    this.db = new DatabaseSync(dbPath);
    this.initSchema();
  }

  private initSchema() {
    const schemaPath = path.join(__dirname, '../../data/schemas/schema.sql');
    if (fs.existsSync(schemaPath)) {
      const sql = fs.readFileSync(schemaPath, 'utf8');
      this.db.exec(sql);
    }
  }

  public getRawDb(): DatabaseSync {
    return this.db;
  }

  public insertProject(project: { id: string; name: string; target_url: string; environment: string }) {
    const now = new Date().toISOString();
    const stmt = this.db.prepare(`
      INSERT OR REPLACE INTO projects (id, name, target_url, environment, created_at, updated_at)
      VALUES (?, ?, ?, ?, ?, ?)
    `);
    stmt.run(project.id, project.name, project.target_url, project.environment, now, now);
  }

  public insertRoute(route: {
    id: string;
    project_id: string;
    url: string;
    path: string;
    query_params?: string;
    parent_route_id?: string;
    title?: string;
    status: string;
    auth_required?: number;
  }) {
    const now = new Date().toISOString();
    const stmt = this.db.prepare(`
      INSERT OR REPLACE INTO routes (id, project_id, url, path, query_params, parent_route_id, title, status, auth_required, created_at)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
    `);
    stmt.run(
      route.id,
      route.project_id,
      route.url,
      route.path,
      route.query_params || null,
      route.parent_route_id || null,
      route.title || null,
      route.status,
      route.auth_required || 0,
      now
    );
  }

  public insertPage(page: {
    id: string;
    route_id: string;
    title?: string;
    layout_type?: string;
    meta_description?: string;
    is_spa?: number;
    dom_summary?: string;
    status: string;
  }) {
    const now = new Date().toISOString();
    const stmt = this.db.prepare(`
      INSERT OR REPLACE INTO pages (id, route_id, title, layout_type, meta_description, is_spa, dom_summary, status, inspected_at)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
    `);
    stmt.run(
      page.id,
      page.route_id,
      page.title || null,
      page.layout_type || null,
      page.meta_description || null,
      page.is_spa ?? 1,
      page.dom_summary || null,
      page.status,
      now
    );
  }

  public insertComponent(comp: {
    id: string;
    page_id?: string;
    name: string;
    semantic_role: string;
    selector?: string;
    category?: string;
    is_reusable?: number;
    attributes?: string;
  }) {
    const now = new Date().toISOString();
    const stmt = this.db.prepare(`
      INSERT OR REPLACE INTO components (id, page_id, name, semantic_role, selector, category, is_reusable, attributes, created_at)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
    `);
    stmt.run(
      comp.id,
      comp.page_id || null,
      comp.name,
      comp.semantic_role,
      comp.selector || null,
      comp.category || null,
      comp.is_reusable || 0,
      comp.attributes || null,
      now
    );
  }

  public insertScreenshot(sc: {
    id: string;
    page_id?: string;
    file_path: string;
    viewport: string;
    caption?: string;
    element_selector?: string;
  }) {
    const now = new Date().toISOString();
    const stmt = this.db.prepare(`
      INSERT OR REPLACE INTO screenshots (id, page_id, file_path, viewport, caption, element_selector, created_at)
      VALUES (?, ?, ?, ?, ?, ?, ?)
    `);
    stmt.run(
      sc.id,
      sc.page_id || null,
      sc.file_path,
      sc.viewport,
      sc.caption || null,
      sc.element_selector || null,
      now
    );
  }

  public insertObservation(obs: {
    id: string;
    project_id: string;
    category: string;
    classification: 'OBSERVED' | 'INFERRED' | 'UNKNOWN' | 'BLOCKED';
    statement: string;
    evidence_ref?: string;
  }) {
    const now = new Date().toISOString();
    const stmt = this.db.prepare(`
      INSERT OR REPLACE INTO observations (id, project_id, category, classification, statement, evidence_ref, created_at)
      VALUES (?, ?, ?, ?, ?, ?, ?)
    `);
    stmt.run(
      obs.id,
      obs.project_id,
      obs.category,
      obs.classification,
      obs.statement,
      obs.evidence_ref || null,
      now
    );
  }

  public insertApiRequest(req: {
    id: string;
    endpoint_id?: string;
    url: string;
    method: string;
    headers?: string;
    body?: string;
    initiator?: string;
  }) {
    const now = new Date().toISOString();
    const stmt = this.db.prepare(`
      INSERT OR REPLACE INTO api_requests (id, endpoint_id, url, method, headers, body, initiator, timestamp)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?)
    `);
    stmt.run(
      req.id,
      req.endpoint_id || null,
      req.url,
      req.method,
      req.headers || null,
      req.body || null,
      req.initiator || null,
      now
    );
  }

  public insertApiResponse(res: {
    id: string;
    request_id: string;
    status_code: number;
    headers?: string;
    body?: string;
    content_type?: string;
    latency_ms?: number;
  }) {
    const now = new Date().toISOString();
    const stmt = this.db.prepare(`
      INSERT OR REPLACE INTO api_responses (id, request_id, status_code, headers, body, content_type, latency_ms, timestamp)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?)
    `);
    stmt.run(
      res.id,
      res.request_id,
      res.status_code,
      res.headers || null,
      res.body || null,
      res.content_type || null,
      res.latency_ms || null,
      now
    );
  }

  public insertForm(form: {
    id: string;
    page_id: string;
    title?: string;
    business_purpose?: string;
    selector?: string;
    submit_action?: string;
    is_destructive?: number;
    validation_type?: string;
    status: string;
  }) {
    const stmt = this.db.prepare(`
      INSERT OR REPLACE INTO forms (id, page_id, title, business_purpose, selector, submit_action, is_destructive, validation_type, status)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
    `);
    stmt.run(
      form.id,
      form.page_id,
      form.title || null,
      form.business_purpose || null,
      form.selector || null,
      form.submit_action || null,
      form.is_destructive || 0,
      form.validation_type || null,
      form.status
    );
  }

  public insertFormField(field: {
    id: string;
    form_id: string;
    name: string;
    label?: string;
    field_type: string;
    placeholder?: string;
    default_value?: string;
    is_required?: number;
    constraints?: string;
    validation_rules?: string;
  }) {
    const stmt = this.db.prepare(`
      INSERT OR REPLACE INTO form_fields (id, form_id, name, label, field_type, placeholder, default_value, is_required, constraints, validation_rules)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
    `);
    stmt.run(
      field.id,
      field.form_id,
      field.name,
      field.label || null,
      field.field_type,
      field.placeholder || null,
      field.default_value || null,
      field.is_required || 0,
      field.constraints || null,
      field.validation_rules || null
    );
  }

  public close() {
    this.db.close();
  }
}

