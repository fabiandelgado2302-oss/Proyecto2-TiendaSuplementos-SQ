USE TiendaSuplementosDB;
GO

-- Marcas
CREATE OR ALTER PROCEDURE dbo.SP_MARCA_INSERTAR
    @NombreMarca VARCHAR(60),
    @IdGenerado INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.MARCAS (NombreMarca)
    VALUES (@NombreMarca);
    SET @IdGenerado = SCOPE_IDENTITY();
END;
GO

CREATE OR ALTER PROCEDURE dbo.SP_MARCA_ACTUALIZAR
    @IdMarca INT,
    @NombreMarca VARCHAR(60),
    @Activa BIT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.MARCAS
    SET NombreMarca = @NombreMarca,
        Activa = @Activa
    WHERE IdMarca = @IdMarca;
END;
GO

CREATE OR ALTER PROCEDURE dbo.SP_MARCA_ELIMINAR
    @IdMarca INT
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTOS WHERE IdMarca = @IdMarca)
    BEGIN
        UPDATE dbo.MARCAS
        SET Activa = 0
        WHERE IdMarca = @IdMarca;
    END
    ELSE
    BEGIN
        DELETE FROM dbo.MARCAS
        WHERE IdMarca = @IdMarca;
    END
END;
GO

CREATE OR ALTER PROCEDURE dbo.SP_MARCAS_LISTAR
    @SoloActivas BIT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT IdMarca, NombreMarca, Activa
    FROM dbo.MARCAS
    WHERE (@SoloActivas IS NULL OR Activa = @SoloActivas)
    ORDER BY NombreMarca;
END;
GO

-- Categorias
CREATE OR ALTER PROCEDURE dbo.SP_CATEGORIA_INSERTAR
    @NombreCategoria VARCHAR(60),
    @IdGenerado INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.CATEGORIAS (NombreCategoria)
    VALUES (@NombreCategoria);
    SET @IdGenerado = SCOPE_IDENTITY();
END;
GO

CREATE OR ALTER PROCEDURE dbo.SP_CATEGORIA_ACTUALIZAR
    @IdCategoria INT,
    @NombreCategoria VARCHAR(60),
    @Activa BIT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.CATEGORIAS
    SET NombreCategoria = @NombreCategoria,
        Activa = @Activa
    WHERE IdCategoria = @IdCategoria;
END;
GO

CREATE OR ALTER PROCEDURE dbo.SP_CATEGORIA_ELIMINAR
    @IdCategoria INT
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM dbo.PRODUCTOS WHERE IdCategoria = @IdCategoria)
    BEGIN
        UPDATE dbo.CATEGORIAS
        SET Activa = 0
        WHERE IdCategoria = @IdCategoria;
    END
    ELSE
    BEGIN
        DELETE FROM dbo.CATEGORIAS
        WHERE IdCategoria = @IdCategoria;
    END
END;
GO

-- Productos
CREATE OR ALTER PROCEDURE dbo.SP_PRODUCTO_INSERTAR
    @SKU VARCHAR(30),
    @NombreProducto VARCHAR(100),
    @IdMarca INT,
    @IdCategoria INT,
    @PrecioActual DECIMAL(10,2),
    @CostoActual DECIMAL(10,2),
    @StockActual INT,
    @StockMinimo INT,
    @IdGenerado INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.PRODUCTOS
        (SKU, NombreProducto, IdMarca, IdCategoria, PrecioActual, CostoActual, StockActual, StockMinimo)
    VALUES
        (@SKU, @NombreProducto, @IdMarca, @IdCategoria, @PrecioActual, @CostoActual, @StockActual, @StockMinimo);
    SET @IdGenerado = SCOPE_IDENTITY();
END;
GO

CREATE OR ALTER PROCEDURE dbo.SP_PRODUCTO_ACTUALIZAR
    @IdProducto INT,
    @NombreProducto VARCHAR(100),
    @IdMarca INT,
    @IdCategoria INT,
    @PrecioActual DECIMAL(10,2),
    @CostoActual DECIMAL(10,2),
    @StockMinimo INT,
    @Activo BIT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.PRODUCTOS
    SET NombreProducto = @NombreProducto,
        IdMarca = @IdMarca,
        IdCategoria = @IdCategoria,
        PrecioActual = @PrecioActual,
        CostoActual = @CostoActual,
        StockMinimo = @StockMinimo,
        Activo = @Activo
    WHERE IdProducto = @IdProducto;
