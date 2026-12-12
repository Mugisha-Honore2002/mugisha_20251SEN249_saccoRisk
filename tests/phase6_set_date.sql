-- Name: Mugisha Honore
-- Student ID: 20251SEN249
-- Group: B
-- Project: SACCO Micro-Loan Repayment and Arrears Early-Warning Monitor
-- Phase VI test helper: choose the date the rule pretends it is. RUN AS: mugisha_admin (SQL Developer).
-- Select ONE of the four UPDATE lines, run it with Ctrl+Enter, then COMMIT. Only the admin can change this setting.
-- 2026-12-14 is a Monday, 2026-12-12 a Saturday, 2026-12-26 a Saturday that is a public holiday (Boxing Day).

-- UPDATE app_config SET config_value = '2026-12-14' WHERE config_key = 'SIMULATED_DATE';   -- WEEKDAY test
-- UPDATE app_config SET config_value = '2026-12-12' WHERE config_key = 'SIMULATED_DATE';   -- WEEKEND test
-- UPDATE app_config SET config_value = '2026-12-26' WHERE config_key = 'SIMULATED_DATE';   -- HOLIDAY test
-- UPDATE app_config SET config_value = 'NONE'       WHERE config_key = 'SIMULATED_DATE';   -- back to the real date (do this at the end)
-- COMMIT;

SELECT config_value AS simulated_date, fnc_check_date AS rule_checks_this_date, fnc_day_restriction AS restriction
  FROM app_config WHERE config_key = 'SIMULATED_DATE';
