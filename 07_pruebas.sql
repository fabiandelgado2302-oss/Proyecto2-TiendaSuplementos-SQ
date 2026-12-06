USE TiendaSuplementosDB;
GO

-- 1. Prueba de integracion: Flujo completo de compra y entrega
DECLARE @IdClientePrueba INT;
DECLARE @IdPedidoPrueba INT;

EXEC dbo.SP_CLIENTE_INSERTAR
    @NombreCompleto = 'Cliente Flujo Completo',
    @Correo = 'flujo@correo.cr',
    @Telefono = '8999-9999',
    @Provincia = 'San Jose',
    @Canton = 'Escazu',
    @DetalleExacto = 'San Rafael, 200m norte',
    @IdGenerado = @IdClientePrueba OUTPUT;

EXEC dbo.SP_CARRITO_AGREGAR_ITEM @IdCliente = @IdClientePrueba, @IdProducto = 1, @Cantidad = 1;
EXEC dbo.SP_CARRITO_RESUMEN @IdCliente = @IdClientePrueba, @CodigoPromo = 'VERANO10';

EXEC dbo.SP_COMPRA_PROCESAR
    @IdCliente = @IdClientePrueba,
    @IdDireccion = 21,
    @IdMetodoPago = 2,
    @CodigoPromo = 'VERANO10',
    @IdPedidoGenerado = @IdPedidoPrueba OUTPUT;

EXEC dbo.SP_PEDIDO_CAMBIAR_ESTADO @IdPedidoPrueba, 'En preparacion', 'bodega_cr';
EXEC dbo.SP_PEDIDO_CAMBIAR_ESTADO @IdPedidoPrueba, 'Enviado', 'bodega_cr';
EXEC dbo.SP_PEDIDO_CAMBIAR_ESTADO @IdPedidoPrueba, 'Entregado', 'mensajero_cr';

EXEC dbo.SP_RESENA_INSERTAR @IdCliente = @IdClientePrueba, @IdProducto = 1, @Calificacion = 5, @Comentario = 'Todo perfecto.';
EXEC dbo.SP_PEDIDO_CONSULTAR_HISTORIAL @IdCliente = @IdClientePrueba;
GO

-- 2. Pruebas negativas (errores esperados capturados con TRY/CATCH)

-- Error 1: Comprar con stock insuficiente
BEGIN TRY
    EXEC dbo.SP_CARRITO_AGREGAR_ITEM @IdCliente = 16, @IdProducto = 46, @Cantidad = 500;
    DECLARE @IdPedErr INT;
    EXEC dbo.SP_COMPRA_PROCESAR @IdCliente = 16, @IdDireccion = 16, @IdMetodoPago = 1, @IdPedidoGenerado = @IdPedErr OUTPUT;
END TRY
BEGIN CATCH
    SELECT 'OK - Error stock insuficiente capturado' AS Prueba, ERROR_MESSAGE() AS Mensaje;
    DELETE FROM dbo.CARRITO_DETALLE WHERE IdCarrito IN (SELECT IdCarrito FROM dbo.CARRITOS WHERE IdCliente = 16);
END CATCH;
GO

-- Error 2: Promocion vencida
BEGIN TRY
    EXEC dbo.SP_CARRITO_AGREGAR_ITEM @IdCliente = 16, @IdProducto = 2, @Cantidad = 1;
    DECLARE @IdPedErr2 INT;
    EXEC dbo.SP_COMPRA_PROCESAR @IdCliente = 16, @IdDireccion = 16, @IdMetodoPago = 1, @CodigoPromo = 'VENCIDA20', @IdPedidoGenerado = @IdPedErr2 OUTPUT;
END TRY
BEGIN CATCH
    SELECT 'OK - Error promo vencida capturado' AS Prueba, ERROR_MESSAGE() AS Mensaje;
    DELETE FROM dbo.CARRITO_DETALLE WHERE IdCarrito IN (SELECT IdCarrito FROM dbo.CARRITOS WHERE IdCliente = 16);
END CATCH;
GO

-- Error 3: Cancelar un pedido ya entregado
BEGIN TRY
    EXEC dbo.SP_PEDIDO_CAMBIAR_ESTADO @IdPedido = 1, @NuevoEstado = 'Cancelado', @Responsable = 'admin_tienda';
END TRY
BEGIN CATCH
    SELECT 'OK - Error cancelacion bloqueada capturado' AS Prueba, ERROR_MESSAGE() AS Mensaje;
END CATCH;
GO

-- Error 4: Resenar producto no comprado
BEGIN TRY
    EXEC dbo.SP_RESENA_INSERTAR @IdCliente = 20, @IdProducto = 5, @Calificacion = 4, @Comentario = 'Intento sin compra';
END TRY
BEGIN CATCH
    SELECT 'OK - Error resena sin compra capturado' AS Prueba, ERROR_MESSAGE() AS Mensaje;
END CATCH;
GO

-- 3. Ejecucion de los 10 reportes y las 5 extracciones
EXEC dbo.SP_REPORTE_R1_TOP_CLIENTES;
EXEC dbo.SP_REPORTE_R2_MATRIZ_CLIENTE_CATEGORIA;
EXEC dbo.SP_REPORTE_R3_VENTAS_MENSUALES_MARCA @Anio = 2026;
EXEC dbo.SP_REPORTE_R4_EVOLUCION_MENSUAL @Anio = 2026;
EXEC dbo.SP_REPORTE_R5_TOP_PRODUCTOS;
EXEC dbo.SP_REPORTE_R6_INVENTARIO_CRITICO;
EXEC dbo.SP_REPORTE_R7_RENTABILIDAD @AgruparPor = 'CATEGORIA';
EXEC dbo.SP_REPORTE_R8_CLIENTES_SIN_COMPRAS;
EXEC dbo.SP_REPORTE_R9_COMPARACION_TEMPORAL @Anio = 2026;
EXEC dbo.SP_REPORTE_R10_RESUMEN_PEDIDOS;

EXEC dbo.SP_ANALITICA_A1_DETALLE_VENTAS;
EXEC dbo.SP_ANALITICA_A2_SERIE_MENSUAL_LARGA @Anio = 2026;
EXEC dbo.SP_ANALITICA_A3_PERFIL_CLIENTES_CORTE @FechaCorte = '2026-12-05';
EXEC dbo.SP_ANALITICA_A4_CANASTA_PRODUCTOS;
EXEC dbo.SP_ANALITICA_A5_CALIDAD_DATOS;
GO