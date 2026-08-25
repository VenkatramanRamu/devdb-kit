-- Enrol the students into courses at their own school.
INSERT INTO enrolments (course_id, student_id, status) VALUES
  (1, 3, 'active'),      -- Maya  -> Year 7 Maths
  (2, 3, 'active'),      -- Maya  -> Year 7 English
  (1, 4, 'active'),      -- Ben   -> Year 7 Maths
  (2, 4, 'completed'),   -- Ben   -> Year 7 English
  (3, 6, 'active');      -- Leo   -> GCSE Foundation Maths
