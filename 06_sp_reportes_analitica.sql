USE TiendaSuplementosDB;
GO

-- Reportes comerciales (R1 a R10)

-- R1: Top 5 clientes
CREATE OR ALTER PROCEDURE dbo.SP_REPORTE_R1_TOP_CLIENTES
AS
BEGIN
    SET NOCOUNT ON;
    SELECT TOP (5)
        CLIENTES.IdCliente,
        CLIENTES.NombreCompleto,
        CLIENTES.Correo,
        SUM(VW_VENTAS_VALIDAS.IngresoNetoLinea) AS MontoTotalComprado,
        COUNT(DISTINCT VW_VENTAS_VALIDAS.IdPedido) AS CantidadPedidos,
        COUNT(DISTINCT VW_VENTAS_VALIDAS.IdProducto) AS ProductosDistintos
    FROM dbo.CLIENTES
    INNER JOIN dbo.VW_VENTAS_VALIDAS
        ON CLIENTES.IdCliente = VW_VENTAS_VALIDAS.IdCliente
    GROUP BY
        CLIENTES.IdCliente,
        CLIENTES.NombreCompleto,
        CLIENTES.Correo
    ORDER BY
        MontoTotalComprado DESC,
        CantidadPedidos DESC,
        ProductosDistintos DESC;
END;
GO

-- R2: Matriz cliente por categoria
CREATE OR ALTER PROCEDURE dbo.SP_REPORTE_R2_MATRIZ_CLIENTE_CATEGORIA
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        CLIENTES.IdCliente,
        CLIENTES.NombreCompleto,
        COALESCE(SUM(CASE WHEN VW_VENTAS_VALIDAS.IdCategoria = 1  THEN VW_VENTAS_VALIDAS.IngresoNetoLinea ELSE 0 END), 0) AS Proteina_Whey,
        COALESCE(SUM(CASE WHEN VW_VENTAS_VALIDAS.IdCategoria = 2  THEN VW_VENTAS_VALIDAS.IngresoNetoLinea ELSE 0 END), 0) AS Proteina_Isolada,
        COALESCE(SUM(CASE WHEN VW_VENTAS_VALIDAS.IdCategoria = 3  THEN VW_VENTAS_VALIDAS.IngresoNetoLinea ELSE 0 END), 0) AS Creatina,
        COALESCE(SUM(CASE WHEN VW_VENTAS_VALIDAS.IdCategoria = 4  THEN VW_VENTAS_VALIDAS.IngresoNetoLinea ELSE 0 END), 0) AS Pre_Entreno,
        COALESCE(SUM(CASE WHEN VW_VENTAS_VALIDAS.IdCategoria = 5  THEN VW_VENTAS_VALIDAS.IngresoNetoLinea ELSE 0 END), 0) AS Aminoacidos_BCAA,
        COALESCE(SUM(CASE WHEN VW_VENTAS_VALIDAS.IdCategoria = 6  THEN VW_VENTAS_VALIDAS.IngresoNetoLinea ELSE 0 END), 0) AS Quemadores,
        COALESCE(SUM(CASE WHEN VW_VENTAS_VALIDAS.IdCategoria = 7  THEN VW_VENTAS_VALIDAS.IngresoNetoLinea ELSE 0 END), 0) AS Vitaminas,
        COALESCE(SUM(CASE WHEN VW_VENTAS_VALIDAS.IdCategoria = 8  THEN VW_VENTAS_VALIDAS.IngresoNetoLinea ELSE 0 END), 0) AS Ganadores_Peso,
        COALESCE(SUM(CASE WHEN VW_VENTAS_VALIDAS.IdCategoria = 9  THEN VW_VENTAS_VALIDAS.IngresoNetoLinea ELSE 0 END), 0) AS Barras_Proteicas,
        COALESCE(SUM(CASE WHEN VW_VENTAS_VALIDAS.IdCategoria = 10 THEN VW_VENTAS_VALIDAS.IngresoNetoLinea ELSE 0 END), 0) AS Hidratacion,
        COALESCE(SUM(VW_VENTAS_VALIDAS.IngresoNetoLinea), 0) AS TotalCliente
    FROM dbo.CLIENTES
    LEFT JOIN dbo.VW_VENTAS_VALIDAS
        ON CLIENTES.IdCliente = VW_VENTAS_VALIDAS.IdCliente
    GROUP BY
        CLIENTES.IdCliente,
        CLIENTES.NombreCompleto
    ORDER BY
        TotalCliente DESC,
        CLIENTES.NombreCompleto;
