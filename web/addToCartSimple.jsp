<%@ page import="java.util.*" %>
<%@ page contentType="text/html" pageEncoding="UTF-8"%>
<%
    // Very simple version of addToCart without database dependency
    
    // Get parameters
    String productIdStr = request.getParameter("product_id");
    String quantityStr = request.getParameter("quantity");
    String category = request.getParameter("category");
    
    // Debug output
    out.println("<!-- Simple AddToCart Debug -->");
    out.println("<!-- Product ID: " + productIdStr + " -->");
    out.println("<!-- Quantity: " + quantityStr + " -->");
    out.println("<!-- Category: " + category + " -->");
    
    if (productIdStr != null && quantityStr != null) {
        try {
            int productId = Integer.parseInt(productIdStr);
            int quantity = Integer.parseInt(quantityStr);
            
            if (quantity < 1) {
                quantity = 1;
            }
            
            // Get or create cart from session
            Map<Integer, Integer> cart = (Map<Integer, Integer>) session.getAttribute("cart");
            if (cart == null) {
                cart = new HashMap<Integer, Integer>();
                session.setAttribute("cart", cart);
                out.println("<!-- Created new cart -->");
            }
            
            // Add or update item in cart
            if (cart.containsKey(productId)) {
                int oldQty = cart.get(productId);
                cart.put(productId, oldQty + quantity);
                out.println("<!-- Updated: " + productId + " from " + oldQty + " to " + (oldQty + quantity) + " -->");
            } else {
                cart.put(productId, quantity);
                out.println("<!-- Added: " + productId + " with quantity " + quantity + " -->");
            }
            
            out.println("<!-- Cart size: " + cart.size() + " -->");
            out.println("<!-- Cart: " + cart.toString() + " -->");
            
            // Redirect with success
            String redirectUrl = "minimalTest.jsp?added=true";
            if (category != null && !category.trim().isEmpty()) {
                redirectUrl = "user.jsp?category=" + java.net.URLEncoder.encode(category, "UTF-8") + "&added=true";
            }
            
            out.println("<!-- Redirecting to: " + redirectUrl + " -->");
            response.sendRedirect(redirectUrl);
            
        } catch (NumberFormatException e) {
            out.println("<!-- Number format error: " + e.getMessage() + " -->");
            response.sendRedirect("minimalTest.jsp?error=invalid_numbers");
        } catch (Exception e) {
            out.println("<!-- General error: " + e.getMessage() + " -->");
            response.sendRedirect("minimalTest.jsp?error=general");
        }
    } else {
        out.println("<!-- Missing required parameters -->");
        response.sendRedirect("minimalTest.jsp?error=missing_params");
    }
%>
