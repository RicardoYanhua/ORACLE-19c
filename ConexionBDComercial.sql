
-- NOMBRE DE LA BASE DE DATOS
SELECT NAME FROM V$DATABASE;



-- CREAMOS EL TABLE_SPACE -> VENTAS
CREATE TABLESPACE TBS_VENTAS
    DATAFILE 'C:\DATACOMERCIAL\DF_VENTAS_01.DBF' SIZE 10M;
-- ADICIONAMOS UN NUEVO DATAFILE
ALTER TABLESPACE TBS_VENTAS
    ADD DATAFILE 'C:\DATACOMERCIAL\DF_VENTAS_02.DBF' SIZE 8M;
-- ADICIONAMOS UN NUEVO DATAFILE
ALTER TABLESPACE TBS_VENTAS
    ADD DATAFILE 'C:\DATACOMERCIAL\DF_VENTAS_03.DBF' SIZE 7M;


-- CREAMOS UN NUEVO TABLE_SPACE -> COMPRAS
CREATE TABLESPACE TBS_COMPRAS
    DATAFILE 'C:\DATACOMERCIAL\DF_COMPRAS_01.DBF' SIZE 8M;


-- MODO EN BLOQUE
-- CREAMOS UN NUEVO TABLE SPACE - > LOGISTICA
CREATE TABLESPACE TBS_LOGISTICA
    DATAFILE 
        'C:\DATACOMERCIAL\DF_LOGISTICA_01.DBF' SIZE 5M,
        'C:\DATACOMERCIAL\DF_LOGISTICA_02.DBF' SIZE 10M;
        
        
-- CONSULTAMOS LOS TABLE SPACES Y DATA FILE CREADOS
SELECT TABLESPACE_NAME FROM DBA_TABLESPACES;
SELECT * FROM DBA_DATA_FILES;
SELECT FILE#, NAME FROM V$DATAFILE;


-- MODIFICAR EL TAMAÑO  DEL DATAFILE DF_COMPRAS_O1.DBF A 10MB
ALTER DATABASE
    DATAFILE 'C:\DATACOMERCIAL\DF_COMPRAS_01.DBF' RESIZE 10M;

-- ELIMINAR EL DATAFILE DF_LOGISTICA_02.DBF DEL TABLE SPACE TBS_LOGISTICA
ALTER TABLESPACE TBS_LOGISTICA
    DROP DATAFILE 'C\DATACOMERCIAL\DF_LOGISTICA_02.DBF';

-- RENOMBRASR UN TABLE SPACE
ALTER TABLESPACE TBS_LOGISTICA RENAME TO TBS_PROVISION;

-- ELIMINAR UN TABLE SPACE
DROP TABLESPACE TBS_PROVISION INCLUDING CONTENTS AND DATAFILES;

-- VOLVER A CREAR TBS_LOGISTICA
CREATE TABLESPACE TBS_LOGISTICA
    DATAFILE 
        'C:\DATACOMERCIAL\DF_LOGISTICA_01.DBF' SIZE 5M,
        'C:\DATACOMERCIAL\DF_LOGISTICA_02.DBF' SIZE 10M;
        
        
-- CAMBIAR EL NOMBRE DE UN DATAFILE DENTRO DE UN TABLE SPACE
    -- Desconectamos el TBS_VENTAS
        ALTER TABLESPACE TBS_VENTAS OFFLINE;
        
    -- En el CMD renombrar el DF_VENTAS_03.DBF a DF_SALES_03.DBF
        -- D:\>DATACOMERCIAL>REN DF_VENTAS_03.DBF DF_SALES_03.DBF
    -- Lo renombramos también en Oracle
        ALTER TABLESPACE TBS_VENTAS 
        RENAME DATAFILE 'D:\DATACOMERCIAL\DF_VENTAS_03.DBF' TO 'D:\DATACOMERCIAL\DF_SALES_03.DBF';
        
    -- Colocamos el Tablespace en ONLINE
        ALTER TABLESPACE TBS_VENTAS ONLINE;
    
    
    
