-- ✅ Habilitar compatibilidad GUID

---------------------------------------------------------
-- 1️⃣ TABLA: instituciones
---------------------------------------------------------
CREATE TABLE instituciones (
  id UNIQUEIDENTIFIER NOT NULL DEFAULT NEWID(),
  nombre VARCHAR(255) NOT NULL,
  codigo VARCHAR(255) NOT NULL UNIQUE,
  direccion TEXT,
  telefono VARCHAR(255),
  correo_electronico VARCHAR(255),
  url_logotipo TEXT,
  estado_suscripcion VARCHAR(50) DEFAULT 'activo',
  creado_en DATETIME2 DEFAULT SYSDATETIME(),
  CONSTRAINT instituciones_pkey PRIMARY KEY (id)
);

---------------------------------------------------------
-- 2️⃣ TABLA: usuarios
---------------------------------------------------------
CREATE TABLE usuarios (
  id UNIQUEIDENTIFIER NOT NULL,
  institution_id UNIQUEIDENTIFIER,
  email VARCHAR(255) NOT NULL UNIQUE,
  role VARCHAR(50) NOT NULL CHECK (role IN ('student','teacher','admin')),
  name VARCHAR(255) NOT NULL,
  created_at DATETIME2 DEFAULT SYSDATETIME(),
  CONSTRAINT usuarios_pkey PRIMARY KEY (id),
  CONSTRAINT usuarios_institution_id_fkey FOREIGN KEY (institution_id)
      REFERENCES instituciones(id)
);

---------------------------------------------------------
-- 3️⃣ TABLA: profesores
---------------------------------------------------------
CREATE TABLE profesores (
  id UNIQUEIDENTIFIER NOT NULL DEFAULT NEWID(),
  user_id UNIQUEIDENTIFIER,
  institution_id UNIQUEIDENTIFIER,
  codigo_profesor VARCHAR(255) NOT NULL UNIQUE,
  telefono VARCHAR(255),
  fecha_contratacion DATE DEFAULT GETDATE(),
  created_at DATETIME2 DEFAULT SYSDATETIME(),
  CONSTRAINT profesores_pkey PRIMARY KEY (id),
  CONSTRAINT profesores_user_id_fkey FOREIGN KEY (user_id) REFERENCES usuarios(id),
  CONSTRAINT profesores_institution_id_fkey FOREIGN KEY (institution_id) REFERENCES instituciones(id)
);

---------------------------------------------------------
-- 4️⃣ TABLA: estudiantes
---------------------------------------------------------
CREATE TABLE estudiantes (
  id UNIQUEIDENTIFIER NOT NULL DEFAULT NEWID(),
  user_id UNIQUEIDENTIFIER,
  institution_id UNIQUEIDENTIFIER,
  codigo_estudiante VARCHAR(255) NOT NULL UNIQUE,
  grado VARCHAR(255),
  seccion VARCHAR(255),
  telefono VARCHAR(255),
  contacto_padres VARCHAR(255),
  fecha_inscripcion DATE DEFAULT GETDATE(),
  estado VARCHAR(50) DEFAULT 'activo',
  created_at DATETIME2 DEFAULT SYSDATETIME(),
  CONSTRAINT estudiantes_pkey PRIMARY KEY (id),
  CONSTRAINT estudiantes_user_id_fkey FOREIGN KEY (user_id) REFERENCES usuarios(id),
  CONSTRAINT estudiantes_institution_id_fkey FOREIGN KEY (institution_id) REFERENCES instituciones(id)
);

---------------------------------------------------------
-- 5️⃣ TABLA: asistencia
---------------------------------------------------------
CREATE TABLE asistencia (
  id UNIQUEIDENTIFIER NOT NULL DEFAULT NEWID(),
  estudiante_id UNIQUEIDENTIFIER,
  profesor_id UNIQUEIDENTIFIER,
  institution_id UNIQUEIDENTIFIER,
  fecha DATE NOT NULL DEFAULT GETDATE(),
  hora_entrada TIME,
  hora_salida TIME,
  estado VARCHAR(50) NOT NULL CHECK (estado IN ('presente','ausente','tarde','justificado')),
  notas TEXT,
  creado_en DATETIME2 DEFAULT SYSDATETIME(),
  CONSTRAINT asistencia_pkey PRIMARY KEY (id),
  CONSTRAINT asistencia_estudiante_id_fkey FOREIGN KEY (estudiante_id) REFERENCES estudiantes(id),
  CONSTRAINT asistencia_profesor_id_fkey FOREIGN KEY (profesor_id) REFERENCES profesores(id),
  CONSTRAINT asistencia_institution_id_fkey FOREIGN KEY (institution_id) REFERENCES instituciones(id)
);

