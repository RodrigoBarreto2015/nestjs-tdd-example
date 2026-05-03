-- =========================================================
-- 0. EXTENSÕES
-- =========================================================

CREATE EXTENSION IF NOT EXISTS pgcrypto;
CREATE EXTENSION IF NOT EXISTS timescaledb;


-- =========================================================
-- 1. SCHEMAS
-- =========================================================

CREATE SCHEMA IF NOT EXISTS auth;
CREATE SCHEMA IF NOT EXISTS core;
CREATE SCHEMA IF NOT EXISTS rental;
CREATE SCHEMA IF NOT EXISTS tracking;
CREATE SCHEMA IF NOT EXISTS audit;


-- =========================================================
-- 2. AUTH
-- =========================================================

CREATE TABLE auth.users (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  customer_id UUID NULL,
  name VARCHAR(150) NOT NULL,
  email VARCHAR(150) NOT NULL UNIQUE,
  password_hash TEXT NOT NULL,
  is_active BOOLEAN NOT NULL DEFAULT true,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE auth.roles (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name VARCHAR(50) NOT NULL UNIQUE,
  description TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE auth.permissions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name VARCHAR(100) NOT NULL UNIQUE,
  description TEXT
);

CREATE TABLE auth.user_roles (
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  role_id UUID NOT NULL REFERENCES auth.roles(id) ON DELETE CASCADE,
  PRIMARY KEY (user_id, role_id)
);

CREATE TABLE auth.role_permissions (
  role_id UUID NOT NULL REFERENCES auth.roles(id) ON DELETE CASCADE,
  permission_id UUID NOT NULL REFERENCES auth.permissions(id) ON DELETE CASCADE,
  PRIMARY KEY (role_id, permission_id)
);


-- =========================================================
-- 3. CORE
-- =========================================================

CREATE TABLE core.customers (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  full_name VARCHAR(180) NOT NULL,
  cpf VARCHAR(14) NOT NULL UNIQUE,
  phone VARCHAR(30),
  email VARCHAR(150),
  birth_date DATE,
  status VARCHAR(30) NOT NULL DEFAULT 'ACTIVE',
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

ALTER TABLE auth.users
ADD CONSTRAINT fk_users_customer
FOREIGN KEY (customer_id)
REFERENCES core.customers(id);

CREATE TABLE core.addresses (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  street VARCHAR(150) NOT NULL,
  number VARCHAR(20),
  complement VARCHAR(100),
  neighborhood VARCHAR(100),
  city VARCHAR(100) NOT NULL,
  state VARCHAR(2) NOT NULL,
  zip_code VARCHAR(20),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE core.customer_addresses (
  customer_id UUID NOT NULL REFERENCES core.customers(id) ON DELETE CASCADE,
  address_id UUID NOT NULL REFERENCES core.addresses(id) ON DELETE CASCADE,
  type VARCHAR(30) NOT NULL DEFAULT 'HOME',
  is_primary BOOLEAN NOT NULL DEFAULT false,
  PRIMARY KEY (customer_id, address_id)
);

CREATE TABLE core.vehicles (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

  slug VARCHAR(160) NOT NULL UNIQUE,

  plate VARCHAR(10) NOT NULL UNIQUE,
  renavam VARCHAR(20),
  chassis VARCHAR(50),

  brand VARCHAR(80) NOT NULL,
  model VARCHAR(100) NOT NULL,
  year INTEGER,
  color VARCHAR(50),

  status VARCHAR(30) NOT NULL DEFAULT 'AVAILABLE',

  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_vehicles_slug
ON core.vehicles (slug);

CREATE INDEX idx_vehicles_status
ON core.vehicles (status);

CREATE TABLE core.tracker_devices (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

  imei VARCHAR(30) NOT NULL UNIQUE,

  model VARCHAR(80) NOT NULL,
  manufacturer VARCHAR(100),

  sim_iccid VARCHAR(50),
  sim_phone VARCHAR(30),

  protocol VARCHAR(50) NOT NULL,

  is_active BOOLEAN NOT NULL DEFAULT true,
  last_seen_at TIMESTAMPTZ,

  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE core.vehicle_tracker_assignments (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

  vehicle_id UUID NOT NULL REFERENCES core.vehicles(id),
  tracker_device_id UUID NOT NULL REFERENCES core.tracker_devices(id),

  installed_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  removed_at TIMESTAMPTZ,

  is_current BOOLEAN NOT NULL DEFAULT true
);

CREATE UNIQUE INDEX uq_vehicle_current_tracker
ON core.vehicle_tracker_assignments(vehicle_id)
WHERE is_current = true;

CREATE UNIQUE INDEX uq_tracker_current_vehicle
ON core.vehicle_tracker_assignments(tracker_device_id)
WHERE is_current = true;


-- =========================================================
-- 4. RENTAL
-- =========================================================

CREATE TABLE rental.contracts (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

  customer_id UUID NOT NULL REFERENCES core.customers(id),
  vehicle_id UUID NOT NULL REFERENCES core.vehicles(id),

  contract_number VARCHAR(50) NOT NULL UNIQUE,

  type VARCHAR(50) NOT NULL DEFAULT 'RENT_WITH_PURCHASE_PROMISE',

  start_date DATE NOT NULL,
  end_date DATE,

  monthly_amount NUMERIC(12,2) NOT NULL,
  deposit_amount NUMERIC(12,2) NOT NULL DEFAULT 0,

  status VARCHAR(30) NOT NULL DEFAULT 'ACTIVE',

  created_by UUID NOT NULL REFERENCES auth.users(id),

  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  finished_at TIMESTAMPTZ
);

CREATE TABLE rental.contract_installments (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

  contract_id UUID NOT NULL REFERENCES rental.contracts(id) ON DELETE CASCADE,

  installment_number INTEGER NOT NULL,
  due_date DATE NOT NULL,
  amount NUMERIC(12,2) NOT NULL,

  status VARCHAR(30) NOT NULL DEFAULT 'PENDING',

  paid_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),

  UNIQUE (contract_id, installment_number)
);

CREATE TABLE rental.payments (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

  installment_id UUID NOT NULL REFERENCES rental.contract_installments(id),

  amount_paid NUMERIC(12,2) NOT NULL,
  payment_method VARCHAR(50) NOT NULL,
  external_reference VARCHAR(150),

  paid_at TIMESTAMPTZ NOT NULL,
  received_by UUID REFERENCES auth.users(id),

  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE rental.contract_closure_documents (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

  contract_id UUID NOT NULL REFERENCES rental.contracts(id),

  document_type VARCHAR(50) NOT NULL,
  file_url TEXT NOT NULL,
  hash_sha256 VARCHAR(64),

  generated_by UUID NOT NULL REFERENCES auth.users(id),
  generated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE rental.contract_closure_snapshots (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

  contract_id UUID NOT NULL UNIQUE REFERENCES rental.contracts(id),

  total_expected NUMERIC(12,2) NOT NULL,
  total_paid NUMERIC(12,2) NOT NULL,

  installments_count INTEGER NOT NULL,
  paid_installments_count INTEGER NOT NULL,

  snapshot_json JSONB NOT NULL,

  closed_at TIMESTAMPTZ NOT NULL DEFAULT now()
);


-- =========================================================
-- 5. TRACKING - POSIÇÕES / TIMESCALEDB
-- =========================================================

CREATE TABLE tracking.vehicle_positions (
  id UUID DEFAULT gen_random_uuid(),

  vehicle_id UUID NOT NULL REFERENCES core.vehicles(id),
  tracker_device_id UUID NOT NULL REFERENCES core.tracker_devices(id),

  latitude DOUBLE PRECISION NOT NULL,
  longitude DOUBLE PRECISION NOT NULL,

  speed DOUBLE PRECISION NOT NULL DEFAULT 0,
  heading DOUBLE PRECISION,
  altitude DOUBLE PRECISION,

  ignition BOOLEAN,
  blocked BOOLEAN,
  gps_fixed BOOLEAN,

  battery_voltage DOUBLE PRECISION,
  external_voltage DOUBLE PRECISION,

  raw_payload TEXT,

  device_time TIMESTAMPTZ,
  received_at TIMESTAMPTZ NOT NULL DEFAULT now(),

  PRIMARY KEY (id, received_at)
);

SELECT create_hypertable(
  'tracking.vehicle_positions',
  'received_at',
  if_not_exists => TRUE
);

CREATE INDEX idx_vehicle_positions_vehicle_time
ON tracking.vehicle_positions (vehicle_id, received_at DESC);

CREATE INDEX idx_vehicle_positions_tracker_time
ON tracking.vehicle_positions (tracker_device_id, received_at DESC);

CREATE INDEX idx_vehicle_positions_received_at
ON tracking.vehicle_positions (received_at DESC);


-- =========================================================
-- 6. ÚLTIMA POSIÇÃO
-- =========================================================

CREATE TABLE tracking.vehicle_last_positions (
  vehicle_id UUID PRIMARY KEY REFERENCES core.vehicles(id),

  tracker_device_id UUID NOT NULL REFERENCES core.tracker_devices(id),

  latitude DOUBLE PRECISION NOT NULL,
  longitude DOUBLE PRECISION NOT NULL,

  speed DOUBLE PRECISION NOT NULL DEFAULT 0,
  heading DOUBLE PRECISION,

  ignition BOOLEAN,
  blocked BOOLEAN,
  gps_fixed BOOLEAN,

  device_time TIMESTAMPTZ,
  received_at TIMESTAMPTZ NOT NULL,

  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE OR REPLACE FUNCTION tracking.upsert_vehicle_last_position()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO tracking.vehicle_last_positions (
    vehicle_id,
    tracker_device_id,
    latitude,
    longitude,
    speed,
    heading,
    ignition,
    blocked,
    gps_fixed,
    device_time,
    received_at,
    updated_at
  )
  VALUES (
    NEW.vehicle_id,
    NEW.tracker_device_id,
    NEW.latitude,
    NEW.longitude,
    NEW.speed,
    NEW.heading,
    NEW.ignition,
    NEW.blocked,
    NEW.gps_fixed,
    NEW.device_time,
    NEW.received_at,
    now()
  )
  ON CONFLICT (vehicle_id)
  DO UPDATE SET
    tracker_device_id = EXCLUDED.tracker_device_id,
    latitude = EXCLUDED.latitude,
    longitude = EXCLUDED.longitude,
    speed = EXCLUDED.speed,
    heading = EXCLUDED.heading,
    ignition = EXCLUDED.ignition,
    blocked = EXCLUDED.blocked,
    gps_fixed = EXCLUDED.gps_fixed,
    device_time = EXCLUDED.device_time,
    received_at = EXCLUDED.received_at,
    updated_at = now()
  WHERE tracking.vehicle_last_positions.received_at <= EXCLUDED.received_at;

  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_upsert_vehicle_last_position
AFTER INSERT ON tracking.vehicle_positions
FOR EACH ROW
EXECUTE FUNCTION tracking.upsert_vehicle_last_position();


-- =========================================================
-- 7. CERCAS ELETRÔNICAS
-- =========================================================

CREATE TABLE tracking.geofences (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

  name VARCHAR(100) NOT NULL,
  type VARCHAR(30) NOT NULL DEFAULT 'POLYGON',

  created_by UUID NOT NULL REFERENCES auth.users(id),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE tracking.geofence_points (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

  geofence_id UUID NOT NULL REFERENCES tracking.geofences(id) ON DELETE CASCADE,

  latitude DOUBLE PRECISION NOT NULL,
  longitude DOUBLE PRECISION NOT NULL,

  sequence INTEGER NOT NULL
);

CREATE TABLE tracking.vehicle_geofences (
  vehicle_id UUID NOT NULL REFERENCES core.vehicles(id),
  geofence_id UUID NOT NULL REFERENCES tracking.geofences(id),

  is_active BOOLEAN NOT NULL DEFAULT true,

  PRIMARY KEY (vehicle_id, geofence_id)
);


-- =========================================================
-- 8. EVENTOS DO RASTREADOR / TIMESCALEDB
-- =========================================================

CREATE TABLE tracking.tracker_events (
  id UUID DEFAULT gen_random_uuid(),

  vehicle_id UUID REFERENCES core.vehicles(id),
  tracker_device_id UUID NOT NULL REFERENCES core.tracker_devices(id),

  event_type VARCHAR(80) NOT NULL,
  severity VARCHAR(30) NOT NULL DEFAULT 'INFO',

  latitude DOUBLE PRECISION,
  longitude DOUBLE PRECISION,

  description TEXT,
  raw_payload TEXT,

  occurred_at TIMESTAMPTZ NOT NULL,
  received_at TIMESTAMPTZ NOT NULL DEFAULT now(),

  PRIMARY KEY (id, received_at)
);

SELECT create_hypertable(
  'tracking.tracker_events',
  'received_at',
  if_not_exists => TRUE
);

CREATE INDEX idx_tracker_events_vehicle_time
ON tracking.tracker_events (vehicle_id, received_at DESC);

CREATE INDEX idx_tracker_events_tracker_time
ON tracking.tracker_events (tracker_device_id, received_at DESC);

CREATE INDEX idx_tracker_events_type_time
ON tracking.tracker_events (event_type, received_at DESC);


-- =========================================================
-- 9. COMANDOS DO RASTREADOR
-- =========================================================

CREATE TABLE tracking.tracker_commands (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

  vehicle_id UUID NOT NULL REFERENCES core.vehicles(id),
  tracker_device_id UUID NOT NULL REFERENCES core.tracker_devices(id),

  command_type VARCHAR(50) NOT NULL,
  command_payload TEXT NOT NULL,

  status VARCHAR(30) NOT NULL DEFAULT 'PENDING',

  requested_by UUID NOT NULL REFERENCES auth.users(id),
  requested_at TIMESTAMPTZ NOT NULL DEFAULT now(),

  sent_at TIMESTAMPTZ,
  acknowledged_at TIMESTAMPTZ,
  failed_at TIMESTAMPTZ,

  failure_reason TEXT
);

CREATE INDEX idx_tracker_commands_vehicle_status
ON tracking.tracker_commands (vehicle_id, status);

CREATE INDEX idx_tracker_commands_tracker_status
ON tracking.tracker_commands (tracker_device_id, status);

CREATE INDEX idx_tracker_commands_requested_at
ON tracking.tracker_commands (requested_at DESC);


-- =========================================================
-- 10. ASSINATURA DE RASTREAMENTO PÓS-VENDA
-- =========================================================

CREATE TABLE tracking.subscriptions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

  customer_id UUID NOT NULL REFERENCES core.customers(id),
  vehicle_id UUID NOT NULL REFERENCES core.vehicles(id),

  plan_name VARCHAR(50) NOT NULL DEFAULT 'TRACKING_BASIC',
  monthly_amount NUMERIC(12,2) NOT NULL DEFAULT 40,

  status VARCHAR(30) NOT NULL DEFAULT 'ACTIVE',

  started_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  cancelled_at TIMESTAMPTZ,

  next_billing_date DATE,

  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_tracking_subscriptions_customer
ON tracking.subscriptions (customer_id);

CREATE INDEX idx_tracking_subscriptions_vehicle_status
ON tracking.subscriptions (vehicle_id, status);


-- =========================================================
-- 11. AUTORIZAÇÃO DO DONO PARA BLOQUEIO
-- =========================================================

CREATE TABLE tracking.owner_block_authorizations (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

  vehicle_id UUID NOT NULL REFERENCES core.vehicles(id),
  customer_id UUID NOT NULL REFERENCES core.customers(id),

  reason VARCHAR(50) NOT NULL,
  authorization_channel VARCHAR(30) NOT NULL,
  authorization_evidence TEXT,

  authorized_at TIMESTAMPTZ NOT NULL DEFAULT now(),

  created_by UUID NOT NULL REFERENCES auth.users(id)
);

CREATE INDEX idx_owner_block_authorizations_vehicle
ON tracking.owner_block_authorizations (vehicle_id, authorized_at DESC);


-- =========================================================
-- 12. AUDITORIA
-- =========================================================

CREATE TABLE audit.audit_logs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

  actor_user_id UUID REFERENCES auth.users(id),

  action VARCHAR(100) NOT NULL,

  entity_schema VARCHAR(50) NOT NULL,
  entity_table VARCHAR(100) NOT NULL,
  entity_id UUID,

  old_data JSONB,
  new_data JSONB,

  ip_address INET,
  user_agent TEXT,

  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_audit_logs_actor_time
ON audit.audit_logs (actor_user_id, created_at DESC);

CREATE INDEX idx_audit_logs_entity
ON audit.audit_logs (entity_schema, entity_table, entity_id);

CREATE TABLE audit.login_logs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

  user_id UUID REFERENCES auth.users(id),
  email_attempted VARCHAR(150),

  success BOOLEAN NOT NULL,
  failure_reason TEXT,

  ip_address INET,
  user_agent TEXT,

  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_login_logs_email_time
ON audit.login_logs (email_attempted, created_at DESC);

CREATE TABLE audit.command_audit_logs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

  command_id UUID NOT NULL REFERENCES tracking.tracker_commands(id),
  vehicle_id UUID NOT NULL REFERENCES core.vehicles(id),
  tracker_device_id UUID NOT NULL REFERENCES core.tracker_devices(id),

  actor_user_id UUID NOT NULL REFERENCES auth.users(id),

  command_type VARCHAR(50) NOT NULL,

  vehicle_speed_at_request DOUBLE PRECISION,
  vehicle_latitude_at_request DOUBLE PRECISION,
  vehicle_longitude_at_request DOUBLE PRECISION,

  reason TEXT,
  approved_by UUID REFERENCES auth.users(id),

  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_command_audit_vehicle_time
ON audit.command_audit_logs (vehicle_id, created_at DESC);

CREATE INDEX idx_command_audit_actor_time
ON audit.command_audit_logs (actor_user_id, created_at DESC);


-- =========================================================
-- 13. POLÍTICAS TIMESCALEDB
-- =========================================================

ALTER TABLE tracking.vehicle_positions
SET (
  timescaledb.compress,
  timescaledb.compress_segmentby = 'vehicle_id',
  timescaledb.compress_orderby = 'received_at DESC'
);

SELECT add_compression_policy(
  'tracking.vehicle_positions',
  INTERVAL '7 days',
  if_not_exists => TRUE
);

ALTER TABLE tracking.tracker_events
SET (
  timescaledb.compress,
  timescaledb.compress_segmentby = 'tracker_device_id',
  timescaledb.compress_orderby = 'received_at DESC'
);

SELECT add_compression_policy(
  'tracking.tracker_events',
  INTERVAL '30 days',
  if_not_exists => TRUE
);

-- Retenção opcional. Use apenas quando definir política jurídica.
-- SELECT add_retention_policy(
--   'tracking.vehicle_positions',
--   INTERVAL '12 months',
--   if_not_exists => TRUE
-- );


-- =========================================================
-- 14. SEED INICIAL
-- =========================================================

INSERT INTO auth.roles (name, description)
VALUES
  ('ADMIN', 'Administrador do sistema'),
  ('OPERATOR', 'Operador interno'),
  ('CUSTOMER', 'Cliente final')
ON CONFLICT (name) DO NOTHING;

INSERT INTO auth.permissions (name, description)
VALUES
  ('VEHICLE_READ', 'Visualizar veículos'),
  ('VEHICLE_CREATE', 'Cadastrar veículos'),
  ('VEHICLE_UPDATE', 'Atualizar veículos'),
  ('CUSTOMER_READ', 'Visualizar clientes'),
  ('CUSTOMER_CREATE', 'Cadastrar clientes'),
  ('CONTRACT_MANAGE', 'Gerenciar contratos'),
  ('PAYMENT_MANAGE', 'Gerenciar pagamentos'),
  ('TRACKING_READ', 'Visualizar rastreamento'),
  ('TRACKING_READ_OWN', 'Visualizar rastreamento próprio'),
  ('COMMAND_BLOCK', 'Bloquear veículo'),
  ('COMMAND_UNBLOCK', 'Desbloquear veículo'),
  ('AUDIT_READ', 'Visualizar auditoria')
ON CONFLICT (name) DO NOTHING;

INSERT INTO auth.role_permissions (role_id, permission_id)
SELECT r.id, p.id
FROM auth.roles r
CROSS JOIN auth.permissions p
WHERE r.name = 'ADMIN'
ON CONFLICT DO NOTHING;

INSERT INTO auth.role_permissions (role_id, permission_id)
SELECT r.id, p.id
FROM auth.roles r
JOIN auth.permissions p ON p.name = 'TRACKING_READ_OWN'
WHERE r.name = 'CUSTOMER'
ON CONFLICT DO NOTHING;