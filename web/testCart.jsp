<%@ page import="java.util.*" %>
<%@ page import="java.sql.*" %>
<%@ include file="db.jsp" %>
<%@ include file="cartUtils.jsp" %>
<%@ page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <title>Cart Test Page</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 20px; }
        .success { color: green; }
        .error { color: red; }
        .info { color: blue; }
        .section { margin: 20px 0; padding: 15px; border: 1px solid #ccc; border-radius: 5px; }
        button { padding: 10px 15px; margin: 5px; cursor: pointer; }
    </style>
</head>
<body>
    <h1>Cart Functionality Test</h1>
    
    <%
        String action = request.getParameter("action");
        String productIdStr = request.getParameter("productId");
        String quantityStr = request.getParameter("quantity");
        
        if (action != null && productIdStr != null) {
            int productId = Integer.parseInt(productIdStr);
            int quantity = (quantityStr != null) ? Integer.parseInt(quantityStr) : 1;
            
            if ("add".equals(action)) {
                boolean success = addToCart(session, productId, quantity);
                if (success) {
                    out.println("<div class='success'>✓ Added product " + productId + " (quantity: " + quantity + ") to cart</div>");
                } else {
                    out.println("<div class='error'>✗ Failed to add product to cart</div>");
                }
            } else if ("remove".equals(action)) {
                boolean success = removeFromCart(session, productId);
                if (success) {
                    out.println("<div class='success'>✓ Removed product " + productId + " from cart</div>");
                } else {
                    out.println("<div class='error'>✗ Failed to remove product from cart</div>");
                }
            } else if ("clear".equals(action)) {
                clearCart(session);
                out.println("<div class='success'>✓ Cart cleared</div>");
            }
        }
    %>
    
    <div class="section">
        <h2>Current Cart Status</h2>
        <%
            Map<Integer, Integer> cart = (Map<Integer, Integer>) session.getAttribute("cart");
            int totalCount = getCartCount(session);
            
            out.println("<p><strong>Cart Count:</strong> " + totalCount + " items</p>");
            
            if (cart != null && !cart.isEmpty()) {
                out.println("<p><strong>Cart Contents:</strong></p>");
                out.println("<ul>");
                for (Map.Entry<Integer, Integer> entry : cart.entrySet()) {
                    out.println("<li>Product ID: " + entry.getKey() + " - Quantity: " + entry.getValue() + "</li>");
                }
                out.println("</ul>");
                
                try {
                    double total = getCartTotal(session, con);
                    out.println("<p><strong>Cart Total:</strong> $" + String.format("%.2f", total) + "</p>");
                } catch (Exception e) {
                    out.println("<p class='error'>Error calculating total: " + e.getMessage() + "</p>");
                }
            } else {
                out.println("<p class='info'>Cart is empty</p>");
            }
        %>
    </div>
    
    <div class="section">
        <h2>Test Actions</h2>
        <p>Test adding items to cart (using product IDs from your database):</p>
        
        <!-- Add test products (you'll need to check what product IDs exist in your DB) -->
        <a href="testCart.jsp?action=add&productId=1&quantity=1">
            <button>Add Product 1 (Qty: 1)</button>
        </a>
        <a href="testCart.jsp?action=add&productId=2&quantity=2">
            <button>Add Product 2 (Qty: 2)</button>
        </a>
        <a href="testCart.jsp?action=add&productId=3&quantity=1">
            <button>Add Product 3 (Qty: 1)</button>
        </a>
        
        <br><br>
        
        <a href="testCart.jsp?action=remove&productId=1">
            <button>Remove Product 1</button>
        </a>
        
        <a href="testCart.jsp?action=clear">
            <button>Clear Cart</button>
        </a>
    </div>
    
    <div class="section">
        <h2>Available Products</h2>
        <%
            try {
                String sql = "SELECT id, name, price FROM products LIMIT 10";
                PreparedStatement ps = con.prepareStatement(sql);
                ResultSet rs = ps.executeQuery();
                
                out.println("<table border='1' cellpadding='5' cellspacing='0'>");
                out.println("<tr><th>ID</th><th>Name</th><th>Price</th><th>Action</th></tr>");
                
                while (rs.next()) {
                    int id = rs.getInt("id");
                    String name = rs.getString("name");
                    double price = rs.getDouble("price");
                    
                    out.println("<tr>");
                    out.println("<td>" + id + "</td>");
                    out.println("<td>" + name + "</td>");
                    out.println("<td>$" + String.format("%.2f", price) + "</td>");
                    out.println("<td><a href='testCart.jsp?action=add&productId=" + id + "&quantity=1'><button>Add to Cart</button></a></td>");
                    out.println("</tr>");
                }
                out.println("</table>");
                
                rs.close();
                ps.close();
                
            } catch (SQLException e) {
                out.println("<p class='error'>Error loading products: " + e.getMessage() + "</p>");
            }
        %>
    </div>
    
    <div class="section">
        <h2>Navigation</h2>
        <p><a href="debug.jsp">← Debug Page</a></p>
        <p><a href="user.jsp">← User Page</a></p>
        <p><a href="cart.jsp">→ View Cart</a></p>
    </div>
    
</body>
</html>
