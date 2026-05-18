CREATE DATABASE GestorEscolarNivelSuperior;
USE GestorEscolarNivelSuperior;

-- Tabla que almacena los alumnos
CREATE TABLE alumnos (
    numero_cuenta VARCHAR(20) PRIMARY KEY,
    nombres VARCHAR(50),
    apellido_paterno VARCHAR(50),
    apellido_materno VARCHAR(50),
    grupo VARCHAR(10),
    licenciatura VARCHAR(50),
    semestre INT,
    promedio DECIMAL(4,2),
    fecha_ingreso DATE
);

-- Tabla que almacena los alumnos eliminados
CREATE TABLE alumnos_eliminados (
    numero_cuenta VARCHAR(20) PRIMARY KEY,
    nombres VARCHAR(50),
    apellido_paterno VARCHAR(50),
    apellido_materno VARCHAR(50),
    grupo VARCHAR(10),
    licenciatura VARCHAR(50),
    semestre INT,
    promedio DECIMAL(4,2),
    fecha_ingreso DATE,
    fecha_eliminacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Tabla que almacena a los alumnos restaurados 
CREATE TABLE alumnos_restaurados (
    id_restauracion INT AUTO_INCREMENT PRIMARY KEY,
    numero_cuenta VARCHAR(20),
    fecha_restauracion TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Trigger que copia la información de un alumno eliminado 
DELIMITER //
CREATE TRIGGER trg_alumnos_eliminados
AFTER DELETE ON alumnos
FOR EACH ROW
BEGIN
    INSERT INTO alumnos_eliminados (numero_cuenta, nombres, apellido_paterno, apellido_materno, grupo, licenciatura, semestre, promedio, fecha_ingreso)
    VALUES (OLD.numero_cuenta, OLD.nombres, OLD.apellido_paterno, OLD.apellido_materno, OLD.grupo, OLD.licenciatura, OLD.semestre, OLD.promedio, OLD.fecha_ingreso);
END;
//
DELIMITER ;

-- Procedimiento almacenado que restaura un alumno eliminado 
CALL sp_restaurar_alumno('2326693');
DELIMITER //
CREATE PROCEDURE sp_restaurar_alumno(IN p_numero_cuenta VARCHAR(20))
BEGIN
    -- 1. Regresar el alumno a la tabla principal
    INSERT INTO alumnos (numero_cuenta, nombres, apellido_paterno, apellido_materno, grupo, licenciatura, semestre, promedio, fecha_ingreso)
    SELECT numero_cuenta, nombres, apellido_paterno, apellido_materno, grupo, licenciatura, semestre, promedio, fecha_ingreso
    FROM alumnos_eliminados WHERE numero_cuenta = p_numero_cuenta;

    -- 2. Eliminarlo de la tabla de eliminados
    DELETE FROM alumnos_eliminados WHERE numero_cuenta = p_numero_cuenta;

    -- 3. Registrar el movimiento en la tabla de restaurados
    INSERT INTO alumnos_restaurados (numero_cuenta) VALUES (p_numero_cuenta);
END;
//
DELIMITER ;

-- Consultar tablas 
SELECT * FROM alumnos;
SELECT * FROM alumnos_eliminados;
SELECT * FROM alumnos_restaurados;
SELECT * FROM alumnos WHERE licenciatura = 'ICO';
SELECT * FROM alumnos WHERE numero_cuenta = '2326693';
SELECT * FROM alumnos WHERE semestre = 6;