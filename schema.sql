CREATE TABLE customer (
    customer_id  NUMBER PRIMARY KEY,
    f_name       VARCHAR2(50)  NOT NULL,
    l_name       VARCHAR2(50)  NOT NULL,
    email        VARCHAR2(100) UNIQUE NOT NULL,
    country      VARCHAR2(50),
    balance      NUMBER(10, 2) DEFAULT 0,
    password     VARCHAR2(255) NOT NULL,
    CONSTRAINT chk_customer_balance CHECK (balance >= 0),
    CONSTRAINT chk_email_format     CHECK (email LIKE '%@%.%')
);

CREATE TABLE subscription (
    sub_id       NUMBER PRIMARY KEY,
    sub_name     VARCHAR2(100) NOT NULL,
    status       VARCHAR2(20)  DEFAULT 'Active',
    start_date   DATE          DEFAULT SYSDATE,
    customer_id  NUMBER        NOT NULL,
    CONSTRAINT fk_sub_customer FOREIGN KEY (customer_id)
        REFERENCES customer (customer_id),
    CONSTRAINT chk_sub_status CHECK (status IN ('Active', 'Suspended', 'Cancelled'))
);

CREATE TABLE invoices (
    sub_id         NUMBER,
    invoice_num    NUMBER,
    billing_month  DATE          NOT NULL,
    total_amount   NUMBER(10, 2) NOT NULL,
    CONSTRAINT pk_invoices PRIMARY KEY (sub_id, invoice_num),
    CONSTRAINT fk_invoice_sub FOREIGN KEY (sub_id)
        REFERENCES subscription (sub_id) ON DELETE CASCADE,
    CONSTRAINT chk_invoice_amount CHECK (total_amount >= 0)
);

CREATE TABLE resource_group (
    rg_id    NUMBER PRIMARY KEY,
    rg_name  VARCHAR2(100) NOT NULL,
    region   VARCHAR2(50)  NOT NULL,
    sub_id   NUMBER        NOT NULL,
    CONSTRAINT fk_rg_sub FOREIGN KEY (sub_id)
        REFERENCES subscription (sub_id)
);

CREATE TABLE resource_instance (
    instance_id    NUMBER PRIMARY KEY,
    instance_name  VARCHAR2(100) NOT NULL,
    creation_date  DATE          DEFAULT SYSDATE,
    rg_id          NUMBER        NOT NULL,
    CONSTRAINT fk_instance_rg FOREIGN KEY (rg_id)
        REFERENCES resource_group (rg_id)
);

CREATE TABLE monitoring (
    instance_id   NUMBER,
    log_id        NUMBER,
    log_time      DATE DEFAULT SYSDATE,  
    cpu_usage     NUMBER(5, 2),
    memory_usage  NUMBER(5, 2),
    CONSTRAINT pk_monitoring PRIMARY KEY (instance_id, log_id),
    CONSTRAINT fk_monitor_instance FOREIGN KEY (instance_id)
        REFERENCES resource_instance (instance_id) ON DELETE CASCADE,
    CONSTRAINT chk_cpu_usage    CHECK (cpu_usage BETWEEN 0 AND 100),
    CONSTRAINT chk_memory_usage CHECK (memory_usage BETWEEN 0 AND 100)
);

CREATE TABLE backups (
    instance_id  NUMBER,
    back_id      NUMBER,
    backup_size  NUMBER(10, 2),         
    status       VARCHAR2(20) DEFAULT 'Completed',
    backup_date  DATE         DEFAULT SYSDATE,
    CONSTRAINT pk_backups PRIMARY KEY (instance_id, back_id),
    CONSTRAINT fk_backup_instance FOREIGN KEY (instance_id)
        REFERENCES resource_instance (instance_id) ON DELETE CASCADE,
    CONSTRAINT chk_backup_size   CHECK (backup_size > 0),
    CONSTRAINT chk_backup_status CHECK (status IN ('Completed', 'Failed', 'In Progress'))
);

CREATE TABLE service (
    service_id      NUMBER PRIMARY KEY,
    service_name    VARCHAR2(100) NOT NULL,
    category        VARCHAR2(20)  NOT NULL,
    price_per_unit  NUMBER(10, 4) NOT NULL,
    CONSTRAINT chk_service_price    CHECK (price_per_unit >= 0),
    CONSTRAINT chk_service_category CHECK (category IN ('Storage', 'Compute'))
);

CREATE TABLE storage (
    service_id    NUMBER PRIMARY KEY,
    storage_type  VARCHAR2(20) NOT NULL,
    max_size      NUMBER       NOT NULL, 
    CONSTRAINT fk_storage_service FOREIGN KEY (service_id)
        REFERENCES service (service_id) ON DELETE CASCADE,
    CONSTRAINT chk_storage_type CHECK (storage_type IN ('SSD', 'HDD', 'Blob', 'File')),
    CONSTRAINT chk_max_size     CHECK (max_size > 0)
);

CREATE TABLE computer (
    service_id    NUMBER PRIMARY KEY,
    ram_size      NUMBER NOT NULL,      
    vcpu_counter  NUMBER NOT NULL,
    CONSTRAINT fk_computer_service FOREIGN KEY (service_id)
        REFERENCES service (service_id) ON DELETE CASCADE,
    CONSTRAINT chk_ram_size  CHECK (ram_size > 0),
    CONSTRAINT chk_vcpu      CHECK (vcpu_counter > 0)
);

CREATE TABLE instance_services (
    instance_id  NUMBER,
    service_id   NUMBER,
    CONSTRAINT pk_instance_services PRIMARY KEY (instance_id, service_id),
    CONSTRAINT fk_is_instance FOREIGN KEY (instance_id)
        REFERENCES resource_instance (instance_id) ON DELETE CASCADE,
    CONSTRAINT fk_is_service FOREIGN KEY (service_id)
        REFERENCES service (service_id) ON DELETE CASCADE
);
