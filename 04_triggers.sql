USE TiendaSuplementosDB;
GO

-- Trigger 1: Auditoria de cambios de precio o stock en productos
CREATE OR ALTER TRIGGER dbo.TR_PRODUCTOS_AUDITORIA
ON dbo.PRODUCTOS
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF UPDATE(PrecioActual) OR UPDATE(StockActual)
    BEGIN
        INSERT INTO dbo.AUDITORIA_PRODUCTOS
            (IdProducto, PrecioAnterior, PrecioNuevo, StockAnterior, StockNuevo)
        SELECT
            inserted.IdProducto,
            deleted.PrecioActual,
            inserted.PrecioActual,
            deleted.StockActual,
            inserted.StockActual
        FROM inserted
        INNER JOIN deleted
            ON inserted.IdProducto = deleted.IdProducto
        WHERE inserted.PrecioActual <> deleted.PrecioActual
           OR inserted.StockActual <> deleted.StockActual;
    END
END;
GO

-- Trigger 2: Solo permite resenas si el cliente compro y recibio el producto
CREATE OR ALTER TRIGGER dbo.TR_RESENAS_VALIDAR_COMPRA
ON dbo.RESENAS
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted
        WHERE NOT EXISTS (
            SELECT 1
            FROM dbo.PEDIDOS
            INNER JOIN dbo.PEDIDO_DETALLE
                ON PEDIDOS.IdPedido = PEDIDO_DETALLE.IdPedido
            WHERE PEDIDOS.IdCliente = inserted.IdCliente
              AND PEDIDO_DETALLE.IdProducto = inserted.IdProducto
              AND PEDIDOS.EstadoActual = 'Entregado'
        )
    )
    BEGIN
        THROW 50040, 'El cliente solo puede resenar productos que ya haya recibido.', 1;
    END
END;
GO