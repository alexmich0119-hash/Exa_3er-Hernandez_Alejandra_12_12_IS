# Guía Excel e IA Generativa

Proyecto web en **Java JSP** y **MySQL** (`bd_guia_excel`) desplegado en **Apache Tomcat** con **XAMPP**, orientado a tips, cursos y videos breves sobre Inteligencia Artificial Generativa aplicada a Excel.

## Estructura principal
- `index.jsp`: Catálogo público de contenidos en tarjetas.
- `login.jsp`: Acceso de administrador validado contra `administradores`.
- `nuevo_contenido.jsp`: Gestión de registros (`INSERT`, `UPDATE`, `DELETE`) y tabla visible con sesión de administrador.
- `conexion.jsp`: Conexión centralizada a `bd_guia_excel`.
- `css/`, `img/`, `js/`, `WEB-INF/`: Estilos, recursos multimedia, scripts y configuración/conector JDBC.