-- MOVER UN DATA FILE A OTRO DIRECCTORIO
    -- Colocamos el Tablespace TBS_VENTAS en modo de sólo lectura y lo desconectamos
        ALTER TABLESPACE TBS_VENTAS READ ONLY;
        ALTER TABLESPACE TBS_VENTAS OFFLINE;
    -- Copiamos desde el CMD el fichero antiguo a la nueva localización
        -- D:\>COPY DATACOMERCIAL\DF_SALES_03.DBF D:\DATAEMPRESARIAL\
    -- Indicamos también a Oracle el cambio de ubicación:
        ALTER TABLESPACE TBS_VENTAS
        RENAME DATAFILE 'D:\DATACOMERCIAL\DF_SALES_03.DBF' TO 'D:\DATAEMPRESARIAL\DF_SALES_03.DBF';
    -- Colocamos el Tablespace TBS_VENTAS en línea y en modo lectura y escritura
        ALTER TABLESPACE TBS_VENTAS ONLINE;
        ALTER TABLESPACE TBS_VENTAS READ WRITE;
    -- Eliminamos el Datafile de la carpeta DATACOMERCIAL desde el CMD:
        --D:\>DEL DATACOMERCIAL\DF_SALES_03.DBF /P


--------------------------------------------------------------------------------
-- CREACION DE TABLAS DENTRO DE UN TABLE SPACE 
--------------------------------------------------------------------------------
    CREATE TABLE PRODUCTO (
        Codigo number,
        Nombre Varchar2(100)
    )TABLESPACE TBS_VENTAS;
--------------------------------------------------------------------------------
-- INGRESAR 100000 REGISTROS A LA TABLA PRODUCTO
--------------------------------------------------------------------------------
    INSERT INTO PRODUCTO
    SELECT LEVEL, 'PROD_' || LEVEL FROM DUAL
    CONNECT BY LEVEL <= 1000;

-- CONFIRMAR LOS 10000 REGISTROS CREADOS
    COMMIT; 
    SELECT * FROM PRODUCTO;
-- ELIMNAR LA TABLA PRODUCTO
    DROP TABLE PRODUCTO;
    



--------------------------------------------------------------------------------
-- GESTION BASICA DE USUARIOS  ESQUEMAS
--------------------------------------------------------------------------------
    -- Creamos del usuario VENTAS
        CREATE USER VENTAS IDENTIFIED BY 123
        DEFAULT TABLESPACE TBS_VENTAS;
    -- Creamos el usuario COMPRAS
        CREATE USER COMPRAS IDENTIFIED BY CIETSI
        DEFAULT TABLESPACE TBS_COMPRAS;
    -- Creamos el usuario LOGISTICA
        CREATE USER LOGISTICA IDENTIFIED BY 123
        DEFAULT TABLESPACE TBS_LOGISTICA;
    -- Listamos los usuarios
        SELECT * FROM DBA_USERS;
    -- Eliminamos al usuario LOGISTICA
        DROP USER LOGISTICA;
    -- Cambiamos el password al VENTAS
        ALTER USER VENTAS IDENTIFIED BY 321;
    -- Asignamos el rol de DBA a VENTAS
        GRANT DBA TO VENTAS; 
        
