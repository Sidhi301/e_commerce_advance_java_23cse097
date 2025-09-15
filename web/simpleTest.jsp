<%@ page import="java.sql.*" %>
<%@ page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <title>Simple Test</title>
</head>
<body>
    <h1>Simple Database and Cart Test</h1>
    
    <h2>Database Connection Test</h2>
    <%
        Connection testCon = null;
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            testCon = DriverManager.getConnection("jdbc:mysql://localhost:3306/ecommerce", "root", "root@123");
            out.println("<p style='color: green;'>✓ Database connection successful!</p>");
            
            // Test basic query
            Statement stmt = testCon.createStatement();
            ResultSet rs = stmt.executeQuery("SELECT COUNT(*) as count FROM products");
            if (rs.next()) {
                int count = rs.getInt("count");
                out.println("<p>Found " + count + " products in database</p>");
            }
            rs.close();
            stmt.close();
            
        } catch (Exception e) {
            out.println("<p style='color: red;'>✗ Database error: " + e.getMessage() + "</p>");
            e.printStackTrace();
        } finally {
            if (testCon != null) {
                try {
                    testCon.close();
                } catch (Exception e) {}
            }
        }
    %>
    
    <h2>Session Test</h2>
    <%
        // Test session functionality
        String testValue = (String) session.getAttribute("test");
        if (testValue == null) {
            session.setAttribute("test", "Session working!");
            out.println("<p style='color: blue;'>Session created. <a href='simpleTest.jsp'>Refresh to test</a></p>");
        } else {
            out.println("<p style='color: green;'>✓ Session working: " + testValue + "</p>");
            
            // Test cart session
            java.util.Map<Integer, Integer> cart = (java.util.Map<Integer, Integer>) session.getAttribute("cart");
            if (cart == null) {
                out.println("<p>No cart in session yet</p>");
            } else {
                out.println("<p style='color: green;'>Cart exists with " + cart.size() + " items</p>");
                for (java.util.Map.Entry<Integer, Integer> entry : cart.entrySet()) {
                    out.println("<p>Product " + entry.getKey() + ": " + entry.getValue() + " units</p>");
                }
            }
        }
    %>
    
    <h2>Manual Cart Test</h2>
    <%
        String action = request.getParameter("action");
        if ("addTest".equals(action)) {
            java.util.Map<Integer, Integer> cart = (java.util.Map<Integer, Integer>) session.getAttribute("cart");
            if (cart == null) {
                cart = new java.util.HashMap<Integer, Integer>();
                session.setAttribute("cart", cart);
            }
            cart.put(999, 1); // Add test product
            out.println("<p style='color: green;'>✓ Added test product to cart!</p>");
        }
    %>
    
    <p>
        <a href="simpleTest.jsp?action=addTest">
            <button style="padding: 10px;">Add Test Item to Cart</button>
        </a>
    </p>
    
    <p><a href="user.jsp">Back to User Page</a></p>
</body>
</html>