END;
GO

-- R3: Ventas mensuales por marca (12 meses)
CREATE OR ALTER PROCEDURE dbo.SP_REPORTE_R3_VENTAS_MENSUALES_MARCA
    @Anio INT
AS
BEGIN
    SET NOCOUNT ON;

    CREATE TABLE #MESES (Mes INT);
    INSERT INTO #MESES (Mes)
    VALUES (1),(2),(3),(4),(5),(6),(7),(8),(9),(10),(11),(12);

    SELECT
        MARCAS.IdMarca,
        MARCAS.NombreMarca,
        #MESES.Mes,
        COALESCE(SUM(VW_VENTAS_VALIDAS.IngresoNetoLinea), 0) AS VentasNetas
    FROM dbo.MARCAS
    CROSS JOIN #MESES
    LEFT JOIN dbo.VW_VENTAS_VALIDAS
        ON MARCAS.IdMarca = VW_VENTAS_VALIDAS.IdMarca
       AND YEAR(VW_VENTAS_VALIDAS.FechaPedido) = @Anio
       AND MONTH(VW_VENTAS_VALIDAS.FechaPedido) = #MESES.Mes
    GROUP BY
        MARCAS.IdMarca,
        MARCAS.NombreMarca,
        #MESES.Mes
    ORDER BY
        MARCAS.NombreMarca,
        #MESES.Mes;
END;
GO

-- R4: Evolucion mensual (ticket promedio NULL si no hay pedidos)
CREATE OR ALTER PROCEDURE dbo.SP_REPORTE_R4_EVOLUCION_MENSUAL
    @Anio INT
