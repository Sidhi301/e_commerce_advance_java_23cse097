<%@ page import="java.util.*" %>
<%!
    // Utility function to get cart count
    public static int getCartCount(HttpSession session) {
        Map<Integer, Integer> cart = (Map<Integer, Integer>) session.getAttribute("cart");
        if (cart == null || cart.isEmpty()) {
            return 0;
        }
        int count = 0;
        for (Integer quantity : cart.values()) {
            count += quantity;
        }
        return count;
    }
    
    // Utility function to get cart total amount
    public static double getCartTotal(HttpSession session, Connection con) throws Exception {
        Map<Integer, Integer> cart = (Map<Integer, Integer>) session.getAttribute("cart");
        if (cart == null || cart.isEmpty()) {
            return 0.0;
        }
        
        double total = 0.0;
        for (Map.Entry<Integer, Integer> entry : cart.entrySet()) {
            int productId = entry.getKey();
            int quantity = entry.getValue();
            
            String sql = "SELECT price FROM products WHERE id = ?";
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setInt(1, productId);
            ResultSet rs = ps.executeQuery();
            
            if (rs.next()) {
                double price = rs.getDouble("price");
                total += price * quantity;
            }
            
            rs.close();
            ps.close();
        }
        return total;
    }
    
    // Utility function to clear cart
    public static void clearCart(HttpSession session) {
        session.removeAttribute("cart");
    }
    
    // Utility function to add item to cart
    public static boolean addToCart(HttpSession session, int productId, int quantity) {
        try {
            Map<Integer, Integer> cart = (Map<Integer, Integer>) session.getAttribute("cart");
            if (cart == null) {
                cart = new HashMap<Integer, Integer>();
                session.setAttribute("cart", cart);
            }
            
            if (cart.containsKey(productId)) {
                cart.put(productId, cart.get(productId) + quantity);
            } else {
                cart.put(productId, quantity);
            }
            
            return true;
        } catch (Exception e) {
            return false;
        }
    }
    
    // Utility function to remove item from cart
    public static boolean removeFromCart(HttpSession session, int productId) {
        try {
            Map<Integer, Integer> cart = (Map<Integer, Integer>) session.getAttribute("cart");
            if (cart != null) {
                cart.remove(productId);
                return true;
            }
            return false;
        } catch (Exception e) {
            return false;
        }
    }
    
    // Utility function to update item quantity in cart
    public static boolean updateCartQuantity(HttpSession session, int productId, int newQuantity) {
        try {
            Map<Integer, Integer> cart = (Map<Integer, Integer>) session.getAttribute("cart");
            if (cart != null && cart.containsKey(productId)) {
                if (newQuantity <= 0) {
                    cart.remove(productId);
                } else {
                    cart.put(productId, newQuantity);
                }
                return true;
            }
            return false;
        } catch (Exception e) {
            return false;
        }
    }
%>