--------------------------------------------------------------------------------
-- CREACION DE TABLAS
--------------------------------------------------------------------------------

    -- CREAMOS LA TABLA CLIENTE EN EL TABLE SPACE TBS_COMPRAS
        CREATE TABLE Cliente(
            IdCliente number(3) GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
            Nombre varchar2(50) NOT NULL,
            FehaIng date NOT NULL,
            RUC char(11) NOT NULL CONSTRAINT ck_cliente_ruc CHECK (REGEXP_LIKE (RUC,'[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]')),
            Telefono char(9) 
        )TABLESPACE TBS_COMPRAS;

    -- AGREGAMOS LA TABLA CLIENTE LA RESTRICCION UNIQUE EN EL CAMPO RUC      
        ALTER TABLE Cliente
            ADD  CONSTRAINT uq_cliente_ruc UNIQUE(RUC);
            
    -- CREAMOS LA TABLA CATEGORIA EN EL  TABLE SPACE TBS_LOGISTICA
        CREATE TABLE Categoria(
            IdCategoria char(3) NOT NULL PRIMARY KEY,
            Nomcategoria varchar2(35) NOT NULL
        )TABLESPACE TBS_LOGISTICA;

    -- CREA MOS LA TABLA MARCA EN EL TABLE SPACE TBS_LOGISTICA
        CREATE TABLE Marca(
            IdMarca char(3) NOT NULL PRIMARY KEY,
            NomMarca  varchar2(35) NOT NULL
        )TABLESPACE TBS_LOGISTICA;
        
    -- CREAMOS LA TABLA PRODUCTO EN EL TABLE SPACE TBS_LOGISTICA
        CREATE TABLE Producto(
            IdProducto number(4) GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
            NombreProd varchar2(40) NOT NULL,
            Stock number(3) NOT NULL CONSTRAINT ck_producto_stock CHECK (Stock > = 0),
            PrecioUnidad number(5,2) NOT NULL CONSTRAINT ck_producto_pu CHECK(PrecioUnidad >0),
            FechaVenc date NOT NULL,
            IdCat char(3) NOT NULL, CONSTRAINT fk_categoria FOREIGN KEY(idCat) REFERENCES Categoria(IdCategoria),
            IdMar char(3) NOT NULL, CONSTRAINT fk_marca FOREIGN KEY(IdMar) REFERENCES Marca(IdMarca)
        )TABLESPACE TBS_LOGISTICA;
        
    -- CREAMOS LA TABLA PEDIDO EN EL TABLE SPACE TBS_VENTAS
        CREATE TABLE Pedido(
            NumPedido number(4) GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
            FechaPedido date NOT NULL,
            FechaEntrega date NOT NULL,
            IdCli number(3) NOT NULL, CONSTRAINT fk_cliente FOREIGN KEY(IdCliente) REFERENCES Cliente(IdCliente)
        )TABLESPACE TBS_VENTAS;
    
    -- CREAMOS LA TABLA DETALLE PEDIDO  EN EL TABLE SPACE TBS_VENTAS
        CREATE TABLE Detalle_Pedido(
            NumPedido number(4) NOT NULL,
            IdProducto number(4) NOT NULL,
            Cantidad number(3),
            PrecioVenta number(5,2) NOT NULL,
            CONSTRAINT fk_pedido FOREIGN KEY(NumPedido) REFERENCES Pedido(NumPedido),
            CONSTRAINT fk_producto FOREIGN KEY(IdProducto) REFERENCES Producto(IdProducto),
            CONSTRAINT pk_detalle_pedido PRIMARY KEY(NumPedido,IdProducto)
        )TABLESPACE TBS_VENTAS;

    -- VISUALIZAMOS LAS TABLAS CERADAS
    SELECT  OWNER, TABLE_NAME FROM DBA_TABLES WHERE OWNER = 'SYSTEM';
    SELECT * FROM DBA_TABLESPACES;
    SELECT * FROM DBA_DATA_FILES;
    SELECT * FROM DBA_TABLES;
    SELECT * FROM DBA_USERS;
    
    
--------------------------------------------------------------------------------
-- ALTERACION DE CAMPOS DE DATOS DE TABLAS
--------------------------------------------------------------------------------
    
    -- ADICIONAR EL  CAMPO DIRECCION EN LA TABLA CLIENTE
        ALTER TABLE Cliente
            ADD Direccion varchar2(30);
    -- MODIFICA  EL TAMAÑO DEL CANPO DIRECCION EN LA TABLA CLIENTE
        ALTER TABLE CLiente
            MODIFY Direccion varchar2(50);  
    -- AGREGA UNA RESTRICCION CHECK A LA COLUMNA CANTIDAD DE LA TABLA DETALLE PERIDO
        ALTER TABLE Detalle_Pedido
            ADD CONSTRAINT Cantidad CONSTRAINT ck_detallepedido_cantidad CHECK(Cantidad >0);
    -- A LA COLUMNA CANTIDAD DE LA TABLA DETALLE_PEDIDO COLOCAR UNA RESTRICCION DE NULL
        ALTER TABLE Detalle_Pedido
            MODIFY Cantidad NOT NULL;
    -- RENOMBRAR EL CAMPO CANTIDAD A CANT DE LA TABLA DETALLE PEDIDO
        ALTER TABLE Detalle_Pedido
            RENAME COLUMN Cantidad TO Cant;
    -- CAMIAR EL NOMBRE DE UNA TABLA
        ALTER TABLE Detalle_Pedido
            RENAME TO Detalle_Pedidos;
    -- ELIMINAR EL CAMPO DIRECCION EN LA TABLA CLIENTE
        ALTER TABLE CLiente
            DROP COLUMN Direccion;
    -- ELIMINAR LOS CAMPOS CANT Y PRECIO VENTA DE LA TABLA DETALLE PEDIDO
        ALTER TABLE Detalle_Pedidos
            DROP(Cant,PrecioVenta);
    