AS
BEGIN
    SET NOCOUNT ON;

    CREATE TABLE #MESES (Mes INT);
    INSERT INTO #MESES (Mes)
    VALUES (1),(2),(3),(4),(5),(6),(7),(8),(9),(10),(11),(12);

    SELECT
        DATEFROMPARTS(@Anio, #MESES.Mes, 1) AS InicioMes,
        #MESES.Mes,
        COALESCE(SUM(VW_VENTAS_VALIDAS.IngresoNetoLinea), 0) AS VentasNetas,
        COUNT(DISTINCT VW_VENTAS_VALIDAS.IdPedido) AS CantidadPedidos,
        CASE
            WHEN COUNT(DISTINCT VW_VENTAS_VALIDAS.IdPedido) = 0 THEN NULL
            ELSE CAST(SUM(VW_VENTAS_VALIDAS.IngresoNetoLinea) / COUNT(DISTINCT VW_VENTAS_VALIDAS.IdPedido) AS DECIMAL(10,2))
        END AS TicketPromedio
    FROM #MESES
    LEFT JOIN dbo.VW_VENTAS_VALIDAS
        ON YEAR(VW_VENTAS_VALIDAS.FechaPedido) = @Anio
       AND MONTH(VW_VENTAS_VALIDAS.FechaPedido) = #MESES.Mes
    GROUP BY
        #MESES.Mes
    ORDER BY
        #MESES.Mes;
END;
GO

-- R5: Productos mas vendidos (Top 10 unidades y Top 10 ingresos)
CREATE OR ALTER PROCEDURE dbo.SP_REPORTE_R5_TOP_PRODUCTOS
AS
BEGIN
    SET NOCOUNT ON;

    SELECT TOP (10)
        'TOP_UNIDADES' AS Criterio,
        IdProducto,
        SKU,
        NombreProducto,
        NombreMarca,
        NombreCategoria,
        SUM(Cantidad) AS TotalUnidades,
        SUM(IngresoNetoLinea) AS TotalIngresos
    FROM dbo.VW_VENTAS_VALIDAS
    GROUP BY IdProducto, SKU, NombreProducto, NombreMarca, NombreCategoria
    ORDER BY TotalUnidades DESC, TotalIngresos DESC, IdProducto ASC;

    SELECT TOP (10)
        'TOP_INGRESOS' AS Criterio,
        IdProducto,
        SKU,
        NombreProducto,
        NombreMarca,
        NombreCategoria,
        SUM(Cantidad) AS TotalUnidades,
        SUM(IngresoNetoLinea) AS TotalIngresos
    FROM dbo.VW_VENTAS_VALIDAS
    GROUP BY IdProducto, SKU, NombreProducto, NombreMarca, NombreCategoria
    ORDER BY TotalIngresos DESC, TotalUnidades DESC, IdProducto ASC;
END;
GO

-- R6: Inventario critico
CREATE OR ALTER PROCEDURE dbo.SP_REPORTE_R6_INVENTARIO_CRITICO
AS
BEGIN
    SET NOCOUNT ON;
    SELECT *
    FROM dbo.VW_INVENTARIO_CRITICO
    ORDER BY UnidadesFaltantes DESC, SKU;
END;
GO

-- R7: Rentabilidad por producto o categoria
CREATE OR ALTER PROCEDURE dbo.SP_REPORTE_R7_RENTABILIDAD
    @AgruparPor VARCHAR(20) = 'PRODUCTO'
AS
BEGIN
    SET NOCOUNT ON;

    IF @AgruparPor = 'CATEGORIA'
    BEGIN
        SELECT
            IdCategoria,
            NombreCategoria,
            SUM(IngresoNetoLinea) AS IngresoNeto,
            SUM(CostoTotalLinea) AS CostoHistorico,
            SUM(IngresoNetoLinea - CostoTotalLinea) AS UtilidadBruta
        FROM dbo.VW_VENTAS_VALIDAS
        GROUP BY IdCategoria, NombreCategoria
        ORDER BY UtilidadBruta DESC;
    END
    ELSE
    BEGIN
        SELECT
            IdProducto,
            SKU,
            NombreProducto,
            SUM(IngresoNetoLinea) AS IngresoNeto,
            SUM(CostoTotalLinea) AS CostoHistorico,
            SUM(IngresoNetoLinea - CostoTotalLinea) AS UtilidadBruta
        FROM dbo.VW_VENTAS_VALIDAS
        GROUP BY IdProducto, SKU, NombreProducto
        ORDER BY UtilidadBruta DESC;
    END
END;
GO

-- R8: Clientes sin compras
CREATE OR ALTER PROCEDURE dbo.SP_REPORTE_R8_CLIENTES_SIN_COMPRAS
    @FechaInicio DATE = NULL,
    @FechaFin DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        CLIENTES.IdCliente,
        CLIENTES.NombreCompleto,
        CLIENTES.Correo,
        CLIENTES.Telefono,
        CLIENTES.FechaRegistro
    FROM dbo.CLIENTES
    WHERE NOT EXISTS (
        SELECT 1
        FROM dbo.PEDIDOS
        WHERE PEDIDOS.IdCliente = CLIENTES.IdCliente
          AND PEDIDOS.EstadoActual NOT IN ('Pendiente', 'Cancelado')
          AND (@FechaInicio IS NULL OR CAST(PEDIDOS.FechaPedido AS DATE) >= @FechaInicio)
          AND (@FechaFin IS NULL OR CAST(PEDIDOS.FechaPedido AS DATE) <= @FechaFin)
    )
    ORDER BY CLIENTES.IdCliente;
END;
GO

-- R9: Comparacion temporal con LAG
CREATE OR ALTER PROCEDURE dbo.SP_REPORTE_R9_COMPARACION_TEMPORAL
    @Anio INT
AS
BEGIN
    SET NOCOUNT ON;

    CREATE TABLE #MESES (Mes INT);
    INSERT INTO #MESES (Mes)
    VALUES (1),(2),(3),(4),(5),(6),(7),(8),(9),(10),(11),(12);

    SELECT
        VENTAS_MES.Mes,
        VENTAS_MES.VentasActuales,
        LAG(VENTAS_MES.VentasActuales) OVER (ORDER BY VENTAS_MES.Mes) AS VentasMesAnterior,
        VENTAS_MES.VentasActuales - LAG(VENTAS_MES.VentasActuales) OVER (ORDER BY VENTAS_MES.Mes) AS VariacionAbsoluta,
        CASE
            WHEN LAG(VENTAS_MES.VentasActuales) OVER (ORDER BY VENTAS_MES.Mes) IS NULL
              OR LAG(VENTAS_MES.VentasActuales) OVER (ORDER BY VENTAS_MES.Mes) = 0
                THEN NULL
            ELSE ROUND(
                ((VENTAS_MES.VentasActuales - LAG(VENTAS_MES.VentasActuales) OVER (ORDER BY VENTAS_MES.Mes)) * 100.0)
                / LAG(VENTAS_MES.VentasActuales) OVER (ORDER BY VENTAS_MES.Mes), 2
            )
        END AS VariacionPorcentual
    FROM (
        SELECT
            #MESES.Mes,
            COALESCE(SUM(VW_VENTAS_VALIDAS.IngresoNetoLinea), 0) AS VentasActuales
        FROM #MESES
        LEFT JOIN dbo.VW_VENTAS_VALIDAS
            ON YEAR(VW_VENTAS_VALIDAS.FechaPedido) = @Anio
           AND MONTH(VW_VENTAS_VALIDAS.FechaPedido) = #MESES.Mes
        GROUP BY #MESES.Mes
    ) AS VENTAS_MES
    ORDER BY VENTAS_MES.Mes;
END;
GO

-- R10: Resumen de pedidos
CREATE OR ALTER PROCEDURE dbo.SP_REPORTE_R10_RESUMEN_PEDIDOS
    @FechaInicio DATE = NULL,
    @FechaFin DATE = NULL,
    @Estado VARCHAR(20) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        PEDIDOS.IdPedido,
        CLIENTES.NombreCompleto AS Cliente,
        PEDIDOS.FechaPedido,
        PEDIDOS.EstadoActual,
        COUNT(PEDIDO_DETALLE.IdPedidoDetalle) AS NumeroLineas,
        PEDIDOS.TotalPedido
    FROM dbo.PEDIDOS
    INNER JOIN dbo.CLIENTES
        ON PEDIDOS.IdCliente = CLIENTES.IdCliente
    LEFT JOIN dbo.PEDIDO_DETALLE
        ON PEDIDOS.IdPedido = PEDIDO_DETALLE.IdPedido
    WHERE (@FechaInicio IS NULL OR CAST(PEDIDOS.FechaPedido AS DATE) >= @FechaInicio)
      AND (@FechaFin IS NULL OR CAST(PEDIDOS.FechaPedido AS DATE) <= @FechaFin)
      AND (@Estado IS NULL OR PEDIDOS.EstadoActual = @Estado)
    GROUP BY
        PEDIDOS.IdPedido,
        CLIENTES.NombreCompleto,
        PEDIDOS.FechaPedido,
        PEDIDOS.EstadoActual,
        PEDIDOS.TotalPedido
    ORDER BY
        PEDIDOS.FechaPedido DESC,
        PEDIDOS.IdPedido DESC;
END;
GO

-- Extracciones para ciencia de datos (A1 a A5)

-- A1: Detalle de ventas plano y anonimizado
CREATE OR ALTER PROCEDURE dbo.SP_ANALITICA_A1_DETALLE_VENTAS
    @FechaInicio DATE = NULL,
    @FechaFin DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        IdPedido,
        IdPedidoDetalle,
        CAST(FechaPedido AS DATE) AS FechaVenta,
        IdCliente,
        SKU,
        NombreCategoria AS Categoria,
        NombreMarca AS Marca,
        Cantidad,
        PrecioHistorico,
        DescuentoLinea,
        IngresoNetoLinea
    FROM dbo.VW_VENTAS_VALIDAS
    WHERE (@FechaInicio IS NULL OR CAST(FechaPedido AS DATE) >= @FechaInicio)
      AND (@FechaFin IS NULL OR CAST(FechaPedido AS DATE) <= @FechaFin)
    ORDER BY IdPedido, IdPedidoDetalle;
END;
GO

-- A2: Serie mensual larga (10 categorias x 12 meses = 120 filas)
CREATE OR ALTER PROCEDURE dbo.SP_ANALITICA_A2_SERIE_MENSUAL_LARGA
    @Anio INT
AS
BEGIN
    SET NOCOUNT ON;

    CREATE TABLE #MESES (Mes INT);
    INSERT INTO #MESES (Mes)
    VALUES (1),(2),(3),(4),(5),(6),(7),(8),(9),(10),(11),(12);

    SELECT
        DATEFROMPARTS(@Anio, #MESES.Mes, 1) AS InicioMes,
        CATEGORIAS.IdCategoria,
        COALESCE(SUM(VW_VENTAS_VALIDAS.Cantidad), 0) AS Unidades,
        COALESCE(SUM(VW_VENTAS_VALIDAS.IngresoNetoLinea), 0) AS IngresoNeto
    FROM #MESES
    CROSS JOIN dbo.CATEGORIAS
    LEFT JOIN dbo.VW_VENTAS_VALIDAS
        ON CATEGORIAS.IdCategoria = VW_VENTAS_VALIDAS.IdCategoria
       AND YEAR(VW_VENTAS_VALIDAS.FechaPedido) = @Anio
       AND MONTH(VW_VENTAS_VALIDAS.FechaPedido) = #MESES.Mes
    WHERE CATEGORIAS.Activa = 1
    GROUP BY
        #MESES.Mes,
        CATEGORIAS.IdCategoria
    ORDER BY
        InicioMes,
        CATEGORIAS.IdCategoria;
END;
GO

-- A3: Perfil de clientes a una fecha de corte
CREATE OR ALTER PROCEDURE dbo.SP_ANALITICA_A3_PERFIL_CLIENTES_CORTE
    @FechaCorte DATE
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        CLIENTES.IdCliente,
        DATEDIFF(DAY, MAX(CAST(VW_VENTAS_VALIDAS.FechaPedido AS DATE)), @FechaCorte) AS DiasDesdeUltimaCompra,
        COUNT(DISTINCT VW_VENTAS_VALIDAS.IdPedido) AS NumeroPedidos,
        COALESCE(SUM(VW_VENTAS_VALIDAS.IngresoNetoLinea), 0) AS MontoAcumulado
    FROM dbo.CLIENTES
    LEFT JOIN dbo.VW_VENTAS_VALIDAS
        ON CLIENTES.IdCliente = VW_VENTAS_VALIDAS.IdCliente
       AND CAST(VW_VENTAS_VALIDAS.FechaPedido AS DATE) <= @FechaCorte
    WHERE CAST(CLIENTES.FechaRegistro AS DATE) <= @FechaCorte
    GROUP BY CLIENTES.IdCliente
    ORDER BY CLIENTES.IdCliente;
END;
GO

-- A4: Canasta de productos (pares distintos en mismo pedido)
CREATE OR ALTER PROCEDURE dbo.SP_ANALITICA_A4_CANASTA_PRODUCTOS
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        V1.SKU AS SKU_A,
        V2.SKU AS SKU_B,
        COUNT(DISTINCT V1.IdPedido) AS PedidosConjuntos
    FROM dbo.VW_VENTAS_VALIDAS AS V1
    INNER JOIN dbo.VW_VENTAS_VALIDAS AS V2
        ON V1.IdPedido = V2.IdPedido
       AND V1.SKU < V2.SKU
    GROUP BY V1.SKU, V2.SKU
    ORDER BY PedidosConjuntos DESC, SKU_A, SKU_B;
END;
GO

-- A5: Calidad de datos
CREATE OR ALTER PROCEDURE dbo.SP_ANALITICA_A5_CALIDAD_DATOS
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        'SKU_DUPLICADO' AS NombreControl,
        COUNT(*) AS RegistrosEvaluados,
        COUNT(*) - COUNT(DISTINCT SKU) AS RegistrosConIncidencia,
        CASE WHEN COUNT(*) = 0 THEN NULL
             ELSE ROUND(((COUNT(*) - COUNT(DISTINCT SKU)) * 100.0) / COUNT(*), 2)
        END AS PorcentajeIncidencia
    FROM dbo.PRODUCTOS

    UNION ALL

    SELECT
        'CATEGORIA_AUSENTE' AS NombreControl,
        COUNT(*) AS RegistrosEvaluados,
        SUM(CASE WHEN CATEGORIAS.IdCategoria IS NULL OR CATEGORIAS.Activa = 0 THEN 1 ELSE 0 END) AS RegistrosConIncidencia,
        CASE WHEN COUNT(*) = 0 THEN NULL
             ELSE ROUND((SUM(CASE WHEN CATEGORIAS.IdCategoria IS NULL OR CATEGORIAS.Activa = 0 THEN 1 ELSE 0 END) * 100.0) / COUNT(*), 2)
        END AS PorcentajeIncidencia
    FROM dbo.PRODUCTOS
    LEFT JOIN dbo.CATEGORIAS
        ON PRODUCTOS.IdCategoria = CATEGORIAS.IdCategoria

    UNION ALL

    SELECT
        'TOTAL_PEDIDO_NO_CONCILIA' AS NombreControl,
        COUNT(*) AS RegistrosEvaluados,
        SUM(CASE WHEN ABS(PEDIDOS.TotalPedido - (COALESCE(LINEAS.NetoLineas, 0) + PEDIDOS.CostoEnvio)) > 0.01 THEN 1 ELSE 0 END) AS RegistrosConIncidencia,
        CASE WHEN COUNT(*) = 0 THEN NULL
             ELSE ROUND((SUM(CASE WHEN ABS(PEDIDOS.TotalPedido - (COALESCE(LINEAS.NetoLineas, 0) + PEDIDOS.CostoEnvio)) > 0.01 THEN 1 ELSE 0 END) * 100.0) / COUNT(*), 2)
        END AS PorcentajeIncidencia
    FROM dbo.PEDIDOS
    LEFT JOIN (
        SELECT IdPedido, SUM((Cantidad * PrecioHistorico) - DescuentoLinea) AS NetoLineas
        FROM dbo.PEDIDO_DETALLE
        GROUP BY IdPedido
    ) AS LINEAS
        ON PEDIDOS.IdPedido = LINEAS.IdPedido

    UNION ALL

    SELECT
        'STOCK_NEGATIVO' AS NombreControl,
        COUNT(*) AS RegistrosEvaluados,
        SUM(CASE WHEN StockActual < 0 THEN 1 ELSE 0 END) AS RegistrosConIncidencia,
        CASE WHEN COUNT(*) = 0 THEN NULL
             ELSE ROUND((SUM(CASE WHEN StockActual < 0 THEN 1 ELSE 0 END) * 100.0) / COUNT(*), 2)
        END AS PorcentajeIncidencia
    FROM dbo.PRODUCTOS;
END;
GO