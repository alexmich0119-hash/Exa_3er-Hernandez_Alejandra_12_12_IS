<%@ page import="java.sql.*" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
    request.setCharacterEncoding("UTF-8");

    if ("1".equals(request.getParameter("salir"))) {
        session.invalidate();
        response.sendRedirect("login.jsp");
        return;
    }

    String adminUsuario = (String) session.getAttribute("adminUsuario");
    if (adminUsuario == null || adminUsuario.trim().isEmpty()) {
        response.sendRedirect("login.jsp");
        return;
    }
%>
<%@ include file="conexion.jsp" %>
<%
    String aviso = "";
    String tipoAviso = "aviso-ok";

    String editIdStr = request.getParameter("editar_id");
    String editTitulo = "";
    String editTipo = "";
    String editRecurso = "";
    boolean modoEdicion = false;

    if (con != null && editIdStr != null && !editIdStr.trim().isEmpty()) {
        PreparedStatement psSel = null;
        ResultSet rsSel = null;
        try {
            int idEditar = Integer.parseInt(editIdStr.trim());
            psSel = con.prepareStatement(
                "SELECT id_contenido, titulo, categoria_tipo, recurso_o_imagen FROM contenidos WHERE id_contenido = ?"
            );
            psSel.setInt(1, idEditar);
            rsSel = psSel.executeQuery();
            if (rsSel.next()) {
                modoEdicion = true;
                editTitulo = rsSel.getString("titulo");
                editTipo = rsSel.getString("categoria_tipo");
                editRecurso = rsSel.getString("recurso_o_imagen");
            }
        } catch (Exception e) {
            aviso = "Error al cargar registro para editar: " + e.getMessage();
            tipoAviso = "aviso-error";
        } finally {
            try { if (rsSel != null) rsSel.close(); } catch (Exception ignored) {}
            try { if (psSel != null) psSel.close(); } catch (Exception ignored) {}
        }
    }

    if ("POST".equalsIgnoreCase(request.getMethod())) {
        String accion = request.getParameter("accion");

        if ("eliminar".equals(accion)) {
            String idEliminarStr = request.getParameter("id_contenido");
            if (con != null && idEliminarStr != null && !idEliminarStr.trim().isEmpty()) {
                PreparedStatement psDel = null;
                try {
                    psDel = con.prepareStatement("DELETE FROM contenidos WHERE id_contenido = ?");
                    psDel.setInt(1, Integer.parseInt(idEliminarStr.trim()));
                    int borradas = psDel.executeUpdate();
                    if (borradas > 0) {
                        aviso = "Contenido eliminado correctamente de bd_guia_excel.";
                        tipoAviso = "aviso-ok";
                    } else {
                        aviso = "No se encontró el contenido a eliminar.";
                        tipoAviso = "aviso-error";
                    }
                } catch (Exception e) {
                    aviso = "Error al eliminar contenido: " + e.getMessage();
                    tipoAviso = "aviso-error";
                } finally {
                    try { if (psDel != null) psDel.close(); } catch (Exception ignored) {}
                }
            }
        } else if ("actualizar".equals(accion)) {
            String idActStr = request.getParameter("id_contenido");
            String campo1 = request.getParameter("campo1");
            String campo2 = request.getParameter("campo2");
            String campo3 = request.getParameter("campo3");

            if (con != null && idActStr != null && !idActStr.trim().isEmpty()
                && campo1 != null && !campo1.trim().isEmpty()
                && campo2 != null && !campo2.trim().isEmpty()
                && campo3 != null && !campo3.trim().isEmpty()) {

                PreparedStatement psUpd = null;
                try {
                    psUpd = con.prepareStatement(
                        "UPDATE contenidos SET titulo = ?, categoria_tipo = ?, recurso_o_imagen = ? WHERE id_contenido = ?"
                    );
                    psUpd.setString(1, campo1.trim());
                    psUpd.setString(2, campo2.trim());
                    psUpd.setString(3, campo3.trim());
                    psUpd.setInt(4, Integer.parseInt(idActStr.trim()));
                    int actualizadas = psUpd.executeUpdate();
                    if (actualizadas > 0) {
                        aviso = "Contenido actualizado correctamente en bd_guia_excel.";
                        tipoAviso = "aviso-ok";
                    }
                } catch (Exception e) {
                    aviso = "Error al actualizar contenido: " + e.getMessage();
                    tipoAviso = "aviso-error";
                } finally {
                    try { if (psUpd != null) psUpd.close(); } catch (Exception ignored) {}
                }
            } else {
                aviso = "Completa los 3 campos obligatorios para actualizar.";
                tipoAviso = "aviso-error";
            }
        } else {
            String campo1 = request.getParameter("campo1");
            String campo2 = request.getParameter("campo2");
            String campo3 = request.getParameter("campo3");

            if (campo1 != null && !campo1.trim().isEmpty()
                && campo2 != null && !campo2.trim().isEmpty()
                && campo3 != null && !campo3.trim().isEmpty()
                && con != null) {

                PreparedStatement psIns = null;
                try {
                    psIns = con.prepareStatement(
                        "INSERT INTO contenidos (titulo, categoria_tipo, recurso_o_imagen) VALUES (?, ?, ?)"
                    );
                    psIns.setString(1, campo1.trim());
                    psIns.setString(2, campo2.trim());
                    psIns.setString(3, campo3.trim());
                    int filas = psIns.executeUpdate();
                    if (filas > 0) {
                        aviso = "Contenido guardado correctamente en bd_guia_excel.";
                        tipoAviso = "aviso-ok";
                    }
                } catch (Exception e) {
                    aviso = "Error al guardar contenido: " + e.getMessage();
                    tipoAviso = "aviso-error";
                } finally {
                    try { if (psIns != null) psIns.close(); } catch (Exception ignored) {}
                }
            } else {
                aviso = "Completa los 3 campos obligatorios.";
                tipoAviso = "aviso-error";
            }
        }
    }

    String msgConfirm = modoEdicion
        ? "¿Confirmas que deseas actualizar este contenido?"
        : "¿Confirmas que deseas guardar este nuevo contenido?";
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Nuevo Contenido - Guía Excel e IA Generativa</title>
    <link rel="stylesheet" href="css/estilos.css">
    <link rel="stylesheet" href="css/index.css">
    <link rel="stylesheet" href="css/login.css">
    <link rel="stylesheet" href="css/nuevo_contenido.css">
