-- One admin, one teacher and two students for school 1, plus a teacher and a
-- student for school 2. Enough to exercise every foreign key.
--
-- password_hash just needs a non-null value for the demo. These are demo rows,
-- not real accounts, so there is no password behind them.
INSERT INTO users (id, school_id, role, full_name, email, password_hash) VALUES
  (1, 1, 'admin',   'Asha Kapoor',   'asha.admin@riverside.example',      'demo-no-login'),
  (2, 1, 'teacher', 'Tom Wright',    'tom.teacher@riverside.example',     'demo-no-login'),
  (3, 1, 'student', 'Maya Lawson',   'maya.student@riverside.example',    'demo-no-login'),
  (4, 1, 'student', 'Ben Carter',    'ben.student@riverside.example',     'demo-no-login'),
  (5, 2, 'teacher', 'Grace Okafor',  'grace.teacher@harbourview.example', 'demo-no-login'),
  (6, 2, 'student', 'Leo Zhang',     'leo.student@harbourview.example',   'demo-no-login');
