-- ============================================================================
-- CREATE DATABASE
-- ============================================================================
DROP DATABASE IF EXISTS arc_analytics;
CREATE DATABASE IF NOT EXISTS arc_analytics;
USE arc_analytics;

-- ============================================================================
-- 1. USERS TABLE (Modified: No Email)
-- ============================================================================
CREATE TABLE users (
  user_id INT PRIMARY KEY AUTO_INCREMENT,
  username VARCHAR(100) UNIQUE NOT NULL,
  -- email VARCHAR(100) UNIQUE NOT NULL, -- REMOVED as per request
  password_hash VARCHAR(255) NOT NULL,
  first_name VARCHAR(100),
  last_name VARCHAR(100),
  role ENUM('CEO', 'CFO', 'VP_RETAIL', 'AVP', 'DATA_SCIENTIST', 'UPLOAD_MANAGER') NOT NULL,
  is_active BOOLEAN DEFAULT 1,
  last_login DATETIME,
  login_count INT DEFAULT 0,
  failed_login_attempts INT DEFAULT 0,
  locked_until DATETIME,
  department VARCHAR(100),
  phone VARCHAR(20),
  location VARCHAR(100),
  created_by INT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_by INT,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_role (role),
  INDEX idx_is_active (is_active),
  INDEX idx_created_at (created_at)
);

-- ============================================================================
-- 2. INSERT 6 USERS (Passwords will be hashed by Node.js later, placeholders here)
-- ============================================================================
INSERT INTO users (username, first_name, last_name, role, department, is_active, password_hash) VALUES
('ceo', 'Rajesh', 'Sharma', 'CEO', 'Executive', 1, '$2b$10$qyzsidRGtUjgxlRWy0XtwuWirACRILXTQRj3o2u3890uFfAFpcKle'),
('cfo', 'Priya', 'Desai', 'CFO', 'Finance', 1, '$2b$10$llGVmTP91ibcasC3/Pm/oewn7CL.4INWBop3IYe2H4uGRoRsL0g.u'),
('vp2', 'Vikram', 'Singh', 'VP_RETAIL', 'Operations', 1, '$2b$10$ekwF7lZV.OtkxrADZx/sB.lowJFoNhzBwBZkviTOEFgAq5jf3CguO'),
('avp2', 'Anita', 'Verma', 'AVP', 'Operations', 1, '$2b$10$diPDkThE1YMTdnmYWP/Z7OCghstH0F.O0S7IJ0mTmRta8ij4duexS'),
('data_scientist', 'Ravi', 'Kumar', 'DATA_SCIENTIST', 'Analytics', 1, '$2b$10$wfA6C9/1qGy5DNIkT24rzuQVncAFm6tH.zw5gvm2cDbrKyRu3U.CG'),
('pravin', 'Pravin', 'Gupta', 'UPLOAD_MANAGER', 'Data Entry', 1, '$2b$10$.i4.49J9vJx3dSmOmxSr2e0IYh.DkjeurS6/qyEkMSWxGhh9U9kv6');

-- ============================================================================
-- 3. ROLE PERMISSIONS TABLE
-- ============================================================================
CREATE TABLE role_permissions (
  permission_id INT PRIMARY KEY AUTO_INCREMENT,
  role ENUM('CEO', 'CFO', 'VP_RETAIL', 'AVP', 'DATA_SCIENTIST', 'UPLOAD_MANAGER') NOT NULL UNIQUE,
  can_view_all_data BOOLEAN DEFAULT 0,
  can_view_legal_collections BOOLEAN DEFAULT 0,
  can_view_retail_collections BOOLEAN DEFAULT 0,
  can_view_all_agencies BOOLEAN DEFAULT 0,
  can_view_trusts BOOLEAN DEFAULT 0,
  can_download_reports BOOLEAN DEFAULT 0,
  can_upload_data BOOLEAN DEFAULT 0,
  can_generate_reports BOOLEAN DEFAULT 0,
  can_approve_uploads BOOLEAN DEFAULT 0,
  can_manage_users BOOLEAN DEFAULT 0,
  can_edit_dashboard BOOLEAN DEFAULT 0,
  max_file_size_mb INT DEFAULT 0,
  allowed_upload_formats VARCHAR(255),
  upload_retention_days INT DEFAULT 90,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_role (role)
);

