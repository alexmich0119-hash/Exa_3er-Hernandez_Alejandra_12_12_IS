<%@ page import="java.sql.*" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="conexion.jsp" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Login Administrador - Guía Excel e IA Generativa</title>
    <link rel="stylesheet" href="css/estilos.css">
    <link rel="stylesheet" href="css/index.css">
    <link rel="stylesheet" href="css/login.css">
</head>
<body>
    <%
        /* Configuración de codificación y captura de credenciales */
        request.setCharacterEncoding("UTF-8");
        String mensajeError = "";

        if ("POST".equalsIgnoreCase(request.getMethod())) {
            String usuario = request.getParameter("txtusu");
            String password = request.getParameter("txtpass");

            if (con != null) {
                PreparedStatement ps = null;
                ResultSet rs = null;
                try {
                    /* Consulta a la tabla administradores en bd_guia_excel */
                    ps = con.prepareStatement(
                        "SELECT usuario, nombre_completo FROM administradores WHERE usuario=? AND password=?"
                    );
                    ps.setString(1, usuario != null ? usuario.trim() : "");
                    ps.setString(2, password != null ? password.trim() : "");
                    rs = ps.executeQuery();

                    if (rs.next()) {
                        String adminEncontrado = rs.getString("usuario");
                        try { if (rs != null) rs.close(); } catch (Exception ignored) {}
                        try { if (ps != null) ps.close(); } catch (Exception ignored) {}
                        try { if (con != null) con.close(); } catch (Exception ignored) {}

                        /* Guarda sesión de administrador y redirige a nuevo_contenido.jsp */
                        session.setAttribute("adminUsuario", adminEncontrado);
                        response.sendRedirect("nuevo_contenido.jsp");
                        return;
                    } else {
                        mensajeError = "Usuario o contraseña incorrectos.";
                    }
                } catch (Exception e) {
                    mensajeError = "Error al validar credenciales: " + e.getMessage();
                } finally {
                    try { if (rs != null) rs.close(); } catch (Exception ignored) {}
                    try { if (ps != null) ps.close(); } catch (Exception ignored) {}
                    try { if (con != null) con.close(); } catch (Exception ignored) {}
                }
            } else {
                mensajeError = "No hay conexión con la base de datos: " + (errorConexion != null ? errorConexion : "");
            }
        }
    %>

    <header class="encabezado-clasico">
        <div>
            <h1>Acceso Administrador</h1>
            <p>Guía Excel e IA Generativa</p>
        </div>
        <div class="barra-acciones">
            <a href="index.jsp" class="btn-enlace">Volver al catálogo</a>
        </div>
    </header>

    <main class="contenedor-principal">
        <section class="caja-login">
            <h2>Iniciar Sesión</h2>

            <% if (!mensajeError.isEmpty()) { %>
                <div class="aviso-login"><%= mensajeError %></div>
            <% } %>

            <form action="login.jsp" method="POST">
                <label for="txtusu">Usuario *</label>
                <input type="text" id="txtusu" name="txtusu" required>

                <label for="txtpass">Contraseña *</label>
                <input type="password" id="txtpass" name="txtpass" required>

                <button type="submit" name="btnIngresar" class="btn-login-submit">Entrar</button>
            </form>
        </section>
    </main>
</body>
</html>