END;
GO

CREATE OR ALTER PROCEDURE dbo.SP_PRODUCTO_ELIMINAR
    @IdProducto INT
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM dbo.PEDIDO_DETALLE WHERE IdProducto = @IdProducto)
       OR EXISTS (SELECT 1 FROM dbo.MOVIMIENTOS_INVENTARIO WHERE IdProducto = @IdProducto)
    BEGIN
        UPDATE dbo.PRODUCTOS
        SET Activo = 0
        WHERE IdProducto = @IdProducto;
    END
    ELSE
    BEGIN
        DELETE FROM dbo.PRODUCTOS
        WHERE IdProducto = @IdProducto;
    END
END;
GO

CREATE OR ALTER PROCEDURE dbo.SP_CATALOGO_BUSCAR
    @Nombre VARCHAR(100) = NULL,
    @IdMarca INT = NULL,
    @IdCategoria INT = NULL,
    @PrecioMin DECIMAL(10,2) = NULL,
    @PrecioMax DECIMAL(10,2) = NULL,
    @SoloActivos BIT = 1
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        IdProducto,
        SKU,
        NombreProducto,
        IdMarca,
        NombreMarca,
        IdCategoria,
        NombreCategoria,
        PrecioActual,
        StockActual,
        Activo,
        CalificacionPromedio,
        TotalResenas
    FROM dbo.VW_CATALOGO_PRODUCTOS
    WHERE (@Nombre IS NULL OR NombreProducto LIKE '%' + @Nombre + '%')
      AND (@IdMarca IS NULL OR IdMarca = @IdMarca)
      AND (@IdCategoria IS NULL OR IdCategoria = @IdCategoria)
      AND (@PrecioMin IS NULL OR PrecioActual >= @PrecioMin)
      AND (@PrecioMax IS NULL OR PrecioActual <= @PrecioMax)
      AND (@SoloActivos IS NULL OR Activo = @SoloActivos)
    ORDER BY NombreProducto;
END;
GO

-- Clientes
CREATE OR ALTER PROCEDURE dbo.SP_CLIENTE_INSERTAR
    @NombreCompleto VARCHAR(100),
    @Correo VARCHAR(100),
    @Telefono VARCHAR(20),
    @Provincia VARCHAR(50),
    @Canton VARCHAR(50),
    @DetalleExacto VARCHAR(200),
    @IdGenerado INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.CLIENTES (NombreCompleto, Correo, Telefono)
    VALUES (@NombreCompleto, @Correo, @Telefono);

    SET @IdGenerado = SCOPE_IDENTITY();

    INSERT INTO dbo.DIRECCIONES (IdCliente, Provincia, Canton, DetalleExacto, EsPrincipal)
    VALUES (@IdGenerado, @Provincia, @Canton, @DetalleExacto, 1);
END;
GO

CREATE OR ALTER PROCEDURE dbo.SP_CLIENTES_BUSCAR
    @Nombre VARCHAR(100) = NULL,
    @Activo BIT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT IdCliente, NombreCompleto, Correo, Telefono, Activo, FechaRegistro
    FROM dbo.CLIENTES
    WHERE (@Nombre IS NULL OR NombreCompleto LIKE '%' + @Nombre + '%')
      AND (@Activo IS NULL OR Activo = @Activo)
    ORDER BY NombreCompleto;
END;
GO