INSERT INTO role_permissions (role, can_view_all_data, can_view_legal_collections, can_view_retail_collections, can_view_all_agencies, can_view_trusts, can_download_reports, can_upload_data, can_generate_reports, can_approve_uploads, can_edit_dashboard, max_file_size_mb, allowed_upload_formats) VALUES
('CEO', 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 50, 'xlsx,xls,csv'),
('CFO', 1, 1, 1, 1, 1, 1, 1, 1, 0, 1, 50, 'xlsx,xls,csv'),
('VP_RETAIL', 0, 1, 1, 1, 1, 1, 0, 1, 0, 0, 0, ''),
('AVP', 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, ''),
('DATA_SCIENTIST', 1, 1, 1, 1, 1, 1, 0, 1, 0, 0, 0, ''),
('UPLOAD_MANAGER', 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 50, 'xlsx,xls,csv');

-- ============================================================================
-- 4. RECEIPT TRANSACTIONS TABLE
-- ============================================================================
CREATE TABLE receipt_transactions (
  transaction_id INT PRIMARY KEY AUTO_INCREMENT,
  voucher_id VARCHAR(50) UNIQUE NOT NULL,
  bank_statement_ref_no VARCHAR(100),
  account_number VARCHAR(50),
  system_id VARCHAR(100),
  customer_id VARCHAR(100),
  total_payment DECIMAL(15, 2) NOT NULL,
  payment_currency VARCHAR(3) DEFAULT 'INR',
  customer_name VARCHAR(255) NOT NULL,
  created_date DATE,
  collection_date DATE NOT NULL,
  deposited_date DATE,
  mode_of_payment VARCHAR(50),
  payment_remarks TEXT,
  trust_name VARCHAR(255),
  mode_of_recovery VARCHAR(50),
  vou_status ENUM('REALIZED', 'PENDING', 'CANCELLED', 'REVERSED') DEFAULT 'PENDING',
  agency_allocated VARCHAR(255),
  allocated_to VARCHAR(255),
  allocated_subagency VARCHAR(255),
  collected_by VARCHAR(255),
  user_name VARCHAR(255),
  current_allocation_user_name VARCHAR(255),
  current_allocation VARCHAR(255),
  secure_flag VARCHAR(10),
  created_by INT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_by INT,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  data_quality_score DECIMAL(3, 2),
  has_validation_errors BOOLEAN DEFAULT 0,
  INDEX idx_voucher_id (voucher_id),
  INDEX idx_collection_date (collection_date),
  INDEX idx_vou_status (vou_status),
  INDEX idx_trust_name (trust_name),
  INDEX idx_agency_allocated (agency_allocated),
  INDEX idx_mode_of_recovery (mode_of_recovery),
  INDEX idx_total_payment (total_payment),
  FULLTEXT INDEX ft_customer_name (customer_name)
);

-- ============================================================================
-- 5. DATA UPLOADS TABLE
-- ============================================================================
CREATE TABLE data_uploads (
  upload_id INT PRIMARY KEY AUTO_INCREMENT,
  user_id INT NOT NULL,
  filename VARCHAR(255) NOT NULL,
  original_filename VARCHAR(255) NOT NULL,
  file_path VARCHAR(500) NOT NULL,
  file_size_bytes BIGINT NOT NULL,
  file_hash VARCHAR(255),
  upload_date DATETIME DEFAULT CURRENT_TIMESTAMP,
  processing_status ENUM('PENDING', 'PROCESSING', 'COMPLETED', 'FAILED', 'REJECTED') DEFAULT 'PENDING',
  processing_started_at DATETIME,
  processing_completed_at DATETIME,
  processing_time_seconds DECIMAL(10, 2),
  rows_total INT DEFAULT 0,
  rows_processed INT DEFAULT 0,
  rows_inserted INT DEFAULT 0,
  rows_updated INT DEFAULT 0,
  rows_skipped INT DEFAULT 0,
  rows_failed INT DEFAULT 0,
  approved_by INT,
  approved_at DATETIME,
  rejection_reason TEXT,
  error_log JSON,
  warning_log JSON,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(user_id),
  FOREIGN KEY (approved_by) REFERENCES users(user_id),
  INDEX idx_user_id (user_id),
  INDEX idx_processing_status (processing_status),
  INDEX idx_upload_date (upload_date),
  INDEX idx_file_hash (file_hash)
);

-- ============================================================================
-- 6. UPLOAD ERRORS TABLE
-- ============================================================================
CREATE TABLE upload_errors (
  error_id INT PRIMARY KEY AUTO_INCREMENT,
  upload_id INT NOT NULL,
  error_row_number INT NOT NULL,
  column_name VARCHAR(100),
  error_type VARCHAR(50),
  error_message TEXT,
  error_severity ENUM('WARNING', 'ERROR', 'CRITICAL') DEFAULT 'ERROR',
  row_data JSON,
  problematic_value TEXT,
  suggested_fix TEXT,
  is_resolved BOOLEAN DEFAULT 0,
  resolved_by INT,
  resolved_at DATETIME,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (upload_id) REFERENCES data_uploads(upload_id),
  FOREIGN KEY (resolved_by) REFERENCES users(user_id),
  INDEX idx_upload_id (upload_id),
  INDEX idx_error_type (error_type),
  INDEX idx_is_resolved (is_resolved)
);

