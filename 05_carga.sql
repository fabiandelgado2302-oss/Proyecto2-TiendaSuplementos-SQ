USE TiendaSuplementosDB;
GO

SET NOCOUNT ON;
SET XACT_ABORT ON;
GO

BEGIN TRY
    BEGIN TRANSACTION;

    -- Catalogos iniciales
    INSERT INTO dbo.ROLES (NombreRole)
    VALUES ('Administrador'), ('Operador'), ('Cliente');

    INSERT INTO dbo.USUARIOS (IdRole, NombreUsuario, ClaveHash)
    VALUES (1, 'admin_tienda', 'HASH_ADMIN_2026'),
           (2, 'bodega_cr', 'HASH_BODEGA_2026');

    INSERT INTO dbo.METODOS_PAGO (NombreMetodo)
    VALUES ('Tarjeta Credito/Debito'), ('SINPE Movil'), ('Transferencia Bancaria');

    -- 5 Promociones
    INSERT INTO dbo.PROMOCIONES (CodigoPromo, Descripcion, PorcentajeDescuento, FechaInicio, FechaFin, Activa)
    VALUES
        ('VERANO10',  'Descuento general 10%',  10.00, '2026-01-01', '2026-12-31', 1),
        ('VENCIDA20', 'Promo pasada 20%',       20.00, '2026-01-01', '2026-05-31', 1),
        ('PROTE15',   'Especial proteinas 15%', 15.00, '2026-07-01', '2026-12-31', 1),
        ('CYBER25',   'Cyber Monday 25%',       25.00, '2026-11-25', '2026-12-10', 1),
        ('INACTIVA5', 'Cupon deshabilitado 5%',  5.00, '2026-01-01', '2026-12-31', 0);

    -- 10 Marcas
    DECLARE @IdTmp INT;
    EXEC dbo.SP_MARCA_INSERTAR 'Optimum Nutrition', @IdTmp OUTPUT;
    EXEC dbo.SP_MARCA_INSERTAR 'Dymatize',          @IdTmp OUTPUT;
    EXEC dbo.SP_MARCA_INSERTAR 'MuscleTech',        @IdTmp OUTPUT;
    EXEC dbo.SP_MARCA_INSERTAR 'BSN',               @IdTmp OUTPUT;
    EXEC dbo.SP_MARCA_INSERTAR 'Universal',         @IdTmp OUTPUT;
    EXEC dbo.SP_MARCA_INSERTAR 'Cellucor',          @IdTmp OUTPUT;
    EXEC dbo.SP_MARCA_INSERTAR 'Applied Nutrition', @IdTmp OUTPUT;
    EXEC dbo.SP_MARCA_INSERTAR 'Sascha Fitness',    @IdTmp OUTPUT;
    EXEC dbo.SP_MARCA_INSERTAR 'Nutrex',            @IdTmp OUTPUT;
    EXEC dbo.SP_MARCA_INSERTAR 'Gatorade',          @IdTmp OUTPUT;

    -- 10 Categorias
    EXEC dbo.SP_CATEGORIA_INSERTAR 'Proteina Whey',     @IdTmp OUTPUT;
    EXEC dbo.SP_CATEGORIA_INSERTAR 'Proteina Isolada',  @IdTmp OUTPUT;
    EXEC dbo.SP_CATEGORIA_INSERTAR 'Creatina',          @IdTmp OUTPUT;
    EXEC dbo.SP_CATEGORIA_INSERTAR 'Pre-Entreno',       @IdTmp OUTPUT;
    EXEC dbo.SP_CATEGORIA_INSERTAR 'Aminoacidos BCAA',  @IdTmp OUTPUT;
    EXEC dbo.SP_CATEGORIA_INSERTAR 'Quemadores',        @IdTmp OUTPUT;
    EXEC dbo.SP_CATEGORIA_INSERTAR 'Vitaminas',         @IdTmp OUTPUT;
    EXEC dbo.SP_CATEGORIA_INSERTAR 'Ganadores de Peso', @IdTmp OUTPUT;
    EXEC dbo.SP_CATEGORIA_INSERTAR 'Barras Proteicas',  @IdTmp OUTPUT;
    EXEC dbo.SP_CATEGORIA_INSERTAR 'Hidratacion',       @IdTmp OUTPUT;

    -- 50 Productos y su entrada inicial de inventario
    DECLARE @ContadorProd INT = 1;
    DECLARE @SKU VARCHAR(30);
    DECLARE @NombreProd VARCHAR(100);
    DECLARE @IdMarca INT;
    DECLARE @IdCat INT;
    DECLARE @Precio DECIMAL(10,2);
    DECLARE @Costo DECIMAL(10,2);
    DECLARE @StockInicial INT;

    WHILE @ContadorProd <= 50
    BEGIN
        SET @SKU = 'SUP-' + RIGHT('000' + CAST(@ContadorProd AS VARCHAR(5)), 3);
        SET @NombreProd = 'Suplemento Deportivo Pro #' + CAST(@ContadorProd AS VARCHAR(5));
        SET @IdMarca = ((@ContadorProd - 1) % 10) + 1;
        SET @IdCat = ((@ContadorProd - 1) % 10) + 1;
        SET @Precio = 15000 + (@ContadorProd * 750);
        SET @Costo = ROUND(@Precio * 0.60, 2);

        EXEC dbo.SP_PRODUCTO_INSERTAR
            @SKU = @SKU,
            @NombreProducto = @NombreProd,
            @IdMarca = @IdMarca,
            @IdCategoria = @IdCat,
            @PrecioActual = @Precio,
            @CostoActual = @Costo,
            @StockActual = 0,
            @StockMinimo = 8,
            @IdGenerado = @IdTmp OUTPUT;

        SET @StockInicial = CASE WHEN @ContadorProd >= 46 THEN 4 ELSE 30 END;

        EXEC dbo.SP_INVENTARIO_MOVIMIENTO
            @IdProducto = @ContadorProd,
            @TipoMovimiento = 'ENTRADA',
            @Cantidad = @StockInicial,
            @Motivo = 'Carga inicial de inventario',
            @Responsable = 'bodega_cr';

        SET @ContadorProd = @ContadorProd + 1;
    END;

    INSERT INTO dbo.IMAGENES_PRODUCTO (IdProducto, UrlImagen, EsPrincipal)
    VALUES (1, 'https://tienda.cr/img/sup001.jpg', 1),
           (2, 'https://tienda.cr/img/sup002.jpg', 1),
           (3, 'https://tienda.cr/img/sup003.jpg', 1);

    -- 20 Clientes
    DECLARE @ContadorCli INT = 1;
    DECLARE @NombreCli VARCHAR(100);
    DECLARE @CorreoCli VARCHAR(100);
    DECLARE @DireccionCli VARCHAR(200);

    WHILE @ContadorCli <= 20
    BEGIN
        SET @NombreCli = 'Cliente Prueba ' + CAST(@ContadorCli AS VARCHAR(5));
        SET @CorreoCli = 'cliente' + CAST(@ContadorCli AS VARCHAR(5)) + '@correo.cr';
        SET @DireccionCli = 'Residencial Los Laureles, Casa #' + CAST(@ContadorCli AS VARCHAR(5));

        EXEC dbo.SP_CLIENTE_INSERTAR
            @NombreCompleto = @NombreCli,
            @Correo = @CorreoCli,
            @Telefono = '8800-0000',
            @Provincia = 'San Jose',
            @Canton = 'Escazu',
            @DetalleExacto = @DireccionCli,
            @IdGenerado = @IdTmp OUTPUT;

        SET @ContadorCli = @ContadorCli + 1;
    END;

    -- 30 Pedidos
    DECLARE @C INT = 1;
    DECLARE @IdPed INT;
    DECLARE @FechaPed1 DATETIME;
    DECLARE @FechaPed2 DATETIME;
    DECLARE @Promo VARCHAR(30);
    DECLARE @MetodoPagoTmp INT;
    DECLARE @ProdTmp1 INT;
    DECLARE @ProdTmp2 INT;

    WHILE @C <= 15
    BEGIN
        SET @FechaPed1 = CASE WHEN @C <= 8 THEN DATEADD(DAY, @C, '2026-07-05 10:00:00')
                              ELSE DATEADD(DAY, @C, '2026-08-05 14:00:00') END;
        SET @Promo = CASE WHEN @C % 3 = 0 THEN 'VERANO10' ELSE NULL END;
        SET @MetodoPagoTmp = ((@C - 1) % 3) + 1;
        SET @ProdTmp1 = @C + 10;

        EXEC dbo.SP_CARRITO_AGREGAR_ITEM @IdCliente = @C, @IdProducto = @C,        @Cantidad = 2;
        EXEC dbo.SP_CARRITO_AGREGAR_ITEM @IdCliente = @C, @IdProducto = @ProdTmp1, @Cantidad = 1;

        EXEC dbo.SP_COMPRA_PROCESAR
            @IdCliente = @C,
            @IdDireccion = @C,
            @IdMetodoPago = @MetodoPagoTmp,
            @CodigoPromo = @Promo,
            @FechaPedido = @FechaPed1,
            @IdPedidoGenerado = @IdPed OUTPUT;

        EXEC dbo.SP_PEDIDO_CAMBIAR_ESTADO @IdPed, 'En preparacion', 'bodega_cr';
        EXEC dbo.SP_PEDIDO_CAMBIAR_ESTADO @IdPed, 'Enviado',        'bodega_cr';
        EXEC dbo.SP_PEDIDO_CAMBIAR_ESTADO @IdPed, 'Entregado',      'mensajero_cr';

        SET @FechaPed2 = CASE WHEN @C <= 8 THEN DATEADD(DAY, @C, '2026-10-05 11:30:00')
                              ELSE DATEADD(DAY, @C, '2026-11-05 16:15:00') END;
        SET @ProdTmp1 = @C + 5;
        SET @ProdTmp2 = @C + 20;

        EXEC dbo.SP_CARRITO_AGREGAR_ITEM @IdCliente = @C, @IdProducto = @ProdTmp1, @Cantidad = 1;
        EXEC dbo.SP_CARRITO_AGREGAR_ITEM @IdCliente = @C, @IdProducto = @ProdTmp2, @Cantidad = 2;
        IF @C <= 5
            EXEC dbo.SP_CARRITO_AGREGAR_ITEM @IdCliente = @C, @IdProducto = 1, @Cantidad = 1;

        EXEC dbo.SP_COMPRA_PROCESAR
            @IdCliente = @C,
            @IdDireccion = @C,
            @IdMetodoPago = 1,
            @CodigoPromo = NULL,
            @FechaPedido = @FechaPed2,
            @IdPedidoGenerado = @IdPed OUTPUT;

        SET @C = @C + 1;
    END;

    -- Dejar el pedido 30 cancelado para historial
    EXEC dbo.SP_PEDIDO_CAMBIAR_ESTADO @IdPedido = 30, @NuevoEstado = 'Cancelado', @Responsable = 'admin_tienda';

    -- 20 Resenas sobre productos entregados
    DECLARE @R INT = 1;
    WHILE @R <= 15
    BEGIN
        EXEC dbo.SP_RESENA_INSERTAR @IdCliente = @R, @IdProducto = @R, @Calificacion = 5, @Comentario = 'Excelente calidad y entrega rapida.';
        SET @R = @R + 1;
    END;

    EXEC dbo.SP_RESENA_INSERTAR 1, 11, 4, 'Buen sabor, se disuelve bien.';
    EXEC dbo.SP_RESENA_INSERTAR 2, 12, 5, 'Muy recomendado.';
    EXEC dbo.SP_RESENA_INSERTAR 3, 13, 4, 'Cumple lo que promete.';
    EXEC dbo.SP_RESENA_INSERTAR 4, 14, 3, 'Un poco dulce para mi gusto.';
    EXEC dbo.SP_RESENA_INSERTAR 5, 15, 5, 'Volveria a comprar sin duda.';

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO