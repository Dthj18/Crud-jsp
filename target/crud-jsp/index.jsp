<%@ page import="java.sql.*, java.util.*" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<%
    // Parámetros de conexión
    String host = "localhost";
    String db   = "formulario";
    String user = "postgres";
    String pass = "admin";
    Connection conn = null;
    PreparedStatement stmt = null;
    ResultSet rs = null;

    try {
        Class.forName("org.postgresql.Driver");
        conn = DriverManager.getConnection("jdbc:postgresql://" + host + "/" + db, user, pass);

        // Manejo de acciones POST
        String method = request.getMethod();
        if ("POST".equalsIgnoreCase(method)) {
            String accion = request.getParameter("accion") != null ? request.getParameter("accion") : "";

            if ("agregar".equals(accion)) {
                stmt = conn.prepareStatement("INSERT INTO personas (nombre, direccion, telefono) VALUES (?,?,?)");
                stmt.setString(1, request.getParameter("nombre"));
                stmt.setString(2, request.getParameter("direccion"));
                stmt.setString(3, request.getParameter("telefono"));
                stmt.executeUpdate();
            } else if ("modificar".equals(accion)) {
                stmt = conn.prepareStatement("UPDATE personas SET nombre=?, direccion=?, telefono=? WHERE clave=?");
                stmt.setString(1, request.getParameter("nombre"));
                stmt.setString(2, request.getParameter("direccion"));
                stmt.setString(3, request.getParameter("telefono"));
                stmt.setInt(4, Integer.parseInt(request.getParameter("clave")));
                stmt.executeUpdate();
            } else if ("eliminar".equals(accion)) {
                stmt = conn.prepareStatement("DELETE FROM personas WHERE clave=?");
                stmt.setInt(1, Integer.parseInt(request.getParameter("clave")));
                stmt.executeUpdate();
            }

            response.sendRedirect(request.getRequestURI());
            return;
        }

        // Consulta de personas
        stmt = conn.prepareStatement("SELECT * FROM personas ORDER BY clave ASC");
        rs = stmt.executeQuery();
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="utf-8">
    <title>CRUD Personas JSP</title>
    <style>
        body { font-family: system-ui, Arial, sans-serif; }
        table { border-collapse: collapse; width: 90%; margin-top: 16px; }
        th, td { border: 1px solid #333; padding: 8px; text-align: left; }
        th { background: #f1f1f1; }
        .actions { display: flex; gap: 6px; }
        button { margin: 0; padding: 6px 10px; cursor: pointer; }
        .primary { background:#2563eb; color:#fff; border:none; border-radius:6px; }
        .warn { background:#dc2626; color:#fff; border:none; border-radius:6px; }
        .ghost { background:#e5e7eb; border:none; border-radius:6px; }
    </style>
</head>
<body>
    <h1>CRUD Personas (JSP + PostgreSQL)</h1>

    <h2>Agregar Persona</h2>
    <form method="post">
        <input type="hidden" name="accion" value="agregar">
        <input type="text" name="nombre" placeholder="Nombre" required>
        <input type="text" name="direccion" placeholder="Dirección" required>
        <input type="text" name="telefono" placeholder="Teléfono" required>
        <button type="submit" class="primary">Guardar</button>
    </form>

    <h2>Listado</h2>
    <%
        boolean hayRegistros = false;
        while (rs.next()) {
            if (!hayRegistros) {
    %>
        <table>
            <thead>
                <tr>
                    <th>Clave</th>
                    <th>Nombre</th>
                    <th>Dirección</th>
                    <th>Teléfono</th>
                    <th>Acciones</th>
                </tr>
            </thead>
            <tbody>
    <%
            hayRegistros = true;
            }
    %>
        <tr>
            <td><%= rs.getInt("clave") %></td>
            <td><%= rs.getString("nombre") %></td>
            <td><%= rs.getString("direccion") %></td>
            <td><%= rs.getString("telefono") %></td>
            <td>
                <form method="post" style="display:inline;">
                    <input type="hidden" name="accion" value="modificar">
                    <input type="hidden" name="clave" value="<%= rs.getInt("clave") %>">
                    <input type="text" name="nombre" value="<%= rs.getString("nombre") %>" required>
                    <input type="text" name="direccion" value="<%= rs.getString("direccion") %>" required>
                    <input type="text" name="telefono" value="<%= rs.getString("telefono") %>" required>
                    <button type="submit" class="ghost">Actualizar</button>
                </form>

                <form method="post" style="display:inline;" onsubmit="return confirm('¿Seguro que quieres eliminar esta persona?')">
                    <input type="hidden" name="accion" value="eliminar">
                    <input type="hidden" name="clave" value="<%= rs.getInt("clave") %>">
                    <button type="submit" class="warn">Eliminar</button>
                </form>
            </td>
        </tr>
    <%
        } // while
        if (hayRegistros) {
    %>
            </tbody>
        </table>
    <%
        } else {
    %>
        <p>No hay registros.</p>
    <%
        }
    %>
</body>
</html>

<%
    } catch (Exception e) {
        out.println("<p>Error: " + e.getMessage() + "</p>");
    } finally {
        try { if (rs != null) rs.close(); } catch (Exception ignored) {}
        try { if (stmt != null) stmt.close(); } catch (Exception ignored) {}
        try { if (conn != null) conn.close(); } catch (Exception ignored) {}
    }
%>
