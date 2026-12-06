USE TiendaSuplementosDB;
GO

-- VISTA 1: CATALOGO DE PRODUCTOS CON MARCA, CATEGORIA Y CALIFICACION

CREATE OR ALTER VIEW dbo.VW_CATALOGO_PRODUCTOS
AS
SELECT
    PRODUCTOS.IdProducto,
    PRODUCTOS.SKU,
    PRODUCTOS.NombreProducto,
    MARCAS.IdMarca,
    MARCAS.NombreMarca,
    CATEGORIAS.IdCategoria,
    CATEGORIAS.NombreCategoria,
    PRODUCTOS.PrecioActual,
    PRODUCTOS.CostoActual,
    PRODUCTOS.StockActual,
    PRODUCTOS.StockMinimo,
    PRODUCTOS.Activo,
    COALESCE(AVG(CAST(RESENAS.Calificacion AS DECIMAL(10, 2))), 0) AS CalificacionPromedio,
    COUNT(RESENAS.IdResena) AS TotalResenas
FROM dbo.PRODUCTOS
INNER JOIN dbo.MARCAS
    ON PRODUCTOS.IdMarca = MARCAS.IdMarca
INNER JOIN dbo.CATEGORIAS
    ON PRODUCTOS.IdCategoria = CATEGORIAS.IdCategoria
LEFT JOIN dbo.RESENAS
    ON PRODUCTOS.IdProducto = RESENAS.IdProducto
GROUP BY
    PRODUCTOS.IdProducto,
    PRODUCTOS.SKU,
    PRODUCTOS.NombreProducto,
    MARCAS.IdMarca,
    MARCAS.NombreMarca,
    CATEGORIAS.IdCategoria,
    CATEGORIAS.NombreCategoria,
    PRODUCTOS.PrecioActual,
    PRODUCTOS.CostoActual,
    PRODUCTOS.StockActual,
    PRODUCTOS.StockMinimo,
    PRODUCTOS.Activo;
GO

-- VISTA 2: VENTAS VALIDAS (PEDIDOS CONFIRMADOS O POSTERIORES)

CREATE OR ALTER VIEW dbo.VW_VENTAS_VALIDAS
AS
SELECT
    PEDIDOS.IdPedido,
    PEDIDOS.IdCliente,
    PEDIDOS.FechaPedido,
    PEDIDOS.EstadoActual,
    PEDIDOS.CostoEnvio,
    PEDIDO_DETALLE.IdPedidoDetalle,
    PEDIDO_DETALLE.IdProducto,
    PRODUCTOS.SKU,
    PRODUCTOS.NombreProducto,
    MARCAS.IdMarca,
    MARCAS.NombreMarca,
    CATEGORIAS.IdCategoria,
    CATEGORIAS.NombreCategoria,
    PEDIDO_DETALLE.Cantidad,
    PEDIDO_DETALLE.PrecioHistorico,
    PEDIDO_DETALLE.CostoHistorico,
    PEDIDO_DETALLE.DescuentoLinea,
    (PEDIDO_DETALLE.Cantidad * PEDIDO_DETALLE.PrecioHistorico) - PEDIDO_DETALLE.DescuentoLinea AS IngresoNetoLinea,
    (PEDIDO_DETALLE.Cantidad * PEDIDO_DETALLE.CostoHistorico) AS CostoTotalLinea
FROM dbo.PEDIDOS
INNER JOIN dbo.PEDIDO_DETALLE
    ON PEDIDOS.IdPedido = PEDIDO_DETALLE.IdPedido
INNER JOIN dbo.PRODUCTOS
    ON PEDIDO_DETALLE.IdProducto = PRODUCTOS.IdProducto
INNER JOIN dbo.MARCAS
    ON PRODUCTOS.IdMarca = MARCAS.IdMarca
INNER JOIN dbo.CATEGORIAS
    ON PRODUCTOS.IdCategoria = CATEGORIAS.IdCategoria
WHERE PEDIDOS.EstadoActual NOT IN ('Pendiente', 'Cancelado');
GO

-- VISTA 3: INVENTARIO CRITICO (PRODUCTOS ACTIVOS BAJO STOCK MINIMO)

CREATE OR ALTER VIEW dbo.VW_INVENTARIO_CRITICO
AS
SELECT
    PRODUCTOS.IdProducto,
    PRODUCTOS.SKU,
    PRODUCTOS.NombreProducto,
    MARCAS.NombreMarca,
    CATEGORIAS.NombreCategoria,
    PRODUCTOS.StockActual,
    PRODUCTOS.StockMinimo,
    (PRODUCTOS.StockMinimo - PRODUCTOS.StockActual) AS UnidadesFaltantes,
    (PRODUCTOS.StockMinimo - PRODUCTOS.StockActual) * PRODUCTOS.CostoActual AS CostoReposicion
FROM dbo.PRODUCTOS
INNER JOIN dbo.MARCAS
    ON PRODUCTOS.IdMarca = MARCAS.IdMarca
INNER JOIN dbo.CATEGORIAS
    ON PRODUCTOS.IdCategoria = CATEGORIAS.IdCategoria
WHERE PRODUCTOS.Activo = 1
  AND PRODUCTOS.StockActual < PRODUCTOS.StockMinimo;
GO