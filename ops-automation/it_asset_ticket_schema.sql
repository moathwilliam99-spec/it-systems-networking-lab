-- IT Hardware Asset and Support Ticket Tracking Schema
-- Compatible with MySQL 8+ and SQLite 3 (using standard integer primary keys)

CREATE TABLE employees (
    employee_id INTEGER PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(120) NOT NULL UNIQUE,
    department VARCHAR(60) NOT NULL
);

CREATE TABLE assets (
    asset_id INTEGER PRIMARY KEY,
    asset_tag VARCHAR(30) NOT NULL UNIQUE,
    asset_type VARCHAR(40) NOT NULL,
    model VARCHAR(100) NOT NULL,
    serial_number VARCHAR(80) NOT NULL UNIQUE,
    status VARCHAR(30) NOT NULL,
    warranty_expiration DATE NOT NULL,
    assigned_employee_id INTEGER,
    FOREIGN KEY (assigned_employee_id) REFERENCES employees(employee_id)
);

CREATE TABLE tickets (
    ticket_id INTEGER PRIMARY KEY,
    title VARCHAR(150) NOT NULL,
    category VARCHAR(50) NOT NULL,
    priority VARCHAR(20) NOT NULL,
    status VARCHAR(30) NOT NULL,
    created_at DATE NOT NULL,
    resolved_at DATE,
    requester_id INTEGER NOT NULL,
    asset_id INTEGER,
    FOREIGN KEY (requester_id) REFERENCES employees(employee_id),
    FOREIGN KEY (asset_id) REFERENCES assets(asset_id)
);

CREATE TABLE ticket_updates (
    update_id INTEGER PRIMARY KEY,
    ticket_id INTEGER NOT NULL,
    updated_by VARCHAR(80) NOT NULL,
    note VARCHAR(255) NOT NULL,
    updated_at DATE NOT NULL,
    FOREIGN KEY (ticket_id) REFERENCES tickets(ticket_id)
);

-- Seed Data
INSERT INTO employees (employee_id, full_name, email, department) VALUES
(1, 'Jordan Doe', 'jdoe@corp.lab', 'IT Support'),
(2, 'Alex Smith', 'asmith@corp.lab', 'Finance'),
(3, 'Taylor Reed', 'treed@corp.lab', 'Operations'),
(4, 'Morgan Lee', 'mlee@corp.lab', 'Engineering');

INSERT INTO assets (asset_id, asset_tag, asset_type, model, serial_number, status, warranty_expiration, assigned_employee_id) VALUES
(101, 'IT-LT-0101', 'Laptop', 'Dell Latitude 5440', 'SN-DL5440-001', 'Assigned', '2027-08-15', 2),
(102, 'IT-LT-0102', 'Laptop', 'Lenovo ThinkPad T14', 'SN-LNT14-002', 'Assigned', '2026-12-31', 3),
(103, 'IT-DT-0103', 'Workstation', 'HP ProDesk 600 G9', 'SN-HP600-003', 'Assigned', '2027-05-01', 4),
(104, 'IT-LT-0104', 'Laptop', 'Dell Latitude 5440', 'SN-DL5440-004', 'In Stock', '2028-01-20', NULL);

INSERT INTO tickets (ticket_id, title, category, priority, status, created_at, resolved_at, requester_id, asset_id) VALUES
(1001, 'VPN client fails DNS resolution for corp.lab', 'Networking', 'High', 'Open', '2026-11-08', NULL, 2, 101),
(1002, 'Account locked after password change', 'Identity / AD', 'Medium', 'Resolved', '2026-11-09', '2026-11-09', 3, 102),
(1003, 'Secondary monitor flickering on docking station', 'Hardware', 'Low', 'In Progress', '2026-11-10', NULL, 4, 103),
(1004, 'Request spare laptop setup for new hire', 'Provisioning', 'Medium', 'Open', '2026-11-11', NULL, 1, 104);

INSERT INTO ticket_updates (update_id, ticket_id, updated_by, note, updated_at) VALUES
(1, 1001, 'Tier1-Tech', 'Verified split-DNS settings; escalating DNS forwarder check.', '2026-11-08'),
(2, 1002, 'Tier1-Tech', 'Cleared cached credentials and unlocked AD account.', '2026-11-09'),
(3, 1003, 'Tier1-Tech', 'Ordered replacement DisplayPort cable for testing.', '2026-11-10');

-- Operational Queries

-- 1. List open and in-progress tickets with requester and assigned asset details
SELECT t.ticket_id, t.priority, t.status, t.title,
       e.full_name AS requester, e.department,
       a.asset_tag, a.model
FROM tickets AS t
JOIN employees AS e ON t.requester_id = e.employee_id
LEFT JOIN assets AS a ON t.asset_id = a.asset_id
WHERE t.status IN ('Open', 'In Progress')
ORDER BY t.created_at ASC;

-- 2. Count tickets grouped by status and priority
SELECT status, priority, COUNT(*) AS ticket_count
FROM tickets
GROUP BY status, priority
ORDER BY status, priority;

-- 3. Inventory check: unassigned hardware ready for deployment
SELECT asset_id, asset_tag, asset_type, model, warranty_expiration
FROM assets
WHERE assigned_employee_id IS NULL
  AND status = 'In Stock';

-- 4. Assets with warranties expiring before 2027-07-01
SELECT a.asset_tag, a.model, a.warranty_expiration, e.full_name AS assigned_to
FROM assets AS a
LEFT JOIN employees AS e ON a.assigned_employee_id = e.employee_id
WHERE a.warranty_expiration < '2027-07-01'
ORDER BY a.warranty_expiration ASC;
