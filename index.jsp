<%@ page import="java.sql.*" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="conexion.jsp" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Catálogo de Contenidos - Guía Excel e IA Generativa</title>
    <link rel="stylesheet" href="css/estilos.css">
    <link rel="stylesheet" href="css/index.css">
    <link rel="stylesheet" href="css/login.css">
    <link rel="stylesheet" href="css/nuevo_contenido.css">
</head>
<body>
    <header class="encabezado-clasico">
        <div>
            <h1>Guía Excel e IA Generativa</h1>
            <p>Tips, consejos, cursos y videos breves</p>
        </div>
        <div class="barra-acciones">
            <a href="login.jsp" class="btn-enlace">Login Administrador</a>
            <a href="nuevo_contenido.jsp" class="btn-enlace">Nuevo Contenido</a>
        </div>
    </header>

    <main class="contenedor-principal">
        <% if (errorConexion != null) { %>
            <div class="aviso-error">Error de conexión a MySQL: <%= errorConexion %></div>
        <% } %>

        <h2>Catálogo de Cursos y Tips</h2>
        <div class="grid-catalogo">
        <%
            Statement stCat = null;
            ResultSet rsCat = null;
            if (con != null) {
                try {
                    stCat = con.createStatement();
                    rsCat = stCat.executeQuery(
                        "SELECT id_contenido, titulo, categoria_tipo, recurso_o_imagen FROM contenidos ORDER BY id_contenido DESC"
                    );
                    while (rsCat.next()) {
                        String titulo = rsCat.getString("titulo");
                        String tipo = rsCat.getString("categoria_tipo");
                        String recurso = rsCat.getString("recurso_o_imagen");
                        String recLimpio = (recurso != null) ? recurso.trim() : "";

                        String videoId = null;
                        if (recLimpio.contains("v=")) {
                            int idx = recLimpio.indexOf("v=") + 2;
                            String resto = recLimpio.substring(idx);
                            int amp = resto.indexOf("&");
                            videoId = (amp != -1) ? resto.substring(0, amp) : resto;
                        } else if (recLimpio.contains("youtu.be/")) {
                            int idx = recLimpio.indexOf("youtu.be/") + 9;
                            String resto = recLimpio.substring(idx);
                            int q = resto.indexOf("?");
                            videoId = (q != -1) ? resto.substring(0, q) : resto;
                        }

                        boolean esVideo = (videoId != null && !videoId.isEmpty())
                            || recLimpio.contains("youtube.com")
                            || recLimpio.contains("youtu.be");
        %>
            <article class="tarjeta-curso">
                <% if (esVideo && videoId != null && !videoId.isEmpty()) { %>
                    <a href="<%= recLimpio %>" target="_blank" rel="noopener noreferrer">
                        <img src="https://img.youtube.com/vi/<%= videoId %>/hqdefault.jpg" alt="<%= titulo %>">
                    </a>
                <% } else if (!esVideo && !recLimpio.isEmpty()) { %>
                    <img src="<%= recLimpio %>" alt="<%= titulo %>" onerror="this.style.display='none';">
                <% } %>

                <span class="etiqueta-rosa"><%= tipo %></span>
                <h3><%= titulo %></h3>

                <% if (esVideo) { %>
                    <div style="margin-top: 10px;">
                        <a href="<%= recLimpio %>" target="_blank" rel="noopener noreferrer" class="btn-enlace">Ver video</a>
                    </div>
                <% } %>
            </article>
        <%
                    }
                } catch (Exception e) {
        %>
            <div class="aviso-error">Error al cargar el catálogo: <%= e.getMessage() %></div>
        <%
                } finally {
                    if (rsCat != null) try { rsCat.close(); } catch (Exception ignored) {}
                    if (stCat != null) try { stCat.close(); } catch (Exception ignored) {}
                    try { if (con != null) con.close(); } catch (Exception ignored) {}
                }
            }
        %>
        </div>
    </main>
</body>
</html>