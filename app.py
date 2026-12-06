import streamlit as st
import pyodbc
import pandas as pd

st.set_page_config(page_title="Tienda de Suplementos", layout="wide")
st.title("Tienda de Suplementos CR")

def conectar():
    return pyodbc.connect(
        "DRIVER={ODBC Driver 17 for SQL Server};"
        "SERVER=localhost;"
        "DATABASE=TiendaSuplementosDB;"
        "Trusted_Connection=yes;"
    )

def consultar_sql(query, params=()):
    conn = conectar()
    df = pd.read_sql(query, conn, params=params)
    conn.close()
    return df

menu = st.sidebar.selectbox(
    "Seleccione una pantalla:",
    ["1. Catalogo de Productos", "2. Carrito y Compra", "3. Pedidos e Inventario"]
)

if menu == "1. Catalogo de Productos":
    st.subheader("Catalogo de Suplementos")

    col1, col2 = st.columns(2)
    with col1:
        buscar_nombre = st.text_input("Buscar por nombre:", "")
    with col2:
        solo_activos = st.checkbox("Solo productos activos", value=True)

    nombre_param = buscar_nombre if buscar_nombre.strip() != "" else None
    activo_param = 1 if solo_activos else None

    df_catalogo = consultar_sql(
        "EXEC dbo.SP_CATALOGO_BUSCAR @Nombre = ?, @SoloActivos = ?",
        (nombre_param, activo_param)
    )
    st.dataframe(df_catalogo, use_container_width=True)

elif menu == "2. Carrito y Compra":
    st.subheader("Simulador de Carrito y Compra")

    df_clientes = consultar_sql("SELECT IdCliente, NombreCompleto FROM dbo.CLIENTES WHERE Activo = 1")
    opciones_clientes = dict(zip(df_clientes["NombreCompleto"], df_clientes["IdCliente"]))
    cliente_sel = st.selectbox("Cliente:", list(opciones_clientes.keys()))
    id_cliente = int(opciones_clientes[cliente_sel])

    st.markdown("**Agregar producto al carrito**")
    df_prods = consultar_sql("SELECT IdProducto, SKU, NombreProducto, PrecioActual, StockActual FROM dbo.PRODUCTOS WHERE Activo = 1")
    df_prods["Etiqueta"] = df_prods["SKU"] + " - " + df_prods["NombreProducto"] + " (Stock: " + df_prods["StockActual"].astype(str) + ")"
    opciones_prods = dict(zip(df_prods["Etiqueta"], df_prods["IdProducto"]))

    col1, col2 = st.columns([3, 1])
    with col1:
        prod_sel = st.selectbox("Producto:", list(opciones_prods.keys()))
    with col2:
        cantidad = st.number_input("Cantidad:", min_value=1, max_value=50, value=1)

    if st.button("Agregar al carrito"):
        try:
            conn = conectar()
            cursor = conn.cursor()
            cursor.execute(
                "EXEC dbo.SP_CARRITO_AGREGAR_ITEM @IdCliente = ?, @IdProducto = ?, @Cantidad = ?",
                (id_cliente, int(opciones_prods[prod_sel]), int(cantidad))
            )
            conn.commit()
            conn.close()
            st.success("Producto agregado al carrito.")
        except Exception as e:
            st.error(f"Error: {e}")

    st.divider()
    st.markdown("**Resumen actual del carrito**")
    codigo_promo = st.text_input("Codigo promocional (opcional, ej: VERANO10):", "")
    promo_param = codigo_promo.strip() if codigo_promo.strip() != "" else None

    df_items = consultar_sql(
        """
        SELECT P.SKU, P.NombreProducto, CD.Cantidad, P.PrecioActual,
               (CD.Cantidad * P.PrecioActual) AS SubtotalLinea
        FROM dbo.CARRITOS C
        INNER JOIN dbo.CARRITO_DETALLE CD ON C.IdCarrito = CD.IdCarrito
        INNER JOIN dbo.PRODUCTOS P ON CD.IdProducto = P.IdProducto
        WHERE C.IdCliente = ?
        """,
        (id_cliente,)
    )
    st.dataframe(df_items, use_container_width=True)

    df_resumen = consultar_sql(
        "EXEC dbo.SP_CARRITO_RESUMEN @IdCliente = ?, @CodigoPromo = ?",
        (id_cliente, promo_param)
    )
    st.table(df_resumen)

    df_dirs = consultar_sql("SELECT IdDireccion, Canton + ' - ' + DetalleExacto AS Dir FROM dbo.DIRECCIONES WHERE IdCliente = ?", (id_cliente,))
    df_pagos = consultar_sql("SELECT IdMetodoPago, NombreMetodo FROM dbo.METODOS_PAGO WHERE Activo = 1")

    if not df_dirs.empty:
        opciones_dir = dict(zip(df_dirs["Dir"], df_dirs["IdDireccion"]))
        opciones_pago = dict(zip(df_pagos["NombreMetodo"], df_pagos["IdMetodoPago"]))

        col_d, col_p = st.columns(2)
        with col_d:
            dir_sel = st.selectbox("Direccion de entrega:", list(opciones_dir.keys()))
        with col_p:
            pago_sel = st.selectbox("Metodo de pago:", list(opciones_pago.keys()))

        if st.button("Confirmar Compra"):
            try:
                conn = conectar()
                cursor = conn.cursor()
                sql_compra = """
                DECLARE @IdPed INT;
                EXEC dbo.SP_COMPRA_PROCESAR
                    @IdCliente = ?,
                    @IdDireccion = ?,
                    @IdMetodoPago = ?,
                    @CodigoPromo = ?,
                    @IdPedidoGenerado = @IdPed OUTPUT;
                SELECT @IdPed AS IdPedido;
                """
                cursor.execute(
                    sql_compra,
                    (id_cliente, int(opciones_dir[dir_sel]), int(opciones_pago[pago_sel]), promo_param)
                )
                row = cursor.fetchone()
                conn.commit()
                conn.close()
                st.success(f"Compra procesada correctamente. Pedido generado: #{row[0]}")
            except Exception as e:
                st.error(f"No se pudo procesar la compra: {e}")

elif menu == "3. Pedidos e Inventario":
    st.subheader("Gestion de Pedidos")

    df_pedidos = consultar_sql("EXEC dbo.SP_REPORTE_R10_RESUMEN_PEDIDOS")
    st.dataframe(df_pedidos, use_container_width=True)

    col1, col2, col3 = st.columns(3)
    with col1:
        id_pedido = st.number_input("ID de Pedido:", min_value=1, value=1)
    with col2:
        nuevo_estado = st.selectbox("Nuevo estado:", ["En preparacion", "Enviado", "Entregado", "Cancelado"])
    with col3:
        responsable = st.text_input("Responsable:", "admin_tienda")

    if st.button("Actualizar Estado"):
        try:
            conn = conectar()
            cursor = conn.cursor()
            cursor.execute(
                "EXEC dbo.SP_PEDIDO_CAMBIAR_ESTADO @IdPedido = ?, @NuevoEstado = ?, @Responsable = ?",
                (int(id_pedido), nuevo_estado, responsable)
            )
            conn.commit()
            conn.close()
            st.success(f"Pedido #{id_pedido} actualizado a '{nuevo_estado}'.")
        except Exception as e:
            st.error(f"Error al cambiar estado: {e}")

    st.divider()
    st.subheader("Inventario Critico (Bajo Stock Minimo)")
    df_critico = consultar_sql("EXEC dbo.SP_REPORTE_R6_INVENTARIO_CRITICO")
    st.dataframe(df_critico, use_container_width=True)