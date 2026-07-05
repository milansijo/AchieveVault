-- Add department column to student_groups table
ALTER TABLE student_groups ADD COLUMN department VARCHAR(100) AFTER institution;
