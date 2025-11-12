<%@ page import="java.sql.*, org.json.*" %>
<%@ page contentType="application/json; charset=UTF-8" %>

<%
    response.setContentType("application/json; charset=UTF-8");
    request.setCharacterEncoding("UTF-8");

    String action = request.getParameter("action");
    String search = request.getParameter("search");

    Connection conn = null;
    PreparedStatement ps = null;
    ResultSet rs = null;

    // PostgreSQL connection
    String url = "jdbc:postgresql://localhost:5432/testdb";
    String user = "myuser";
    String pass = "mypassword";

    try {
        Class.forName("org.postgresql.Driver");
        conn = DriverManager.getConnection(url, user, pass);

        if (action == null) {
            out.print("{\"error\":\"Missing action\"}");
            return;
        }

        if ("create".equals(action)) {
            String clave = request.getParameter("clave");
            String nombre = request.getParameter("nombre");
            String telefono = request.getParameter("telefono");
            String direccion = request.getParameter("direccion");

            ps = conn.prepareStatement(
                "INSERT INTO contactos (clave, nombre, telefono, direccion) VALUES (?, ?, ?, ?)"
            );
            ps.setInt(1, Integer.parseInt(clave));
            ps.setString(2, nombre);
            ps.setString(3, telefono);
            ps.setString(4, direccion);
            ps.executeUpdate();

            out.print("{\"status\":\"success\",\"message\":\"Contacto creado\"}");
        }
        else if ("read".equals(action)) {
            JSONArray arr = new JSONArray();

            if (search != null && !search.isEmpty()) {
                ps = conn.prepareStatement(
                    "SELECT * FROM contactos WHERE CAST(clave AS TEXT) ILIKE ? OR nombre ILIKE ? ORDER BY clave ASC"
                );
                ps.setString(1, "%" + search + "%");
                ps.setString(2, "%" + search + "%");
            } else {
                ps = conn.prepareStatement("SELECT * FROM contactos ORDER BY clave ASC");
            }
            rs = ps.executeQuery();

            while (rs.next()) {
                JSONObject contact = new JSONObject();
                contact.put("clave", rs.getInt("clave"));
                contact.put("nombre", rs.getString("nombre"));
                contact.put("telefono", rs.getString("telefono"));
                contact.put("direccion", rs.getString("direccion"));
                arr.put(contact);
            }

            out.print(arr.toString()); // array only
            return;
        }
        else if ("update".equals(action)) {
            String clave = request.getParameter("clave");
            String nombre = request.getParameter("nombre");
            String telefono = request.getParameter("telefono");
            String direccion = request.getParameter("direccion");

            ps = conn.prepareStatement(
                "UPDATE contactos SET nombre=?, telefono=?, direccion=? WHERE clave=?"
            );
            ps.setString(1, nombre);
            ps.setString(2, telefono);
            ps.setString(3, direccion);
            ps.setInt(4, Integer.parseInt(clave));
            int updated = ps.executeUpdate();

            if (updated > 0) out.print("{\"status\":\"success\"}");
            else out.print("{\"error\":\"No record found to update\"}");
        }
        else if ("delete".equals(action)) {
            String clave = request.getParameter("clave");

            ps = conn.prepareStatement("DELETE FROM contactos WHERE clave=?");
            ps.setInt(1, Integer.parseInt(clave));
            int deleted = ps.executeUpdate();

            if (deleted > 0) out.print("{\"status\":\"success\"}");
            else out.print("{\"error\":\"No record found to delete\"}");
        }
        else {
            out.print("{\"error\":\"Unknown action: " + action + "\"}");
        }
    } catch (Exception e) {
        response.setStatus(500);
        out.print("{\"error\":\"" + e.getMessage().replace("\"","'") + "\"}");
        e.printStackTrace(); 
    } finally {
        if (rs != null) try { rs.close(); } catch(Exception ignored) {}
        if (ps != null) try { ps.close(); } catch(Exception ignored) {}
        if (conn != null) try { conn.close(); } catch(Exception ignored) {}
    }
%>