---------------------------------------------------------
-- 6️⃣ TABLA: historial_asistencia
---------------------------------------------------------
CREATE TABLE historial_asistencia (
  id UNIQUEIDENTIFIER NOT NULL DEFAULT NEWID(),
  asistencia_id UNIQUEIDENTIFIER,
  modificado_por UNIQUEIDENTIFIER,
  estado_anterior VARCHAR(50),
  nuevo_estado VARCHAR(50),
  entrada_anterior TIME,
  nueva_entrada TIME,
  salida_anterior TIME,
  nueva_salida TIME,
  motivo_cambio TEXT,
  modificado_en DATETIME2 DEFAULT SYSDATETIME(),
  CONSTRAINT historial_asistencia_pkey PRIMARY KEY (id),
  CONSTRAINT historial_asistencia_asistencia_id_fkey FOREIGN KEY (asistencia_id) REFERENCES asistencia(id),
  CONSTRAINT historial_asistencia_modificado_por_fkey FOREIGN KEY (modificado_por) REFERENCES usuarios(id)
);

---------------------------------------------------------
-- 7️⃣ TABLA: mensajes
---------------------------------------------------------
CREATE TABLE mensajes (
  id UNIQUEIDENTIFIER NOT NULL DEFAULT NEWID(),
  profesor_id UNIQUEIDENTIFIER,
  institution_id UNIQUEIDENTIFIER,
  titulo VARCHAR(255) NOT NULL,
  contenido TEXT NOT NULL,
  tipo_mensaje VARCHAR(50) CHECK (tipo_mensaje IN ('anuncio','material','general')),
  grado_objetivo VARCHAR(255),
  seccion_objetivo VARCHAR(255),
  creado_en DATETIME2 DEFAULT SYSDATETIME(),
  CONSTRAINT mensajes_pkey PRIMARY KEY (id),
  CONSTRAINT mensajes_profesor_id_fkey FOREIGN KEY (profesor_id) REFERENCES profesores(id),
  CONSTRAINT mensajes_institution_id_fkey FOREIGN KEY (institution_id) REFERENCES instituciones(id)
);

---------------------------------------------------------
-- 8️⃣ TABLA: archivos_adjuntos_mensajes
---------------------------------------------------------
CREATE TABLE archivos_adjuntos_mensajes (
  id UNIQUEIDENTIFIER NOT NULL DEFAULT NEWID(),
  mensaje_id UNIQUEIDENTIFIER,
  nombre_archivo VARCHAR(255) NOT NULL,
  url_archivo TEXT NOT NULL,
  tipo_archivo VARCHAR(255),
  tamano_archivo INT,
  cargado_en DATETIME2 DEFAULT SYSDATETIME(),
  CONSTRAINT archivos_adjuntos_mensajes_pkey PRIMARY KEY (id),
  CONSTRAINT archivos_adjuntos_mensajes_mensaje_id_fkey FOREIGN KEY (mensaje_id) REFERENCES mensajes(id)
);

---------------------------------------------------------
-- 9️⃣ TABLA: eventos_calendario
---------------------------------------------------------
CREATE TABLE eventos_calendario (
  id UNIQUEIDENTIFIER NOT NULL DEFAULT NEWID(),
  profesor_id UNIQUEIDENTIFIER,
  institution_id UNIQUEIDENTIFIER,
  titulo VARCHAR(255) NOT NULL,
  descripcion TEXT,
  fecha_evento DATE NOT NULL,
  tipo_evento VARCHAR(50) CHECK (tipo_evento IN ('examen','reunion','vacaciones','actividad')),
  grado_objetivo VARCHAR(255),
  seccion_objetivo VARCHAR(255),
  creado_en DATETIME2 DEFAULT SYSDATETIME(),
  CONSTRAINT eventos_calendario_pkey PRIMARY KEY (id),
  CONSTRAINT eventos_calendario_profesor_id_fkey FOREIGN KEY (profesor_id) REFERENCES profesores(id),
  CONSTRAINT eventos_calendario_institution_id_fkey FOREIGN KEY (institution_id) REFERENCES instituciones(id)
);

---------------------------------------------------------
-- 🔟 TABLA: pagos
---------------------------------------------------------
CREATE TABLE pagos (
  id UNIQUEIDENTIFIER NOT NULL DEFAULT NEWID(),
  estudiante_id UNIQUEIDENTIFIER,
  institution_id UNIQUEIDENTIFIER,
  mes INT NOT NULL CHECK (mes BETWEEN 1 AND 12),
  anio INT NOT NULL,
  monto DECIMAL(10,2) NOT NULL,
  fecha_pago DATE,
  estado VARCHAR(50) DEFAULT 'pendiente' CHECK (estado IN ('pagado','pendiente','vencido')),
  metodo_pago VARCHAR(255),
  creado_en DATETIME2 DEFAULT SYSDATETIME(),
  CONSTRAINT pagos_pkey PRIMARY KEY (id),
  CONSTRAINT pagos_estudiante_id_fkey FOREIGN KEY (estudiante_id) REFERENCES estudiantes(id),
  CONSTRAINT pagos_institution_id_fkey FOREIGN KEY (institution_id) REFERENCES instituciones(id)
);
