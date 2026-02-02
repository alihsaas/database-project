-- Create database
CREATE DATABASE GameProjectsPMO
ON PRIMARY
(
    NAME = N'GameProjectsPMO_Data',
    FILENAME = N'/var/opt/mssql/data/GameProjectsPMO_Data.mdf',
    SIZE = 100MB,
    MAXSIZE = UNLIMITED,
    FILEGROWTH = 10MB
)
LOG ON
(
    NAME = N'GameProjectsPMO_Log',
    FILENAME = N'/var/opt/mssql/data/GameProjectsPMO_Log.ldf',
    SIZE = 50MB,
    MAXSIZE = 2GB,
    FILEGROWTH = 10MB
);
GO

USE GameProjectsPMO;
GO

PRINT 'Database GameProjectsPMO created successfully';
GO