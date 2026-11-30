-- Usuario de solo lectura para ingesta de esquema (CodeMapping Fase 3 - KalliCode)
CREATE USER IF NOT EXISTS 'kallicode_ro'@'%' IDENTIFIED BY 'kc_readonly_pass';
GRANT SELECT ON ferramas_db.* TO 'kallicode_ro'@'%';
FLUSH PRIVILEGES;
