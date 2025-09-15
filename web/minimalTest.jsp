<%@ page import="java.util.*" %>
<%@ page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <title>Minimal Cart Test</title>
</head>
<body>
    <h1>Minimal Cart Test</h1>
    
    <h2>Direct Form Test</h2>
    <form method="post" action="addToCartSimple.jsp" style="border: 2px solid blue; padding: 10px; margin: 10px;">
        <label>Product ID:</label>
        <input type="text" name="product_id" value="1" style="border: 1px solid black; padding: 5px;">
        <br><br>
        
        <label>Quantity:</label>
        <input type="text" name="quantity" value="2" style="border: 1px solid black; padding: 5px;">
        <br><br>
        
        <label>Category (optional):</label>
        <input type="text" name="category" value="Electronics" style="border: 1px solid black; padding: 5px;">
        <br><br>
        
        <input type="submit" value="Add to Cart" style="padding: 10px; background: green; color: white;">
    </form>
    
    <h2>Current Session Cart</h2>
    <%
        Map<Integer, Integer> cart = (Map<Integer, Integer>) session.getAttribute("cart");
        if (cart == null || cart.isEmpty()) {
            out.println("<p style='color: red;'>Cart is empty or null</p>");
        } else {
            out.println("<p style='color: green;'>Cart has " + cart.size() + " different items:</p>");
            out.println("<ul>");
            for (Map.Entry<Integer, Integer> entry : cart.entrySet()) {
                out.println("<li>Product ID " + entry.getKey() + ": " + entry.getValue() + " units</li>");
            }
            out.println("</ul>");
        }
    %>
    
    <h2>Clear Cart Test</h2>
    <%
        String clearCart = request.getParameter("clear");
        if ("true".equals(clearCart)) {
            session.removeAttribute("cart");
            out.println("<p style='color: orange;'>Cart cleared!</p>");
        }
    %>
    <a href="minimalTest.jsp?clear=true">
        <button style="padding: 10px; background: red; color: white;">Clear Cart</button>
    </a>
    
    <h2>Navigation</h2>
    <p><a href="user.jsp">← Back to User Page</a></p>
    <p><a href="cart.jsp">→ View Cart Page</a></p>
    <p><a href="simpleTest.jsp">→ Simple Test Page</a></p>
    
    <h2>Debug Info</h2>
    <%
        out.println("<p><strong>Session ID:</strong> " + session.getId() + "</p>");
        out.println("<p><strong>Request Method:</strong> " + request.getMethod() + "</p>");
        
        // Show all request parameters
        java.util.Enumeration<String> paramNames = request.getParameterNames();
        if (paramNames.hasMoreElements()) {
            out.println("<p><strong>Request Parameters:</strong></p><ul>");
            while (paramNames.hasMoreElements()) {
                String paramName = paramNames.nextElement();
                String paramValue = request.getParameter(paramName);
                out.println("<li>" + paramName + " = " + paramValue + "</li>");
            }
            out.println("</ul>");
        }
        
        // Check if we just came from addToCart.jsp
        String referer = request.getHeader("referer");
        if (referer != null) {
            out.println("<p><strong>Came from:</strong> " + referer + "</p>");
        }
        
        // Check URL parameters for success/error messages
        String added = request.getParameter("added");
        String error = request.getParameter("error");
        if (added != null) {
            out.println("<p style='color: green; font-weight: bold;'>SUCCESS: Item was added to cart!</p>");
        }
        if (error != null) {
            out.println("<p style='color: red; font-weight: bold;'>ERROR: " + error + "</p>");
        }
    %>
</body>
</html>