-- Carrito y promociones
CREATE OR ALTER PROCEDURE dbo.SP_CARRITO_AGREGAR_ITEM
    @IdCliente INT,
    @IdProducto INT,
    @Cantidad INT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @IdCarrito INT;

    IF @Cantidad <= 0
        THROW 50002, 'La cantidad debe ser mayor a cero.', 1;

    SELECT @IdCarrito = IdCarrito
    FROM dbo.CARRITOS
    WHERE IdCliente = @IdCliente;

    IF @IdCarrito IS NULL
    BEGIN
        INSERT INTO dbo.CARRITOS (IdCliente)
        VALUES (@IdCliente);
        SET @IdCarrito = SCOPE_IDENTITY();
    END

    IF EXISTS (SELECT 1 FROM dbo.CARRITO_DETALLE WHERE IdCarrito = @IdCarrito AND IdProducto = @IdProducto)
    BEGIN
        UPDATE dbo.CARRITO_DETALLE
        SET Cantidad = Cantidad + @Cantidad
        WHERE IdCarrito = @IdCarrito
          AND IdProducto = @IdProducto;
    END
    ELSE
    BEGIN
        INSERT INTO dbo.CARRITO_DETALLE (IdCarrito, IdProducto, Cantidad)
        VALUES (@IdCarrito, @IdProducto, @Cantidad);
    END

    UPDATE dbo.CARRITOS
    SET FechaActualizacion = GETDATE()
    WHERE IdCarrito = @IdCarrito;
END;
GO

CREATE OR ALTER PROCEDURE dbo.SP_CARRITO_MODIFICAR_ITEM
    @IdCliente INT,
    @IdProducto INT,
    @NuevaCantidad INT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @IdCarrito INT;

    SELECT @IdCarrito = IdCarrito
    FROM dbo.CARRITOS
    WHERE IdCliente = @IdCliente;

    IF @IdCarrito IS NULL
        THROW 50003, 'El cliente no tiene carrito activo.', 1;

    IF @NuevaCantidad <= 0
    BEGIN
        DELETE FROM dbo.CARRITO_DETALLE
        WHERE IdCarrito = @IdCarrito
          AND IdProducto = @IdProducto;
    END
    ELSE
    BEGIN
        UPDATE dbo.CARRITO_DETALLE
        SET Cantidad = @NuevaCantidad
        WHERE IdCarrito = @IdCarrito
          AND IdProducto = @IdProducto;
    END
END;
GO

CREATE OR ALTER PROCEDURE dbo.SP_CARRITO_RESUMEN
    @IdCliente INT,
    @CodigoPromo VARCHAR(30) = NULL,
    @FechaConsulta DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @FechaEval DATE = COALESCE(@FechaConsulta, CAST(GETDATE() AS DATE));
    DECLARE @Subtotal DECIMAL(10,2) = 0;
    DECLARE @Porcentaje DECIMAL(5,2) = 0;
    DECLARE @Descuento DECIMAL(10,2) = 0;
    DECLARE @Envio DECIMAL(10,2) = 3500;

    SELECT @Subtotal = COALESCE(SUM(CARRITO_DETALLE.Cantidad * PRODUCTOS.PrecioActual), 0)
    FROM dbo.CARRITOS
    INNER JOIN dbo.CARRITO_DETALLE
        ON CARRITOS.IdCarrito = CARRITO_DETALLE.IdCarrito
    INNER JOIN dbo.PRODUCTOS
        ON CARRITO_DETALLE.IdProducto = PRODUCTOS.IdProducto
    WHERE CARRITOS.IdCliente = @IdCliente;

    IF @CodigoPromo IS NOT NULL
    BEGIN
        SELECT @Porcentaje = PorcentajeDescuento
        FROM dbo.PROMOCIONES
        WHERE CodigoPromo = @CodigoPromo
          AND Activa = 1
          AND @FechaEval BETWEEN FechaInicio AND FechaFin;
    END

    SET @Descuento = ROUND(@Subtotal * (@Porcentaje / 100.0), 2);
    IF @Descuento > @Subtotal
        SET @Descuento = @Subtotal;

    IF @Subtotal >= 40000 OR @Subtotal = 0
        SET @Envio = 0;

    SELECT
        @Subtotal AS Subtotal,
        @Descuento AS DescuentoAplicado,
        @Envio AS CostoEnvio,
        (@Subtotal - @Descuento + @Envio) AS TotalEstimado;
END;
GO

