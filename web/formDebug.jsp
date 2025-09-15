<%@ page import="java.util.*" %>
<%@ page import="java.sql.*" %>
<%@ include file="db.jsp" %>
<%@ page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <title>Form Debug - Cart Issues</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 20px; }
        .test-form { border: 2px solid #333; padding: 20px; margin: 20px 0; background: #f9f9f9; }
        .success { color: green; font-weight: bold; }
        .error { color: red; font-weight: bold; }
        .info { color: blue; }
        button { padding: 10px 15px; margin: 5px; cursor: pointer; }
        input[type="text"], input[type="number"] { padding: 8px; border: 1px solid #ccc; }
    </style>
</head>
<body>
    <h1>Add to Cart Form Debugging</h1>
    
    <!-- Show current cart first -->
    <div class="test-form">
        <h2>Current Cart Status</h2>
        <%
            Map<Integer, Integer> cart = (Map<Integer, Integer>) session.getAttribute("cart");
            if (cart == null || cart.isEmpty()) {
                out.println("<p class='info'>Cart is empty</p>");
            } else {
                out.println("<p class='success'>Cart has " + cart.size() + " different items:</p>");
                out.println("<ul>");
                for (Map.Entry<Integer, Integer> entry : cart.entrySet()) {
                    out.println("<li>Product " + entry.getKey() + ": " + entry.getValue() + " units</li>");
                }
                out.println("</ul>");
            }
        %>
    </div>
    
    <!-- Test 1: Simple form with debugging -->
    <div class="test-form">
        <h2>Test 1: Simple Form (using addToCartSimple.jsp)</h2>
        <form method="post" action="addToCartSimple.jsp" onsubmit="console.log('Form 1 submitted');">
            <label>Product ID:</label>
            <input type="text" name="product_id" value="999" required>
            <br><br>
            
            <label>Quantity:</label>
            <input type="number" name="quantity" value="3" min="1" required>
            <br><br>
            
            <button type="submit" style="background: green; color: white;">Add to Cart (Simple)</button>
        </form>
    </div>
    
    <!-- Test 2: Form exactly like user.jsp -->
    <div class="test-form">
        <h2>Test 2: Form Like User.jsp (using addToCartNoDb.jsp - No Database Check)</h2>
        <form method="post" action="addToCartNoDb.jsp" onsubmit="return debugFormSubmission(this);" id="testFormNoDb">
            <input type="hidden" name="product_id" value="777">
            <input type="hidden" name="category" value="Test">
            
            <label>Quantity:</label>
            <input type="number" name="quantity" value="4" min="1">
            <br><br>
            
            <button type="submit" style="background: purple; color: white;">Add to Cart (No DB Check)</button>
        </form>
    </div>
    
    <!-- Test 3: Form exactly like user.jsp -->
    <div class="test-form">
        <h2>Test 3: Form Like User.jsp (using addToCart.jsp - With Database Check)</h2>
        <%
            // Get a sample product from database
            try {
                String sql = "SELECT * FROM products LIMIT 1";
                PreparedStatement ps = con.prepareStatement(sql);
                ResultSet rs = ps.executeQuery();
                
                if (rs.next()) {
                    int sampleProductId = rs.getInt("id");
                    String sampleName = rs.getString("name");
                    double samplePrice = rs.getDouble("price");
                    String sampleCategory = rs.getString("category");
        %>
        <p><strong>Sample Product:</strong> <%= sampleName %> (ID: <%= sampleProductId %>, Price: $<%= samplePrice %>)</p>
        
        <form method="post" action="addToCart.jsp" onsubmit="return debugFormSubmission(this);" id="testForm">
            <input type="hidden" name="product_id" value="<%= sampleProductId %>">
            <input type="hidden" name="category" value="<%= sampleCategory %>">
            
            <label>Quantity:</label>
            <input type="number" name="quantity" value="2" min="1" id="qtyInput">
            <br><br>
            
            <button type="submit" style="background: blue; color: white;">Add to Cart (Real)</button>
        </form>
        
        <%
                } else {
                    out.println("<p class='error'>No products found in database</p>");
                }
                rs.close();
                ps.close();
            } catch (Exception e) {
                out.println("<p class='error'>Database error: " + e.getMessage() + "</p>");
            }
        %>
    </div>
    
    <!-- Test 4: Manual session manipulation -->
    <div class="test-form">
        <h2>Test 4: Direct Session Manipulation</h2>
        <%
            String directAction = request.getParameter("directAction");
            if ("addDirect".equals(directAction)) {
                try {
                    Map<Integer, Integer> directCart = (Map<Integer, Integer>) session.getAttribute("cart");
                    if (directCart == null) {
                        directCart = new HashMap<Integer, Integer>();
                        session.setAttribute("cart", directCart);
                    }
                    
                    // Add item 888 with quantity 7
                    directCart.put(888, 7);
                    out.println("<p class='success'>✓ Directly added product 888 with quantity 7</p>");
                    
                } catch (Exception e) {
                    out.println("<p class='error'>Direct add error: " + e.getMessage() + "</p>");
                }
            }
        %>
        <a href="formDebug.jsp?directAction=addDirect">
            <button style="background: orange; color: white;">Add Item Directly to Session</button>
        </a>
    </div>
    
    <!-- Show recent form submissions -->
    <div class="test-form">
        <h2>Last Request Info</h2>
        <%
            if (request.getMethod().equals("POST")) {
                out.println("<p class='info'>This page was accessed via POST</p>");
            } else {
                out.println("<p class='info'>This page was accessed via GET</p>");
            }
            
            // Check for success/error parameters
            String added = request.getParameter("added");
            String error = request.getParameter("error");
            
            if (added != null) {
                out.println("<p class='success'>SUCCESS: Item was added to cart!</p>");
            }
            if (error != null) {
                out.println("<p class='error'>ERROR: " + error + "</p>");
            }
            
            // Show referer
            String referer = request.getHeader("referer");
            if (referer != null) {
                out.println("<p><strong>Came from:</strong> " + referer + "</p>");
            }
        %>
    </div>
    
    <div class="test-form">
        <h2>Navigation</h2>
        <p><a href="user.jsp">→ User Page</a></p>
        <p><a href="cart.jsp">→ Cart Page</a></p>
        <p><a href="basicSessionTest.jsp">→ Basic Session Test</a></p>
    </div>
    
    <script>
        function debugFormSubmission(form) {
            console.log('=== Form Submission Debug ===');
            console.log('Form action:', form.action);
            console.log('Form method:', form.method);
            
            const formData = new FormData(form);
            console.log('Form data:');
            for (let [key, value] of formData.entries()) {
                console.log(key + ':', value);
            }
            
            // Let form submit normally
            return true;
        }
        
        // Add event listeners to all forms
        document.addEventListener('DOMContentLoaded', function() {
            const forms = document.querySelectorAll('form');
            forms.forEach(form => {
                form.addEventListener('submit', function(e) {
                    console.log('Form submitting to:', this.action);
                });
            });
        });
    </script>
</body>
</html>