--------------------------------------------------------------------------------
-- VISUALIZACION DE TABLAS
--------------------------------------------------------------------------------
    
-- Para ver la tabla usar 
    DESC Detalle_Pedidos;
    
-- Para ver los diagramas de la base de datos ir a
    --> Archivo -> Data Modeler ->  Importar -> Diccionario de datos
        --> seleccionar la base de datos -> siguiente
        --> seleccionar el usuario SYSTEM -> siguiente
        --> seleccionar las tablas creadas -> siguiente
        --> TERMINAR
        


--------------------------------------------------------------------------------
-- FORMAS DE CREACION DE TABLAS EN ORACLE 
--------------------------------------------------------------------------------
    CREATE TABLE PROVEEDOR (
        IdProv char(3) PRIMARY KEY,
        Nombre varchar2(40),
        Direccion varchar2(50),
        Telefono char(9) INVISIBLE
    )TABLESPACE TBS_COMPRAS;
    DESCRIBE PROVEEDOR;
    
    INSERT INTO PROVEEDOR(IdProv, Nombre, Direccion, Telefono) VALUES ('001','ALICORP','Los Nogales n° 1234', '123456789');
    COMMIT;
    SELECT * FROM PROVEEDOR;
    -- Para vizualizar la columna invisible
    SELECT IdProv, Nombre, Direccion, Telefono FROM PROVEEDOR;
    
    SELECT COLUMN_ID, OWNER, TABLE_NAME, COLUMN_NAME, DATA_TYPE, DATA_LENGTH 
    FROM ALL_TAB_COLUMNS
    WHERE TABLE_NAME = 'PROVEEDOR';
    
    -- Agregamos una columna invisible
    ALTER TABLE PROVEEDOR
        ADD Estado number INVISIBLE;
    DESC PROVEEDOR;
    INSERT INTO PROVEEDOR(IdProv, Nombre, Direccion, Telefono, Estado) VALUES ('002','PLAZA VEA','Los MAGNOLIAS n° 1234', '987654321', 1);
    COMMIT;
    SELECT * FROM PROVEEDOR;
    -- Para vizualizar la columna invisible
    SELECT IdProv, Nombre, Direccion, Telefono, Estado FROM PROVEEDOR;
    
    -- Para visualizar las columnas invisibles
    ALTER TABLE PROVEEDOR
        MODIFY Estado VISIBLE;
    ALTER TABLE PROVEEDOR
        MODIFY Telefono VISIBLE;
    SELECT * FROM PROVEEDOR;
--------------------------------------------------------------------------------

    -- CASO 1
        -- Creamos una tabla llamada abastecedor que va a tener la misma estructura y registros
            CREATE TABLE ABASTECEDOR AS
            SELECT * FROM PROVEEDOR;
        -- Visualizamos la tabla abastecedor
            SELECT * FROM ABASTECEDOR;
        
    -- CASO 2   
        -- Creamos una tabla llamada abastecedor con l misma estructura que la tabla proveedor
        DROP TABLE ABASTECEDOR;
        CREATE TABLE ABASTECEDOR (
        IdProv char(3) PRIMARY KEY,
        Nombre varchar2(40),
        Direccion varchar2(50),
        Telefono char(9) ,
        Estado number
    )TABLESPACE TBS_COMPRAS;
    
    -- Insertamos a la tabla abastecedor los registros de la tabla proveedor
        INSERT INTO ABASTECEDOR(IdProv, Nombre, Direccion, Telefono, Estado) 
        SELECT * FROM PROVEEDOR;
        
        SELECT * FROM ABASTECEDOR;


--------------------------------------------------------------------------------
-- ATRIBUTOS READ ONLY Y READ WRITE
--------------------------------------------------------------------------------
    -- Agregmos el atributo READ ONLY a la tabla ABASTECEDOR
        ALTER TABLE ABASTECEDOR READ ONLY;
        -- Si deseamos elminar los registros de la tabla ABASTECCEDOR no se nos permite
        -- > Intentar DELETE FROM ABASTECEDOR
            DELETE FROM ABASTECEDOR;
        
    -- Ahora a la tabla abastecedor de agregamos el atributo READ WRITE
        ALTER TABLE ABASTECEDOR READ WRITE;
        -- Ahora si se podra elimnar los registro de la tabla ABASTECEDOR
            DELETE FROM ABASTECEDOR;




















        
        
        