-- Compra
CREATE OR ALTER PROCEDURE dbo.SP_COMPRA_PROCESAR
    @IdCliente INT,
    @IdDireccion INT,
    @IdMetodoPago INT,
    @CodigoPromo VARCHAR(30) = NULL,
    @FechaPedido DATETIME = NULL,
    @IdPedidoGenerado INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @FechaActual DATETIME = COALESCE(@FechaPedido, GETDATE());
    DECLARE @IdCarrito INT;
    DECLARE @IdPromocion INT = NULL;
    DECLARE @PorcentajeDesc DECIMAL(5,2) = 0;
    DECLARE @Subtotal DECIMAL(10,2) = 0;
    DECLARE @DescuentoTotal DECIMAL(10,2) = 0;
    DECLARE @CostoEnvio DECIMAL(10,2) = 3500;
    DECLARE @TotalFinal DECIMAL(10,2) = 0;

    BEGIN TRY
        BEGIN TRANSACTION;

        IF NOT EXISTS (
            SELECT 1
            FROM dbo.DIRECCIONES
            WHERE IdDireccion = @IdDireccion
              AND IdCliente = @IdCliente
              AND Activa = 1
        )
            THROW 50010, 'La direccion no pertenece al cliente o esta inactiva.', 1;

        IF NOT EXISTS (
            SELECT 1
            FROM dbo.METODOS_PAGO
            WHERE IdMetodoPago = @IdMetodoPago
              AND Activo = 1
        )
            THROW 50011, 'El metodo de pago no es valido.', 1;

        SELECT @IdCarrito = IdCarrito
        FROM dbo.CARRITOS
        WHERE IdCliente = @IdCliente;

        IF @IdCarrito IS NULL
           OR NOT EXISTS (SELECT 1 FROM dbo.CARRITO_DETALLE WHERE IdCarrito = @IdCarrito)
            THROW 50012, 'El carrito esta vacio.', 1;

        IF EXISTS (
            SELECT 1
            FROM dbo.CARRITO_DETALLE
            INNER JOIN dbo.PRODUCTOS WITH (UPDLOCK, ROWLOCK)
                ON CARRITO_DETALLE.IdProducto = PRODUCTOS.IdProducto
            WHERE CARRITO_DETALLE.IdCarrito = @IdCarrito
              AND (PRODUCTOS.Activo = 0 OR PRODUCTOS.StockActual < CARRITO_DETALLE.Cantidad)
        )
            THROW 50013, 'Uno o mas productos no tienen stock suficiente o estan inactivos.', 1;

        IF @CodigoPromo IS NOT NULL
        BEGIN
            SELECT @IdPromocion = IdPromocion,
                   @PorcentajeDesc = PorcentajeDescuento
            FROM dbo.PROMOCIONES
            WHERE CodigoPromo = @CodigoPromo
              AND Activa = 1
              AND CAST(@FechaActual AS DATE) BETWEEN FechaInicio AND FechaFin;

            IF @IdPromocion IS NULL
                THROW 50014, 'El codigo de promocion no existe o esta vencido.', 1;
        END

        SELECT @Subtotal = SUM(CARRITO_DETALLE.Cantidad * PRODUCTOS.PrecioActual)
        FROM dbo.CARRITO_DETALLE
        INNER JOIN dbo.PRODUCTOS
            ON CARRITO_DETALLE.IdProducto = PRODUCTOS.IdProducto
        WHERE CARRITO_DETALLE.IdCarrito = @IdCarrito;

        SET @DescuentoTotal = ROUND(@Subtotal * (@PorcentajeDesc / 100.0), 2);
        IF @DescuentoTotal > @Subtotal
            SET @DescuentoTotal = @Subtotal;

        IF @Subtotal >= 40000
            SET @CostoEnvio = 0;

        SET @TotalFinal = (@Subtotal - @DescuentoTotal) + @CostoEnvio;

        INSERT INTO dbo.PEDIDOS
            (IdCliente, IdDireccion, IdPromocion, FechaPedido, EstadoActual, CostoEnvio, TotalPedido)
        VALUES
            (@IdCliente, @IdDireccion, @IdPromocion, @FechaActual, 'Confirmado', @CostoEnvio, @TotalFinal);

        SET @IdPedidoGenerado = SCOPE_IDENTITY();

        INSERT INTO dbo.PEDIDO_DETALLE
            (IdPedido, IdProducto, Cantidad, PrecioHistorico, CostoHistorico, DescuentoLinea)
        SELECT
            @IdPedidoGenerado,
            CARRITO_DETALLE.IdProducto,
            CARRITO_DETALLE.Cantidad,
            PRODUCTOS.PrecioActual,
            PRODUCTOS.CostoActual,
            ROUND((CARRITO_DETALLE.Cantidad * PRODUCTOS.PrecioActual) * (@PorcentajeDesc / 100.0), 2)
        FROM dbo.CARRITO_DETALLE
        INNER JOIN dbo.PRODUCTOS
            ON CARRITO_DETALLE.IdProducto = PRODUCTOS.IdProducto
        WHERE CARRITO_DETALLE.IdCarrito = @IdCarrito;

        UPDATE dbo.PRODUCTOS
        SET StockActual = PRODUCTOS.StockActual - CARRITO_DETALLE.Cantidad
        FROM dbo.PRODUCTOS
        INNER JOIN dbo.CARRITO_DETALLE
            ON PRODUCTOS.IdProducto = CARRITO_DETALLE.IdProducto
        WHERE CARRITO_DETALLE.IdCarrito = @IdCarrito;

        INSERT INTO dbo.MOVIMIENTOS_INVENTARIO
            (IdProducto, TipoMovimiento, Cantidad, Motivo, Responsable, FechaMovimiento)
        SELECT
            CARRITO_DETALLE.IdProducto,
            'SALIDA',
            -CARRITO_DETALLE.Cantidad,
            'Venta Pedido #' + CAST(@IdPedidoGenerado AS VARCHAR(20)),
            'SISTEMA_WEB',
            @FechaActual
        FROM dbo.CARRITO_DETALLE
        WHERE CARRITO_DETALLE.IdCarrito = @IdCarrito;

        INSERT INTO dbo.PAGOS
            (IdPedido, IdMetodoPago, MontoPagado, EstadoPago, FechaPago)
        VALUES
            (@IdPedidoGenerado, @IdMetodoPago, @TotalFinal, 'Aprobado', @FechaActual);

        INSERT INTO dbo.HISTORIAL_ESTADOS_PEDIDO
            (IdPedido, EstadoAnterior, EstadoNuevo, FechaCambio, Responsable)
        VALUES
            (@IdPedidoGenerado, NULL, 'Confirmado', @FechaActual, 'SISTEMA_WEB');

        DELETE FROM dbo.CARRITO_DETALLE
        WHERE IdCarrito = @IdCarrito;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

