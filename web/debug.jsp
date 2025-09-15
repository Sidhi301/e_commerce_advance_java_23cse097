<%@ page import="java.sql.*" %>
<%@ include file="db.jsp" %>
<%@ page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <title>Debug - Database & Products</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 20px; }
        .success { color: green; }
        .error { color: red; }
        .info { color: blue; }
        table { border-collapse: collapse; width: 100%; margin-top: 20px; }
        th, td { border: 1px solid #ddd; padding: 8px; text-align: left; }
        th { background-color: #f2f2f2; }
        .section { margin: 20px 0; padding: 15px; border: 1px solid #ccc; border-radius: 5px; }
    </style>
</head>
<body>
    <h1>Database & Products Debug Page</h1>
    
    <div class="section">
        <h2>Database Connection Test</h2>
        <%
            try {
                if (con != null && !con.isClosed()) {
                    out.println("<p class='success'>✓ Database connection successful!</p>");
                    out.println("<p class='info'>Connection URL: jdbc:mysql://localhost:3306/ecommerce</p>");
                } else {
                    out.println("<p class='error'>✗ Database connection failed or is closed</p>");
                }
            } catch (Exception e) {
                out.println("<p class='error'>✗ Database connection error: " + e.getMessage() + "</p>");
            }
        %>
    </div>
    
    <div class="section">
        <h2>Products Table Test</h2>
        <%
            try {
                // Test if products table exists and get its structure
                DatabaseMetaData metaData = con.getMetaData();
                ResultSet tables = metaData.getTables("ecommerce", null, "products", null);
                
                if (tables.next()) {
                    out.println("<p class='success'>✓ Products table exists</p>");
                    
                    // Get table structure
                    out.println("<h3>Table Structure:</h3>");
                    out.println("<table>");
                    out.println("<tr><th>Column Name</th><th>Data Type</th><th>Nullable</th></tr>");
                    
                    ResultSet columns = metaData.getColumns("ecommerce", null, "products", null);
                    while (columns.next()) {
                        String columnName = columns.getString("COLUMN_NAME");
                        String dataType = columns.getString("TYPE_NAME");
                        String nullable = columns.getString("IS_NULLABLE");
                        out.println("<tr><td>" + columnName + "</td><td>" + dataType + "</td><td>" + nullable + "</td></tr>");
                    }
                    out.println("</table>");
                    columns.close();
                    
                } else {
                    out.println("<p class='error'>✗ Products table does not exist</p>");
                }
                tables.close();
                
            } catch (SQLException e) {
                out.println("<p class='error'>✗ Error checking products table: " + e.getMessage() + "</p>");
            }
        %>
    </div>
    
    <div class="section">
        <h2>Sample Products Data</h2>
        <%
            try {
                String sql = "SELECT * FROM products LIMIT 5";
                PreparedStatement ps = con.prepareStatement(sql);
                ResultSet rs = ps.executeQuery();
                
                out.println("<p class='info'>First 5 products in database:</p>");
                out.println("<table>");
                out.println("<tr><th>ID</th><th>Name</th><th>Category</th><th>Price</th><th>Description</th><th>Image URL</th></tr>");
                
                boolean hasData = false;
                while (rs.next()) {
                    hasData = true;
                    out.println("<tr>");
                    out.println("<td>" + rs.getInt("id") + "</td>");
                    out.println("<td>" + rs.getString("name") + "</td>");
                    out.println("<td>" + rs.getString("category") + "</td>");
                    out.println("<td>$" + rs.getDouble("price") + "</td>");
                    out.println("<td>" + (rs.getString("description") != null ? rs.getString("description").substring(0, Math.min(50, rs.getString("description").length())) + "..." : "N/A") + "</td>");
                    out.println("<td>" + (rs.getString("image_url") != null ? rs.getString("image_url").substring(0, Math.min(30, rs.getString("image_url").length())) + "..." : "N/A") + "</td>");
                    out.println("</tr>");
                }
                out.println("</table>");
                
                if (!hasData) {
                    out.println("<p class='error'>✗ No products found in database</p>");
                } else {
                    out.println("<p class='success'>✓ Products data found</p>");
                }
                
                rs.close();
                ps.close();
                
            } catch (SQLException e) {
                out.println("<p class='error'>✗ Error fetching products data: " + e.getMessage() + "</p>");
            }
        %>
    </div>
    
    <div class="section">
        <h2>Categories Available</h2>
        <%
            try {
                String sql = "SELECT DISTINCT category, COUNT(*) as count FROM products GROUP BY category";
                PreparedStatement ps = con.prepareStatement(sql);
                ResultSet rs = ps.executeQuery();
                
                out.println("<table>");
                out.println("<tr><th>Category</th><th>Product Count</th></tr>");
                
                boolean hasCategories = false;
                while (rs.next()) {
                    hasCategories = true;
                    out.println("<tr>");
                    out.println("<td>" + rs.getString("category") + "</td>");
                    out.println("<td>" + rs.getInt("count") + "</td>");
                    out.println("</tr>");
                }
                out.println("</table>");
                
                if (!hasCategories) {
                    out.println("<p class='error'>✗ No categories found</p>");
                } else {
                    out.println("<p class='success'>✓ Categories found</p>");
                }
                
                rs.close();
                ps.close();
                
            } catch (SQLException e) {
                out.println("<p class='error'>✗ Error fetching categories: " + e.getMessage() + "</p>");
            }
        %>
    </div>
    
    <div class="section">
        <h2>Session Cart Test</h2>
        <%
            Map<Integer, Integer> cart = (Map<Integer, Integer>) session.getAttribute("cart");
            if (cart == null) {
                out.println("<p class='info'>No cart session found - will be created when first item is added</p>");
            } else {
                out.println("<p class='success'>✓ Cart session exists with " + cart.size() + " different items</p>");
                if (!cart.isEmpty()) {
                    out.println("<table>");
                    out.println("<tr><th>Product ID</th><th>Quantity</th></tr>");
                    for (Map.Entry<Integer, Integer> entry : cart.entrySet()) {
                        out.println("<tr><td>" + entry.getKey() + "</td><td>" + entry.getValue() + "</td></tr>");
                    }
                    out.println("</table>");
                }
            }
        %>
    </div>
    
    <div class="section">
        <h2>Quick Actions</h2>
        <p><a href="user.jsp" style="color: blue; text-decoration: none;">← Back to User Page</a></p>
        <p><a href="cart.jsp" style="color: blue; text-decoration: none;">→ View Cart</a></p>
        <p><a href="admin.jsp" style="color: blue; text-decoration: none;">→ Admin Panel</a></p>
    </div>
    
</body>
</html>
