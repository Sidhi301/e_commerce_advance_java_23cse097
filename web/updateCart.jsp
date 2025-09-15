<%@ page import="java.util.*" %>
<%@ page import="java.sql.*" %>
<%@ include file="db.jsp" %>
<%@ page contentType="text/html" pageEncoding="UTF-8"%>
<%
    String action = request.getParameter("action");
    String productIdStr = request.getParameter("product_id");
    
    // Validate parameters
    if (action == null || action.trim().isEmpty()) {
        response.sendRedirect("cart.jsp?error=missing_action");
        return;
    }
    
    // Get cart from session
    Map<Integer, Integer> cart = (Map<Integer, Integer>) session.getAttribute("cart");
    if (cart == null) {
        cart = new HashMap<Integer, Integer>();
        session.setAttribute("cart", cart);
    }
    
    if ("clear".equals(action)) {
        // Clear entire cart
        try {
            cart.clear();
            session.setAttribute("cart", cart);
            response.sendRedirect("cart.jsp?cleared=true");
        } catch (Exception e) {
            response.sendRedirect("cart.jsp?error=clear_failed");
        }
        return;
    }
    
    if (productIdStr == null || productIdStr.trim().isEmpty()) {
        response.sendRedirect("cart.jsp?error=missing_product_id");
        return;
    }
    
    try {
        int productId = Integer.parseInt(productIdStr.trim());
        
        // Verify product exists in database before cart operations
        boolean productExists = false;
        String productName = "";
        try {
            String checkSql = "SELECT name FROM products WHERE id = ?";
            PreparedStatement checkPs = con.prepareStatement(checkSql);
            checkPs.setInt(1, productId);
            ResultSet checkRs = checkPs.executeQuery();
            
            if (checkRs.next()) {
                productExists = true;
                productName = checkRs.getString("name");
            }
            
            checkRs.close();
            checkPs.close();
        } catch (SQLException e) {
            response.sendRedirect("cart.jsp?error=database_error");
            return;
        }
        
        if (!productExists) {
            // Remove from cart if product no longer exists
            cart.remove(productId);
            session.setAttribute("cart", cart);
            response.sendRedirect("cart.jsp?error=product_not_found");
            return;
        }
            
        if ("increase".equals(action)) {
            // Increase quantity by 1
            if (cart.containsKey(productId)) {
                int newQuantity = cart.get(productId) + 1;
                cart.put(productId, newQuantity);
                session.setAttribute("cart", cart);
                response.sendRedirect("cart.jsp?success=true&product_name=" + java.net.URLEncoder.encode(productName, "UTF-8"));
            } else {
                response.sendRedirect("cart.jsp?error=item_not_in_cart");
            }
            
        } else if ("decrease".equals(action)) {
            // Decrease quantity by 1, remove if reaches 0
            if (cart.containsKey(productId)) {
                int currentQty = cart.get(productId);
                if (currentQty > 1) {
                    cart.put(productId, currentQty - 1);
                    session.setAttribute("cart", cart);
                    response.sendRedirect("cart.jsp?success=true&product_name=" + java.net.URLEncoder.encode(productName, "UTF-8"));
                } else {
                    cart.remove(productId);
                    session.setAttribute("cart", cart);
                    response.sendRedirect("cart.jsp?removed=true&product_name=" + java.net.URLEncoder.encode(productName, "UTF-8"));
                }
            } else {
                response.sendRedirect("cart.jsp?error=item_not_in_cart");
            }
            
        } else if ("remove".equals(action)) {
            // Remove item completely
            if (cart.containsKey(productId)) {
                cart.remove(productId);
                session.setAttribute("cart", cart);
                response.sendRedirect("cart.jsp?removed=true&product_name=" + java.net.URLEncoder.encode(productName, "UTF-8"));
            } else {
                response.sendRedirect("cart.jsp?error=item_not_in_cart");
            }
            
        } else if ("set".equals(action)) {
            // Set specific quantity
            String quantityStr = request.getParameter("quantity");
            if (quantityStr == null || quantityStr.trim().isEmpty()) {
                response.sendRedirect("cart.jsp?error=missing_quantity");
                return;
            }
            
            try {
                int quantity = Integer.parseInt(quantityStr.trim());
                if (quantity > 0) {
                    cart.put(productId, quantity);
                    session.setAttribute("cart", cart);
                    response.sendRedirect("cart.jsp?success=true&product_name=" + java.net.URLEncoder.encode(productName, "UTF-8"));
                } else {
                    cart.remove(productId);
                    session.setAttribute("cart", cart);
                    response.sendRedirect("cart.jsp?removed=true&product_name=" + java.net.URLEncoder.encode(productName, "UTF-8"));
                }
            } catch (NumberFormatException e) {
                response.sendRedirect("cart.jsp?error=invalid_quantity_format");
            }
        } else {
            response.sendRedirect("cart.jsp?error=invalid_action");
        }
            
    } catch (NumberFormatException e) {
        response.sendRedirect("cart.jsp?error=invalid_product_id_format");
    } catch (Exception e) {
        // Log the error for debugging
        e.printStackTrace();
        response.sendRedirect("cart.jsp?error=unexpected_error");
    }
%>