-- Seguimiento y cancelacion
CREATE OR ALTER PROCEDURE dbo.SP_PEDIDO_CAMBIAR_ESTADO
    @IdPedido INT,
    @NuevoEstado VARCHAR(20),
    @Responsable VARCHAR(60)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @EstadoActual VARCHAR(20);

    BEGIN TRY
        BEGIN TRANSACTION;

        SELECT @EstadoActual = EstadoActual
        FROM dbo.PEDIDOS WITH (UPDLOCK, ROWLOCK)
        WHERE IdPedido = @IdPedido;

        IF @EstadoActual IS NULL
            THROW 50020, 'El pedido no existe.', 1;

        IF @EstadoActual IN ('Entregado', 'Cancelado')
            THROW 50021, 'No se puede modificar un pedido Entregado o Cancelado.', 1;

        IF @NuevoEstado = 'Cancelado' AND @EstadoActual IN ('Enviado', 'Entregado')
            THROW 50022, 'Solo se puede cancelar antes del envio.', 1;

        IF @NuevoEstado = 'En preparacion' AND @EstadoActual <> 'Confirmado'
            THROW 50023, 'Para pasar a En preparacion el pedido debe estar Confirmado.', 1;

        IF @NuevoEstado = 'Enviado' AND @EstadoActual <> 'En preparacion'
            THROW 50024, 'Para pasar a Enviado el pedido debe estar En preparacion.', 1;

        IF @NuevoEstado = 'Entregado' AND @EstadoActual <> 'Enviado'
            THROW 50025, 'Para pasar a Entregado el pedido debe estar Enviado.', 1;

        UPDATE dbo.PEDIDOS
        SET EstadoActual = @NuevoEstado
        WHERE IdPedido = @IdPedido;

        INSERT INTO dbo.HISTORIAL_ESTADOS_PEDIDO
            (IdPedido, EstadoAnterior, EstadoNuevo, FechaCambio, Responsable)
        VALUES
            (@IdPedido, @EstadoActual, @NuevoEstado, GETDATE(), @Responsable);

        IF @NuevoEstado = 'Cancelado'
        BEGIN
            UPDATE dbo.PRODUCTOS
            SET StockActual = PRODUCTOS.StockActual + PEDIDO_DETALLE.Cantidad
            FROM dbo.PRODUCTOS
            INNER JOIN dbo.PEDIDO_DETALLE
                ON PRODUCTOS.IdProducto = PEDIDO_DETALLE.IdProducto
            WHERE PEDIDO_DETALLE.IdPedido = @IdPedido;

            INSERT INTO dbo.MOVIMIENTOS_INVENTARIO
                (IdProducto, TipoMovimiento, Cantidad, Motivo, Responsable)
            SELECT
                IdProducto,
                'ENTRADA',
                Cantidad,
                'Reintegro por cancelacion Pedido #' + CAST(@IdPedido AS VARCHAR(20)),
                @Responsable
            FROM dbo.PEDIDO_DETALLE
            WHERE IdPedido = @IdPedido;

            UPDATE dbo.PAGOS
            SET EstadoPago = 'Reembolsado'
            WHERE IdPedido = @IdPedido;
        END

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE dbo.SP_PEDIDO_CONSULTAR_HISTORIAL
    @IdCliente INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        PEDIDOS.IdPedido,
        PEDIDOS.FechaPedido,
        PEDIDOS.EstadoActual,
        PEDIDOS.TotalPedido,
        HISTORIAL_ESTADOS_PEDIDO.EstadoAnterior,
        HISTORIAL_ESTADOS_PEDIDO.EstadoNuevo,
        HISTORIAL_ESTADOS_PEDIDO.FechaCambio,
        HISTORIAL_ESTADOS_PEDIDO.Responsable
    FROM dbo.PEDIDOS
    INNER JOIN dbo.HISTORIAL_ESTADOS_PEDIDO
        ON PEDIDOS.IdPedido = HISTORIAL_ESTADOS_PEDIDO.IdPedido
    WHERE PEDIDOS.IdCliente = @IdCliente
    ORDER BY PEDIDOS.IdPedido, HISTORIAL_ESTADOS_PEDIDO.FechaCambio;