</head>
<body>
    <header class="encabezado-clasico">
        <div>
            <h1>Nuevo Contenido</h1>
            <p>Administrador: <strong><%= adminUsuario %></strong></p>
        </div>
        <div class="barra-acciones">
            <a href="index.jsp" class="btn-enlace">Ver catálogo</a>
            <a href="nuevo_contenido.jsp?salir=1" class="btn-enlace">Cerrar sesión</a>
        </div>
    </header>

    <main class="contenedor-principal">
        <% if (errorConexion != null) { %>
            <div class="aviso-error">Error de conexión a MySQL: <%= errorConexion %></div>
        <% } %>

        <section class="caja-formulario">
            <h2><%= modoEdicion ? "Editar Contenido #" + editIdStr : "Registrar Contenido" %></h2>
            <% if (!aviso.isEmpty()) { %>
                <div class="<%= tipoAviso %>"><%= aviso %></div>
            <% } %>

            <form method="post" action="nuevo_contenido.jsp"
                  onsubmit="return confirm('<%= msgConfirm %>');">
                <input type="hidden" name="accion" value="<%= modoEdicion ? "actualizar" : "insertar" %>">
                <% if (modoEdicion) { %>
                    <input type="hidden" name="id_contenido" value="<%= editIdStr %>">
                <% } %>

                <label for="campo1">1. Título</label>
                <input type="text" id="campo1" name="campo1" value="<%= editTitulo %>" required>

                <label for="campo2">2. Categoría / Tipo</label>
                <input type="text" id="campo2" name="campo2" value="<%= editTipo %>" required>

                <label for="campo3">3. Imagen o Recurso</label>
                <input type="text" id="campo3" name="campo3" value="<%= editRecurso %>" required>

                <button type="submit" class="btn-enviar">
                    <%= modoEdicion ? "Actualizar Contenido" : "Guardar Contenido" %>
                </button>

                <% if (modoEdicion) { %>
                    <p style="margin-top: 10px; text-align: center;">
                        <a href="nuevo_contenido.jsp">Cancelar edición</a>
                    </p>
                <% } %>
            </form>
        </section>

        <h2 style="margin-top: 32px;">Lista de Contenidos Registrados</h2>
        <table class="tabla-contenidos">
            <thead>
                <tr>
                    <th>ID</th>
                    <th>Título</th>
                    <th>Categoría / Tipo</th>
                    <th>Imagen / Recurso</th>
                    <th>Acciones</th>
                </tr>
            </thead>
            <tbody>
            <%
                Statement stList = null;
                ResultSet rsList = null;
                if (con != null) {
                    try {
                        stList = con.createStatement();
                        rsList = stList.executeQuery(
                            "SELECT id_contenido, titulo, categoria_tipo, recurso_o_imagen FROM contenidos ORDER BY id_contenido DESC"
                        );
                        while (rsList.next()) {
                            int idFila = rsList.getInt("id_contenido");
            %>
                <tr>
                    <td><%= idFila %></td>
                    <td><%= rsList.getString("titulo") %></td>
                    <td><%= rsList.getString("categoria_tipo") %></td>
                    <td><%= rsList.getString("recurso_o_imagen") %></td>
                    <td style="white-space: nowrap;">
                        <a href="nuevo_contenido.jsp?editar_id=<%= idFila %>" class="btn-enlace">Editar</a>
                        <form method="post" action="nuevo_contenido.jsp" style="display: inline;"
                              onsubmit="return confirm('¿Seguro que deseas eliminar este contenido?');">
                            <input type="hidden" name="accion" value="eliminar">
                            <input type="hidden" name="id_contenido" value="<%= idFila %>">
                            <button type="submit" class="btn-enviar" style="width: auto; margin-top: 0; padding: 6px 10px;">
                                Eliminar
                            </button>
                        </form>
                    </td>
                </tr>
            <%
                        }
                    } catch (Exception e) {
            %>
                <tr><td colspan="5">Error al consultar la lista: <%= e.getMessage() %></td></tr>
            <%
                    } finally {
                        try { if (rsList != null) rsList.close(); } catch (Exception ignored) {}
                        try { if (stList != null) stList.close(); } catch (Exception ignored) {}
                        try { if (con != null) con.close(); } catch (Exception ignored) {}
                    }
                }
            %>
            </tbody>
        </table>
    </main>
</body>
</html>