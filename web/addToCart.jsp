<%@ page import="java.util.*" %>
<%@ page import="java.sql.*" %>
<%@ include file="db.jsp" %>
<%@ page contentType="text/html" pageEncoding="UTF-8"%>
<%
    // Get request parameters
    String productIdStr = request.getParameter("product_id");
    String quantityStr = request.getParameter("quantity");
    String category = request.getParameter("category");
    
    // Debug output (can be disabled in production)
    boolean debugMode = true; // Set to false for production
    if (debugMode) {
        out.println("<!-- =========================== -->");
        out.println("<!-- addToCart.jsp Debug Info -->");
        out.println("<!-- Request Method: " + request.getMethod() + " -->");
        out.println("<!-- Product ID: '" + productIdStr + "' -->");
        out.println("<!-- Quantity: '" + quantityStr + "' -->");
        out.println("<!-- Category: '" + category + "' -->");
        out.println("<!-- Session ID: " + session.getId() + " -->");
        out.println("<!-- Connection status: " + (con != null ? "Connected" : "Not connected") + " -->");
    }
    
    // Validate input parameters
    if (productIdStr == null || productIdStr.trim().isEmpty()) {
        if (debugMode) out.println("<!-- Error: Product ID is null or empty -->");
        response.sendRedirect("user.jsp?error=missing_product_id");
        return;
    }
    
    if (quantityStr == null || quantityStr.trim().isEmpty()) {
        if (debugMode) out.println("<!-- Error: Quantity is null or empty -->");
        response.sendRedirect("user.jsp?error=missing_quantity");
        return;
    }
    
    // Check database connection
    if (con == null) {
        if (debugMode) out.println("<!-- Error: Database connection is null -->");
        response.sendRedirect("user.jsp?error=database_connection");
        return;
    }
    
    try {
        int productId = Integer.parseInt(productIdStr.trim());
        int quantity = Integer.parseInt(quantityStr.trim());
        
        // Ensure quantity is at least 1
        if (quantity < 1) {
            quantity = 1;
        }
            
            // Verify product exists in database and get stock info
            boolean productExists = false;
            int availableStock = 0;
            String productName = "";
            
            try {
                String checkSql = "SELECT id, name, stock_quantity FROM products WHERE id = ?";
                PreparedStatement checkPs = con.prepareStatement(checkSql);
                checkPs.setInt(1, productId);
                ResultSet checkRs = checkPs.executeQuery();
                
                if (checkRs.next()) {
                    productExists = true;
                    productName = checkRs.getString("name");
                    availableStock = checkRs.getInt("stock_quantity");
                    if (debugMode) {
                        out.println("<!-- Product found: " + productName + ", Stock: " + availableStock + " -->");
                    }
                }
                
                checkRs.close();
                checkPs.close();
            } catch (SQLException e) {
                if (debugMode) out.println("<!-- DB Error: " + e.getMessage() + " -->");
                response.sendRedirect("user.jsp?error=database_error");
                return;
            }
            
            if (!productExists) {
                if (debugMode) out.println("<!-- Product with ID " + productId + " not found -->");
                response.sendRedirect("user.jsp?error=product_not_found");
                return;
            }
            
            // Check stock availability (if stock tracking is enabled)
            if (availableStock > 0 && quantity > availableStock) {
                if (debugMode) out.println("<!-- Insufficient stock: requested=" + quantity + ", available=" + availableStock + " -->");
                response.sendRedirect("user.jsp?error=insufficient_stock&available=" + availableStock);
                return;
            }
            
            // Get or create cart from session
            Map<Integer, Integer> cart = (Map<Integer, Integer>) session.getAttribute("cart");
            if (cart == null) {
                cart = new HashMap<Integer, Integer>();
                session.setAttribute("cart", cart);
                if (debugMode) out.println("<!-- Created new cart session -->");
            }
            
            // Set session timeout to 30 minutes
            session.setMaxInactiveInterval(30 * 60);
            
            // Add or update item in cart
            int oldQuantity = 0;
            if (cart.containsKey(productId)) {
                // If item already exists, add to existing quantity
                oldQuantity = cart.get(productId);
                int newQuantity = oldQuantity + quantity;
                
                // Check total quantity against stock
                if (availableStock > 0 && newQuantity > availableStock) {
                    if (debugMode) out.println("<!-- Total quantity would exceed stock: " + newQuantity + " > " + availableStock + " -->");
                    response.sendRedirect("user.jsp?error=insufficient_stock&available=" + (availableStock - oldQuantity) + "&category=" + (category != null ? java.net.URLEncoder.encode(category, "UTF-8") : ""));
                    return;
                }
                
                cart.put(productId, newQuantity);
                if (debugMode) out.println("<!-- Updated quantity from " + oldQuantity + " to " + newQuantity + " -->");
            } else {
                // If new item, add with specified quantity
                cart.put(productId, quantity);
                if (debugMode) out.println("<!-- Added new item to cart with quantity: " + quantity + " -->");
            }
            
            if (debugMode) out.println("<!-- Cart size: " + cart.size() + ", Cart contents: " + cart + " -->");
            
            // Determine redirect URL
            String redirectUrl = "user.jsp?added=true&product_name=" + java.net.URLEncoder.encode(productName, "UTF-8");
            if (category != null && !category.trim().isEmpty()) {
                redirectUrl = "user.jsp?category=" + java.net.URLEncoder.encode(category, "UTF-8") + "&added=true&product_name=" + java.net.URLEncoder.encode(productName, "UTF-8");
            }
            
            if (debugMode) out.println("<!-- Redirecting to: " + redirectUrl + " -->");
            response.sendRedirect(redirectUrl);
            
    } catch (NumberFormatException e) {
        // Invalid product ID or quantity format
        if (debugMode) out.println("<!-- NumberFormatException: " + e.getMessage() + " -->");
        String redirectCategory = (category != null && !category.trim().isEmpty()) ? "&category=" + java.net.URLEncoder.encode(category, "UTF-8") : "";
        response.sendRedirect("user.jsp?error=invalid_number_format" + redirectCategory);
    } catch (Exception e) {
        // Any other unexpected error
        if (debugMode) out.println("<!-- Unexpected error: " + e.getMessage() + " -->");
        e.printStackTrace(); // For server logs
        String redirectCategory = (category != null && !category.trim().isEmpty()) ? "&category=" + java.net.URLEncoder.encode(category, "UTF-8") : "";
        response.sendRedirect("user.jsp?error=unexpected_error" + redirectCategory);
    }
%>
