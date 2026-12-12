<%@ page import="java.sql.*" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
    Connection con = null;
    String errorConexion = null;
    try {
        Class.forName("com.mysql.jdbc.Driver");
        con = DriverManager.getConnection(
            "jdbc:mysql://localhost:3306/bd_guia_excel?useUnicode=true&characterEncoding=UTF-8",
            "root",
            ""
        );
    } catch (Exception e) {
        /* Manejo de error de conexión */
        errorConexion = e.getMessage();
    }
%>