-- ============================================================================
-- 7. DAILY AGGREGATES TABLE
-- ============================================================================
CREATE TABLE daily_aggregates (
  aggregate_id INT PRIMARY KEY AUTO_INCREMENT,
  date DATE NOT NULL UNIQUE,
  total_cases INT DEFAULT 0,
  realized_cases INT DEFAULT 0,
  pending_cases INT DEFAULT 0,
  cancelled_cases INT DEFAULT 0,
  total_collection DECIMAL(15, 2) DEFAULT 0,
  realized_amount DECIMAL(15, 2) DEFAULT 0,
  pending_amount DECIMAL(15, 2) DEFAULT 0,
  avg_collection_amount DECIMAL(15, 2) DEFAULT 0,
  top_mode_of_payment VARCHAR(50),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_date (date)
);

-- ============================================================================
-- 8. AGENCY PERFORMANCE TABLE
-- ============================================================================
CREATE TABLE agency_performance (
  agency_id INT PRIMARY KEY AUTO_INCREMENT,
  agency_name VARCHAR(255) NOT NULL UNIQUE,
  total_collection DECIMAL(15, 2) DEFAULT 0,
  total_cases INT DEFAULT 0,
  realized_cases INT DEFAULT 0,
  avg_collection_per_case DECIMAL(15, 2) DEFAULT 0,
  market_share_percentage DECIMAL(5, 2) DEFAULT 0,
  collection_efficiency_score DECIMAL(3, 2) DEFAULT 0,
  previous_month_collection DECIMAL(15, 2) DEFAULT 0,
  current_month_collection DECIMAL(15, 2) DEFAULT 0,
  mom_growth_percentage DECIMAL(5, 2) DEFAULT 0,
  last_updated DATETIME DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_agency_name (agency_name),
  INDEX idx_market_share (market_share_percentage)
);

-- ============================================================================
-- 9. TRUST PORTFOLIO TABLE
-- ============================================================================
CREATE TABLE trust_portfolio (
  trust_id INT PRIMARY KEY AUTO_INCREMENT,
  trust_name VARCHAR(255) NOT NULL UNIQUE,
  total_collection DECIMAL(15, 2) DEFAULT 0,
  portfolio_cases INT DEFAULT 0,
  realized_cases INT DEFAULT 0,
  portfolio_share_percentage DECIMAL(5, 2) DEFAULT 0,
  concentration_risk_score DECIMAL(3, 2) DEFAULT 0,
  avg_recovery_rate DECIMAL(5, 2) DEFAULT 0,
  legal_collection_amount DECIMAL(15, 2) DEFAULT 0,
  retail_collection_amount DECIMAL(15, 2) DEFAULT 0,
  last_updated DATETIME DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_trust_name (trust_name),
  INDEX idx_portfolio_share (portfolio_share_percentage)
);

-- ============================================================================
-- 10. KPI SNAPSHOTS TABLE
-- ============================================================================
CREATE TABLE kpi_snapshots (
  snapshot_id INT PRIMARY KEY AUTO_INCREMENT,
  snapshot_date DATE NOT NULL,
  snapshot_time TIME NOT NULL,
  total_collection DECIMAL(15, 2),
  total_cases INT,
  realized_cases INT,
  avg_collection DECIMAL(15, 2),
  top_5_agencies_share DECIMAL(5, 2),
  top_5_trusts_share DECIMAL(5, 2),
  mtd_collection DECIMAL(15, 2),
  ytd_collection DECIMAL(15, 2),
  mom_growth DECIMAL(5, 2),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_snapshot_date (snapshot_date),
  UNIQUE KEY unique_snapshot (snapshot_date, snapshot_time)
);

-- ============================================================================
-- 11. AUDIT LOG TABLE
-- ============================================================================
CREATE TABLE audit_log (
  log_id INT PRIMARY KEY AUTO_INCREMENT,
  user_id INT,
  action_type VARCHAR(50),
  entity_type VARCHAR(50),
  entity_id INT,
  action_description TEXT,
  old_values JSON,
  new_values JSON,
  ip_address VARCHAR(45),
  user_agent TEXT,
  timestamp DATETIME DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(user_id),
  INDEX idx_user_id (user_id),
  INDEX idx_timestamp (timestamp),
  INDEX idx_action_type (action_type)
);
