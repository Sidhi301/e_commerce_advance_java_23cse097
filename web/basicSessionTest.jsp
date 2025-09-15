<%@ page import="java.util.*" %>
<%@ page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <title>Basic Session Test</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 20px; }
        .success { color: green; font-weight: bold; }
        .error { color: red; font-weight: bold; }
        .info { color: blue; }
        .test-box { border: 2px solid #333; padding: 15px; margin: 10px 0; }
    </style>
</head>
<body>
    <h1>Basic Session Test</h1>
    
    <div class="test-box">
        <h2>Step 1: Check if JSP is Working</h2>
        <p class="success">✓ JSP is working - you can see this page!</p>
        <p>Current time: <%= new java.util.Date() %></p>
    </div>
    
    <div class="test-box">
        <h2>Step 2: Session Information</h2>
        <%
            try {
                String sessionId = session.getId();
                boolean isNew = session.isNew();
                long creationTime = session.getCreationTime();
                long lastAccessed = session.getLastAccessedTime();
                
                out.println("<p><strong>Session ID:</strong> " + sessionId + "</p>");
                out.println("<p><strong>Is New Session:</strong> " + isNew + "</p>");
                out.println("<p><strong>Creation Time:</strong> " + new java.util.Date(creationTime) + "</p>");
                out.println("<p><strong>Last Accessed:</strong> " + new java.util.Date(lastAccessed) + "</p>");
                out.println("<p class='success'>✓ Session object is accessible</p>");
            } catch (Exception e) {
                out.println("<p class='error'>✗ Session error: " + e.getMessage() + "</p>");
            }
        %>
    </div>
    
    <div class="test-box">
        <h2>Step 3: Session Storage Test</h2>
        <%
            String action = request.getParameter("action");
            
            if ("store".equals(action)) {
                // Store a simple value
                session.setAttribute("testValue", "Hello World!");
                out.println("<p class='success'>✓ Stored 'Hello World!' in session</p>");
                
            } else if ("storeMap".equals(action)) {
                // Store a HashMap (like our cart)
                HashMap<String, String> testMap = new HashMap<>();
                testMap.put("item1", "value1");
                testMap.put("item2", "value2");
                session.setAttribute("testMap", testMap);
                out.println("<p class='success'>✓ Stored HashMap in session</p>");
                
            } else if ("clear".equals(action)) {
                // Clear session
                session.removeAttribute("testValue");
                session.removeAttribute("testMap");
                out.println("<p class='info'>Session cleared</p>");
            }
            
            // Always show current session contents
            String testValue = (String) session.getAttribute("testValue");
            HashMap<String, String> testMap = (HashMap<String, String>) session.getAttribute("testMap");
            
            out.println("<h3>Current Session Contents:</h3>");
            
            if (testValue != null) {
                out.println("<p><strong>testValue:</strong> " + testValue + "</p>");
            } else {
                out.println("<p class='info'>testValue: (not set)</p>");
            }
            
            if (testMap != null) {
                out.println("<p><strong>testMap:</strong> " + testMap.toString() + "</p>");
                out.println("<p class='info'>Map size: " + testMap.size() + "</p>");
            } else {
                out.println("<p class='info'>testMap: (not set)</p>");
            }
        %>
    </div>
    
    <div class="test-box">
        <h2>Step 4: Test Actions</h2>
        <p><a href="basicSessionTest.jsp?action=store"><button>Store Simple Value</button></a></p>
        <p><a href="basicSessionTest.jsp?action=storeMap"><button>Store HashMap</button></a></p>
        <p><a href="basicSessionTest.jsp?action=clear"><button>Clear Session</button></a></p>
        <p><a href="basicSessionTest.jsp"><button>Refresh Page</button></a></p>
    </div>
    
    <div class="test-box">
        <h2>Step 5: Manual Cart Test</h2>
        <%
            if ("addToCart".equals(action)) {
                try {
                    // Manually create cart like addToCart.jsp should
                    Map<Integer, Integer> cart = (Map<Integer, Integer>) session.getAttribute("cart");
                    if (cart == null) {
                        cart = new HashMap<Integer, Integer>();
                        session.setAttribute("cart", cart);
                        out.println("<p class='info'>Created new cart</p>");
                    }
                    
                    // Add item 123 with quantity 5
                    cart.put(123, 5);
                    out.println("<p class='success'>✓ Added product 123 with quantity 5 to cart</p>");
                    out.println("<p class='info'>Cart now contains: " + cart.toString() + "</p>");
                    
                } catch (Exception e) {
                    out.println("<p class='error'>✗ Cart error: " + e.getMessage() + "</p>");
                    e.printStackTrace();
                }
            }
            
            // Always show current cart
            Map<Integer, Integer> currentCart = (Map<Integer, Integer>) session.getAttribute("cart");
            out.println("<h3>Current Cart:</h3>");
            if (currentCart == null || currentCart.isEmpty()) {
                out.println("<p class='info'>Cart is empty or null</p>");
            } else {
                out.println("<p class='success'>✓ Cart exists with " + currentCart.size() + " items:</p>");
                out.println("<ul>");
                for (Map.Entry<Integer, Integer> entry : currentCart.entrySet()) {
                    out.println("<li>Product " + entry.getKey() + ": " + entry.getValue() + " units</li>");
                }
                out.println("</ul>");
            }
        %>
        
        <p><a href="basicSessionTest.jsp?action=addToCart"><button style="background: green; color: white; padding: 10px;">Add Test Item to Cart</button></a></p>
    </div>
    
    <div class="test-box">
        <h2>Step 6: Server Information</h2>
        <%
            try {
                out.println("<p><strong>Server Info:</strong> " + application.getServerInfo() + "</p>");
                out.println("<p><strong>Servlet Context:</strong> " + application.getServletContextName() + "</p>");
                out.println("<p><strong>Context Path:</strong> " + request.getContextPath() + "</p>");
                out.println("<p><strong>Request URI:</strong> " + request.getRequestURI() + "</p>");
                out.println("<p><strong>Request URL:</strong> " + request.getRequestURL() + "</p>");
            } catch (Exception e) {
                out.println("<p class='error'>Server info error: " + e.getMessage() + "</p>");
            }
        %>
    </div>
    
    <div class="test-box">
        <h2>Navigation</h2>
        <p><a href="minimalTest.jsp">→ Minimal Test</a></p>
        <p><a href="user.jsp">→ User Page</a></p>
        <p><a href="cart.jsp">→ Cart Page</a></p>
    </div>
    
</body>
</html>