END;
GO

-- Inventario y resenas
CREATE OR ALTER PROCEDURE dbo.SP_INVENTARIO_MOVIMIENTO
    @IdProducto INT,
    @TipoMovimiento VARCHAR(20),
    @Cantidad INT,
    @Motivo VARCHAR(150),
    @Responsable VARCHAR(60)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        IF @TipoMovimiento = 'ENTRADA' AND @Cantidad <= 0
            THROW 50030, 'Una entrada debe tener cantidad positiva.', 1;

        IF @TipoMovimiento = 'SALIDA' AND @Cantidad >= 0
            THROW 50031, 'Una salida debe registrarse con cantidad negativa.', 1;

        UPDATE dbo.PRODUCTOS
        SET StockActual = StockActual + @Cantidad
        WHERE IdProducto = @IdProducto;

        INSERT INTO dbo.MOVIMIENTOS_INVENTARIO
            (IdProducto, TipoMovimiento, Cantidad, Motivo, Responsable)
        VALUES
            (@IdProducto, @TipoMovimiento, @Cantidad, @Motivo, @Responsable);

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE dbo.SP_INVENTARIO_STOCK_BAJO
AS
BEGIN
    SET NOCOUNT ON;
    SELECT *
    FROM dbo.VW_INVENTARIO_CRITICO
    ORDER BY UnidadesFaltantes DESC;
END;
GO

CREATE OR ALTER PROCEDURE dbo.SP_RESENA_INSERTAR
    @IdCliente INT,
    @IdProducto INT,
    @Calificacion INT,
    @Comentario VARCHAR(300)
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.RESENAS (IdCliente, IdProducto, Calificacion, Comentario)
    VALUES (@IdCliente, @IdProducto, @Calificacion, @Comentario);
END;
GO