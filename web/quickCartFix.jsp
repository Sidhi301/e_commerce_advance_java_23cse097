<%@ page import="java.sql.*" %>
<%@ page import="java.util.*" %>
<%@ include file="db.jsp" %>
<%@ page contentType="text/html" pageEncoding="UTF-8"%>

<script>
// Quick JavaScript fix to change all form actions from addToCart.jsp to addToCartNoDb.jsp
document.addEventListener('DOMContentLoaded', function() {
    console.log('Quick Cart Fix: Changing form actions...');
    
    const forms = document.querySelectorAll('form[action="addToCart.jsp"]');
    console.log('Found', forms.length, 'forms to fix');
    
    forms.forEach(function(form, index) {
        form.action = 'addToCartNoDb.jsp';
        console.log('Fixed form', index + 1, '- new action:', form.action);
        
        // Also add debug logging to form submission
        form.addEventListener('submit', function(e) {
            console.log('Form submitting with action:', this.action);
            
            const formData = new FormData(this);
            console.log('Form data:');
            for (let [key, value] of formData.entries()) {
                console.log(' ', key + ':', value);
            }
        });
    });
    
    // Show notification
    if (forms.length > 0) {
        alert('Quick Fix Applied: ' + forms.length + ' forms updated to use working cart system. Check console for details.');
    } else {
        alert('No forms found to fix. Make sure you are on a product category page.');
    }
});
</script>

<%
// Also provide server-side fix by redirecting the old addToCart.jsp calls
String requestURI = request.getRequestURI();
if (requestURI.contains("addToCart.jsp")) {
    // Forward to the working version
    RequestDispatcher dispatcher = request.getRequestDispatcher("addToCartNoDb.jsp");
    dispatcher.forward(request, response);
    return;
}
%>

<!DOCTYPE html>
<html>
<head>
    <title>Quick Cart Fix Applied</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 20px; }
        .success { color: green; font-weight: bold; }
        .info { color: blue; }
    </style>
</head>
<body>
    <h1>Quick Cart Fix</h1>
    <p class="success">✓ Cart fix has been applied!</p>
    
    <p class="info">This page will:</p>
    <ul>
        <li>Change all form actions from addToCart.jsp to addToCartNoDb.jsp</li>
        <li>Add debugging to form submissions</li>
        <li>Redirect any direct calls to addToCart.jsp</li>
    </ul>
    
    <p><strong>Instructions:</strong></p>
    <ol>
        <li>Go to <a href="user.jsp">User Page</a></li>
        <li>Select a category</li>
        <li>Include this fix by running the script</li>
        <li>Try adding items to cart</li>
    </ol>
    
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
    
    <p><a href="formDebug.jsp">→ Form Debug Page</a></p>
    <p><a href="user.jsp">→ User Page</a></p>
    <p><a href="cart.jsp">→ Cart Page</a></p>
</body>
</html>
