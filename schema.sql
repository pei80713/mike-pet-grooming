PRAGMA foreign_keys = ON;

CREATE TABLE IF NOT EXISTS admin_users (
  id TEXT PRIMARY KEY,
  google_sub TEXT NOT NULL UNIQUE,
  email TEXT NOT NULL UNIQUE,
  display_name TEXT,
  is_active INTEGER NOT NULL DEFAULT 1,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  last_login_at TEXT
);

CREATE TABLE IF NOT EXISTS customers (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  phone TEXT NOT NULL,
  line_user_id TEXT UNIQUE,
  line_display_name TEXT,
  line_id_text TEXT,
  email TEXT,
  is_blocked_online_booking INTEGER NOT NULL DEFAULT 0,
  internal_note TEXT,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX IF NOT EXISTS idx_customers_phone ON customers(phone);

CREATE TABLE IF NOT EXISTS pets (
  id TEXT PRIMARY KEY,
  customer_id TEXT NOT NULL REFERENCES customers(id),
  name TEXT NOT NULL,
  species TEXT NOT NULL DEFAULT 'dog',
  breed TEXT,
  birth_date TEXT,
  age_note TEXT,
  sex TEXT NOT NULL CHECK (sex IN ('male','female')),
  neutered INTEGER NOT NULL CHECK (neutered IN (0,1)),
  owner_reported_weight_kg REAL NOT NULL,
  confirmed_weight_kg REAL,
  owner_reported_size TEXT CHECK (owner_reported_size IN ('small','medium','large')),
  confirmed_size TEXT CHECK (confirmed_size IN ('small','medium','large')),
  coat_volume_reported TEXT CHECK (coat_volume_reported IN ('low','normal','heavy')),
  coat_volume_confirmed TEXT CHECK (coat_volume_confirmed IN ('low','normal','heavy')),
  health_issue_flag INTEGER NOT NULL DEFAULT 0,
  health_issue_note TEXT,
  skin_issue_flag INTEGER NOT NULL DEFAULT 0,
  skin_issue_note TEXT,
  bite_history_flag INTEGER NOT NULL DEFAULT 0,
  bite_history_note TEXT,
  parasite_level TEXT NOT NULL CHECK (parasite_level IN ('none','low','medium','heavy','unknown')),
  ear_issue_flag INTEGER NOT NULL DEFAULT 0,
  ear_issue_note TEXT,
  grooming_bad_experience_note TEXT,
  first_visit_declared INTEGER NOT NULL DEFAULT 1,
  internal_behavior_note TEXT,
  internal_grooming_restrictions TEXT,
  internal_eye_note TEXT,
  internal_infectious_disease_note TEXT,
  internal_medication_note TEXT,
  internal_fear_note TEXT,
  internal_note TEXT,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX IF NOT EXISTS idx_pets_customer ON pets(customer_id);

CREATE TABLE IF NOT EXISTS pet_photos (
  id TEXT PRIMARY KEY,
  pet_id TEXT NOT NULL REFERENCES pets(id),
  object_key TEXT NOT NULL,
  photo_type TEXT NOT NULL CHECK (photo_type IN ('profile','booking','before','after','condition')),
  uploaded_by TEXT NOT NULL CHECK (uploaded_by IN ('customer','admin')),
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS services (
  id TEXT PRIMARY KEY,
  code TEXT NOT NULL UNIQUE,
  name TEXT NOT NULL,
  is_active INTEGER NOT NULL DEFAULT 1,
  display_order INTEGER NOT NULL DEFAULT 0
);
INSERT OR IGNORE INTO services (id, code, name, display_order) VALUES
 ('svc_bath_basic','bath_basic','洗澡＋基礎美容',1),
 ('svc_full_groom','full_groom','全身剪毛大美容',2);

CREATE TABLE IF NOT EXISTS service_duration_rules (
  id TEXT PRIMARY KEY,
  service_code TEXT NOT NULL REFERENCES services(code),
  dog_size TEXT NOT NULL CHECK (dog_size IN ('small','medium','large')),
  coat_volume TEXT NOT NULL CHECK (coat_volume IN ('low','normal','heavy')),
  duration_minutes INTEGER NOT NULL CHECK (duration_minutes > 0),
  UNIQUE(service_code, dog_size, coat_volume)
);
INSERT OR IGNORE INTO service_duration_rules (id,service_code,dog_size,coat_volume,duration_minutes) VALUES
 ('dur01','bath_basic','small','low',75),
 ('dur02','bath_basic','small','normal',90),
 ('dur03','bath_basic','small','heavy',105),
 ('dur04','full_groom','small','low',90),
 ('dur05','full_groom','small','normal',120),
 ('dur06','full_groom','small','heavy',150),
 ('dur07','bath_basic','medium','low',120),
 ('dur08','bath_basic','medium','normal',150),
 ('dur09','bath_basic','medium','heavy',195),
 ('dur10','full_groom','medium','low',150),
 ('dur11','full_groom','medium','normal',180),
 ('dur12','full_groom','medium','heavy',210),
 ('dur13','bath_basic','large','low',165),
 ('dur14','bath_basic','large','normal',180),
 ('dur15','bath_basic','large','heavy',180),
 ('dur16','full_groom','large','low',210),
 ('dur17','full_groom','large','normal',240),
 ('dur18','full_groom','large','heavy',270);

CREATE TABLE IF NOT EXISTS business_hours (
  id TEXT PRIMARY KEY,
  weekday INTEGER NOT NULL CHECK (weekday BETWEEN 0 AND 6),
  is_open INTEGER NOT NULL DEFAULT 1,
  open_time TEXT,
  close_time TEXT,
  UNIQUE(weekday)
);

CREATE TABLE IF NOT EXISTS daily_capacity (
  id TEXT PRIMARY KEY,
  capacity_date TEXT NOT NULL UNIQUE,
  max_pets INTEGER NOT NULL CHECK (max_pets >= 0),
  note TEXT,
  updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS booking_start_slots (
  id TEXT PRIMARY KEY,
  slot_date TEXT NOT NULL,
  start_time TEXT NOT NULL,
  is_open INTEGER NOT NULL DEFAULT 1,
  admin_note TEXT,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE(slot_date,start_time)
);
CREATE INDEX IF NOT EXISTS idx_booking_slots_date ON booking_start_slots(slot_date,is_open);

CREATE TABLE IF NOT EXISTS blocked_periods (
  id TEXT PRIMARY KEY,
  starts_at TEXT NOT NULL,
  ends_at TEXT NOT NULL,
  reason TEXT,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS bookings (
  id TEXT PRIMARY KEY,
  customer_id TEXT NOT NULL REFERENCES customers(id),
  pet_id TEXT NOT NULL REFERENCES pets(id),
  service_code TEXT NOT NULL REFERENCES services(code),
  booking_source TEXT NOT NULL CHECK (booking_source IN ('website','line','shop_phone','mobile_phone','admin')),
  requested_date TEXT NOT NULL,
  requested_start_time TEXT NOT NULL,
  scheduled_start_at TEXT,
  scheduled_end_at TEXT,
  service_duration_minutes INTEGER NOT NULL,
  buffer_minutes INTEGER NOT NULL DEFAULT 15,
  reserved_duration_minutes INTEGER NOT NULL,
  coat_volume_snapshot TEXT,
  size_snapshot TEXT,
  requested_pickup_time TEXT,
  customer_note TEXT,
  status TEXT NOT NULL CHECK (status IN ('pending','confirmed','rejected','cancelled','completed','no_show')),
  admin_note TEXT,
  requested_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  confirmed_at TEXT,
  cancelled_at TEXT,
  completed_at TEXT,
  no_show_marked_at TEXT,
  expires_at TEXT,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX IF NOT EXISTS idx_bookings_date_status ON bookings(requested_date,status);
CREATE INDEX IF NOT EXISTS idx_bookings_customer ON bookings(customer_id,created_at);
CREATE INDEX IF NOT EXISTS idx_bookings_pet ON bookings(pet_id,created_at);

CREATE TABLE IF NOT EXISTS booking_access_tokens (
  id TEXT PRIMARY KEY,
  booking_id TEXT NOT NULL REFERENCES bookings(id),
  token_hash TEXT NOT NULL UNIQUE,
  expires_at TEXT,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS booking_status_history (
  id TEXT PRIMARY KEY,
  booking_id TEXT NOT NULL REFERENCES bookings(id),
  old_status TEXT,
  new_status TEXT NOT NULL,
  changed_by TEXT NOT NULL CHECK (changed_by IN ('customer','admin','system')),
  note TEXT,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS grooming_records (
  id TEXT PRIMARY KEY,
  booking_id TEXT NOT NULL UNIQUE REFERENCES bookings(id),
  pet_id TEXT NOT NULL REFERENCES pets(id),
  customer_id TEXT NOT NULL REFERENCES customers(id),
  actual_start_at TEXT,
  actual_end_at TEXT,
  actual_duration_minutes INTEGER,
  coat_condition_note TEXT,
  skin_condition_note TEXT,
  parasite_condition_note TEXT,
  ear_condition_note TEXT,
  behavior_note TEXT,
  grooming_result_note TEXT,
  next_visit_suggestion TEXT,
  created_by TEXT NOT NULL,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS grooming_record_photos (
  id TEXT PRIMARY KEY,
  grooming_record_id TEXT NOT NULL REFERENCES grooming_records(id),
  object_key TEXT NOT NULL,
  photo_type TEXT NOT NULL CHECK (photo_type IN ('before','after')),
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS orders (
  id TEXT PRIMARY KEY,
  booking_id TEXT NOT NULL UNIQUE REFERENCES bookings(id),
  customer_id TEXT NOT NULL REFERENCES customers(id),
  pet_id TEXT NOT NULL REFERENCES pets(id),
  subtotal_amount INTEGER NOT NULL DEFAULT 0,
  discount_amount INTEGER NOT NULL DEFAULT 0,
  total_amount INTEGER NOT NULL DEFAULT 0,
  paid_amount INTEGER NOT NULL DEFAULT 0,
  payment_status TEXT NOT NULL CHECK (payment_status IN ('unpaid','partial','paid')),
  completed_at TEXT,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS payments (
  id TEXT PRIMARY KEY,
  order_id TEXT NOT NULL REFERENCES orders(id),
  amount INTEGER NOT NULL CHECK (amount > 0),
  payment_method TEXT NOT NULL CHECK (payment_method IN ('cash','bank_transfer')),
  paid_at TEXT NOT NULL,
  note TEXT,
  recorded_by TEXT NOT NULL,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX IF NOT EXISTS idx_payments_order ON payments(order_id);

CREATE TABLE IF NOT EXISTS notification_logs (
  id TEXT PRIMARY KEY,
  recipient_type TEXT NOT NULL CHECK (recipient_type IN ('admin','customer')),
  recipient_id TEXT NOT NULL,
  channel TEXT NOT NULL CHECK (channel IN ('line','web','sms')),
  event_type TEXT NOT NULL,
  payload_json TEXT NOT NULL,
  delivery_status TEXT NOT NULL DEFAULT 'queued' CHECK (delivery_status IN ('queued','sent','failed','skipped')),
  provider_message_id TEXT,
  error_message TEXT,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  sent_at TEXT
);

CREATE TABLE IF NOT EXISTS app_settings (
  key TEXT PRIMARY KEY,
  value_json TEXT NOT NULL,
  updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
