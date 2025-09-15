<%@ page import="java.util.*" %>
<%@ page contentType="text/html" pageEncoding="UTF-8"%>
<%
    // Simplified version that doesn't check database - just adds to cart
    
    // Get parameters
    String productIdStr = request.getParameter("product_id");
    String quantityStr = request.getParameter("quantity");
    String category = request.getParameter("category");
    
    // Debug output
    out.println("<!-- =========================== -->");
    out.println("<!-- addToCartNoDb.jsp Debug -->");
    out.println("<!-- Product ID: '" + productIdStr + "' -->");
    out.println("<!-- Quantity: '" + quantityStr + "' -->");
    out.println("<!-- Category: '" + category + "' -->");
    out.println("<!-- Session ID: " + session.getId() + " -->");
    out.println("<!-- Request Method: " + request.getMethod() + " -->");
    
    if (productIdStr != null && quantityStr != null) {
        try {
            int productId = Integer.parseInt(productIdStr);
            int quantity = Integer.parseInt(quantityStr);
            
            if (quantity < 1) {
                quantity = 1;
            }
            
            out.println("<!-- Parsed: Product ID = " + productId + ", Quantity = " + quantity + " -->");
            
            // Get or create cart from session
            Map<Integer, Integer> cart = (Map<Integer, Integer>) session.getAttribute("cart");
            if (cart == null) {
                cart = new HashMap<Integer, Integer>();
                session.setAttribute("cart", cart);
                out.println("<!-- Created new cart -->");
            } else {
                out.println("<!-- Found existing cart with " + cart.size() + " items -->");
            }
            
            // Add or update item in cart
            if (cart.containsKey(productId)) {
                int oldQuantity = cart.get(productId);
                cart.put(productId, oldQuantity + quantity);
                out.println("<!-- Updated product " + productId + ": " + oldQuantity + " + " + quantity + " = " + (oldQuantity + quantity) + " -->");
            } else {
                cart.put(productId, quantity);
                out.println("<!-- Added new product " + productId + " with quantity " + quantity + " -->");
            }
            
            out.println("<!-- Cart after operation: " + cart.toString() + " -->");
            
            // Determine redirect URL
            String redirectUrl = "formDebug.jsp?added=true";
            if (category != null && !category.trim().isEmpty()) {
                try {
                    redirectUrl = "user.jsp?category=" + java.net.URLEncoder.encode(category, "UTF-8") + "&added=true";
                } catch (Exception e) {
                    out.println("<!-- URL encoding error: " + e.getMessage() + " -->");
                }
            }
            
            out.println("<!-- Redirecting to: " + redirectUrl + " -->");
            response.sendRedirect(redirectUrl);
            
        } catch (NumberFormatException e) {
            out.println("<!-- Number format error: " + e.getMessage() + " -->");
            response.sendRedirect("formDebug.jsp?error=invalid_numbers");
        } catch (Exception e) {
            out.println("<!-- General error: " + e.getClass().getName() + ": " + e.getMessage() + " -->");
            e.printStackTrace();
            response.sendRedirect("formDebug.jsp?error=general");
        }
    } else {
        out.println("<!-- Missing parameters -->");
        response.sendRedirect("formDebug.jsp?error=missing_params");
    }
%>
