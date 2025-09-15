<%@ page import="java.sql.*" %>
<%@ page import="java.util.*" %>
<%@ include file="db.jsp" %>
<%@ page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>My Orders - Sidhi's Store</title>
    <!-- Bootstrap 5.3 -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
    <!-- Google Fonts -->
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <style>
        :root {
            --primary-color: #6366f1;
            --secondary-color: #8b5cf6;
            --success-color: #10b981;
            --warning-color: #f59e0b;
            --danger-color: #ef4444;
            --dark-color: #1f2937;
            --light-bg: #f8fafc;
            --card-shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.1), 0 2px 4px -1px rgba(0, 0, 0, 0.06);
            --card-hover-shadow: 0 20px 25px -5px rgba(0, 0, 0, 0.1), 0 10px 10px -5px rgba(0, 0, 0, 0.04);
        }
        
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }
        
        body {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            min-height: 100vh;
            font-family: 'Inter', -apple-system, BlinkMacSystemFont, sans-serif;
            line-height: 1.6;
        }
        
        .main-container {
            background: var(--light-bg);
            min-height: 100vh;
            padding-top: 80px;
        }
        
        /* Enhanced Navbar */
        .custom-navbar {
            background: rgba(255, 255, 255, 0.95) !important;
            backdrop-filter: blur(20px);
            box-shadow: 0 4px 20px rgba(0, 0, 0, 0.1);
            position: fixed;
            top: 0;
            left: 0;
            right: 0;
            z-index: 1030;
            padding: 1rem 0;
            transition: all 0.3s ease;
        }
        
        .navbar-brand {
            font-weight: 700;
            font-size: 1.5rem;
            color: var(--primary-color) !important;
            text-decoration: none;
        }
        
        .navbar-brand i {
            margin-right: 0.5rem;
            color: var(--secondary-color);
        }
        
        .nav-btn {
            margin: 0 0.25rem;
            border-radius: 50px;
            padding: 0.5rem 1.2rem;
            font-weight: 500;
            transition: all 0.3s ease;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            gap: 0.5rem;
        }
        
        .nav-btn-primary {
            background: var(--primary-color);
            color: white;
            border: 2px solid var(--primary-color);
        }
        
        .nav-btn-primary:hover {
            background: transparent;
            color: var(--primary-color);
            transform: translateY(-2px);
        }
        
        .nav-btn-secondary {
            background: transparent;
            color: var(--dark-color);
            border: 2px solid var(--dark-color);
        }
        
        .nav-btn-secondary:hover {
            background: var(--dark-color);
            color: white;
            transform: translateY(-2px);
        }
        
        /* Page Header */
        .page-header {
            text-align: center;
            margin-bottom: 3rem;
            padding: 2rem 0;
        }
        
        .page-title {
            font-size: 2.5rem;
            font-weight: 700;
            color: var(--dark-color);
            margin-bottom: 1rem;
        }
        
        .page-subtitle {
            font-size: 1.1rem;
            color: #64748b;
        }
        
        /* Order Cards */
        .order-card {
            background: white;
            border-radius: 20px;
            padding: 1.5rem;
            margin-bottom: 1.5rem;
            box-shadow: var(--card-shadow);
            transition: all 0.3s ease;
        }
        
        .order-card:hover {
            transform: translateY(-2px);
            box-shadow: var(--card-hover-shadow);
        }
        
        .order-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            border-bottom: 2px solid #f1f5f9;
            padding-bottom: 1rem;
            margin-bottom: 1rem;
        }
        
        .order-id {
            font-size: 1.2rem;
            font-weight: 600;
            color: var(--dark-color);
        }
        
        .order-status {
            padding: 0.5rem 1rem;
            border-radius: 50px;
            font-weight: 600;
            font-size: 0.9rem;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }
        
        .status-placed { background: #e0f2fe; color: #0277bd; }
        .status-processing { background: #fff3e0; color: #f57c00; }
        .status-shipped { background: #e8f5e8; color: #388e3c; }
        .status-delivered { background: #e8f5e8; color: #2e7d32; }
        .status-cancelled { background: #ffebee; color: #d32f2f; }
        
        .order-details {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 1rem;
            margin-bottom: 1rem;
        }
        
        .detail-item {
            display: flex;
            flex-direction: column;
        }
        
        .detail-label {
            font-size: 0.9rem;
            color: #64748b;
            margin-bottom: 0.25rem;
        }
        
        .detail-value {
            font-weight: 600;
            color: var(--dark-color);
        }
        
        .order-items {
            margin-top: 1rem;
        }
        
        .items-header {
            font-size: 1.1rem;
            font-weight: 600;
            color: var(--dark-color);
            margin-bottom: 0.5rem;
            border-bottom: 1px solid #e2e8f0;
            padding-bottom: 0.5rem;
        }
        
        .item-row {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 0.5rem 0;
            border-bottom: 1px solid #f1f5f9;
        }
        
        .item-row:last-child {
            border-bottom: none;
        }
        
        .item-name {
            font-weight: 500;
            color: var(--dark-color);
        }
        
        .item-details {
            font-size: 0.9rem;
            color: #64748b;
        }
        
        .item-total {
            font-weight: 600;
            color: var(--success-color);
        }
        
        .order-total {
            text-align: right;
            margin-top: 1rem;
            padding-top: 1rem;
            border-top: 2px solid #e2e8f0;
        }
        
        .total-amount {
            font-size: 1.3rem;
            font-weight: 700;
            color: var(--success-color);
        }
        
        /* Empty State */
        .empty-orders {
            text-align: center;
            padding: 4rem 2rem;
            color: #64748b;
        }
        
        .empty-orders i {
            font-size: 4rem;
            margin-bottom: 1.5rem;
            color: #cbd5e1;
        }
        
        .empty-orders h3 {
            font-size: 1.5rem;
            margin-bottom: 1rem;
            color: var(--dark-color);
        }
        
        .continue-shopping {
            background: var(--primary-color);
            color: white;
            border: none;
            padding: 0.8rem 1.5rem;
            border-radius: 50px;
            font-weight: 600;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            gap: 0.5rem;
            transition: all 0.3s ease;
            margin-top: 1rem;
        }
        
        .continue-shopping:hover {
            background: var(--secondary-color);
            color: white;
            transform: translateY(-2px);
            text-decoration: none;
        }
        
        /* Filter Options */
        .filter-section {
            background: white;
            border-radius: 15px;
            padding: 1.5rem;
            margin-bottom: 2rem;
            box-shadow: var(--card-shadow);
        }
        
        .filter-title {
            font-weight: 600;
            margin-bottom: 1rem;
            color: var(--dark-color);
        }
        
        /* Responsive Design */
        @media (max-width: 768px) {
            .page-title {
                font-size: 2rem;
            }
            
            .order-header {
                flex-direction: column;
                align-items: flex-start;
                gap: 1rem;
            }
            
            .order-details {
                grid-template-columns: 1fr;
            }
            
            .item-row {
                flex-direction: column;
                align-items: flex-start;
                gap: 0.5rem;
            }
            
            .main-container {
                padding-top: 70px;
            }
        }
        
        .fade-in {
            animation: fadeIn 0.6s ease-in;
        }
        
        @keyframes fadeIn {
            from {
                opacity: 0;
                transform: translateY(20px);
            }
            to {
                opacity: 1;
                transform: translateY(0);
            }
        }
    </style>
</head>
<body>
    <!-- Enhanced Navbar -->
    <nav class="navbar navbar-expand-lg custom-navbar">
        <div class="container">
            <a class="navbar-brand" href="user.jsp">
                <i class="fas fa-shopping-bag"></i> Sidhi's Store
            </a>
            <div class="d-flex align-items-center">
                <a href="user.jsp" class="nav-btn nav-btn-secondary">
                    <i class="fas fa-shopping-bag"></i> Shop
                </a>
                <a href="cart.jsp" class="nav-btn nav-btn-secondary">
                    <i class="fas fa-shopping-cart"></i> Cart
                </a>
                <a href="logout.jsp" class="nav-btn nav-btn-primary">
                    <i class="fas fa-sign-out-alt"></i> Logout
                </a>
            </div>
        </div>
    </nav>

    <div class="main-container">
        <div class="container">
            <!-- Page Header -->
            <div class="page-header fade-in">
                <h1 class="page-title">
                    <i class="fas fa-clipboard-list" style="color: var(--secondary-color);"></i>
                    My Orders
                </h1>
                <p class="page-subtitle">Track and manage your order history</p>
            </div>

            <%
                // Get filter parameters
                String statusFilter = request.getParameter("status");
                
                try {
                    // Build query based on filters
                    String sql = "SELECT * FROM orders";
                    List<String> conditions = new ArrayList<>();
                    
                    if (statusFilter != null && !statusFilter.trim().isEmpty() && !statusFilter.equals("all")) {
                        conditions.add("order_status = ?");
                    }
                    
                    if (!conditions.isEmpty()) {
                        sql += " WHERE " + String.join(" AND ", conditions);
                    }
                    
                    sql += " ORDER BY created_at DESC";
                    
                    PreparedStatement ps = con.prepareStatement(sql);
                    int paramIndex = 1;
                    
                    if (statusFilter != null && !statusFilter.trim().isEmpty() && !statusFilter.equals("all")) {
                        ps.setString(paramIndex++, statusFilter);
                    }
                    
                    ResultSet rs = ps.executeQuery();
                    
                    boolean hasOrders = false;
            %>
            
            <!-- Filter Section -->
            <div class="filter-section fade-in">
                <div class="filter-title">
                    <i class="fas fa-filter"></i> Filter Orders
                </div>
                <form method="get" action="orders.jsp" class="d-flex flex-wrap gap-3 align-items-center">
                    <div class="d-flex align-items-center gap-2">
                        <label for="status" class="form-label mb-0">Status:</label>
                        <select name="status" id="status" class="form-select" style="width: auto;">
                            <option value="all" <%= "all".equals(statusFilter) || statusFilter == null ? "selected" : "" %>>All Orders</option>
                            <option value="Placed" <%= "Placed".equals(statusFilter) ? "selected" : "" %>>Placed</option>
                            <option value="Processing" <%= "Processing".equals(statusFilter) ? "selected" : "" %>>Processing</option>
                            <option value="Shipped" <%= "Shipped".equals(statusFilter) ? "selected" : "" %>>Shipped</option>
                            <option value="Delivered" <%= "Delivered".equals(statusFilter) ? "selected" : "" %>>Delivered</option>
                            <option value="Cancelled" <%= "Cancelled".equals(statusFilter) ? "selected" : "" %>>Cancelled</option>
                        </select>
                    </div>
                    <button type="submit" class="btn btn-primary" style="border-radius: 50px;">
                        <i class="fas fa-search"></i> Apply Filter
                    </button>
                    <a href="orders.jsp" class="btn btn-outline-secondary" style="border-radius: 50px;">
                        <i class="fas fa-times"></i> Clear
                    </a>
                </form>
            </div>
            
            <!-- Orders List -->
            <div class="row">
                <div class="col-12">
                    <%
                        while (rs.next()) {
                            hasOrders = true;
                            String orderId = rs.getString("order_id");
                            String customerName = rs.getString("customer_name");
                            String email = rs.getString("email");
                            String phone = rs.getString("phone");
                            String address = rs.getString("address");
                            String city = rs.getString("city");
                            String state = rs.getString("state");
                            String zipCode = rs.getString("zip_code");
                            double totalAmount = rs.getDouble("total_amount");
                            String paymentMethod = rs.getString("payment_method");
                            String orderStatus = rs.getString("order_status");
                            Timestamp createdAt = rs.getTimestamp("created_at");
                            Timestamp updatedAt = rs.getTimestamp("updated_at");
                            
                            // Determine status class
                            String statusClass = "status-placed";
                            switch (orderStatus.toLowerCase()) {
                                case "processing": statusClass = "status-processing"; break;
                                case "shipped": statusClass = "status-shipped"; break;
                                case "delivered": statusClass = "status-delivered"; break;
                                case "cancelled": statusClass = "status-cancelled"; break;
                            }
                    %>
                    
                    <div class="order-card fade-in">
                        <div class="order-header">
                            <div class="order-id">Order #<%= orderId %></div>
                            <div class="order-status <%= statusClass %>"><%= orderStatus %></div>
                        </div>
                        
                        <div class="order-details">
                            <div class="detail-item">
                                <span class="detail-label">Order Date</span>
                                <span class="detail-value"><%= new java.text.SimpleDateFormat("MMM dd, yyyy 'at' hh:mm a").format(createdAt) %></span>
                            </div>
                            <div class="detail-item">
                                <span class="detail-label">Customer</span>
                                <span class="detail-value"><%= customerName %></span>
                            </div>
                            <div class="detail-item">
                                <span class="detail-label">Email</span>
                                <span class="detail-value"><%= email %></span>
                            </div>
                            <div class="detail-item">
                                <span class="detail-label">Phone</span>
                                <span class="detail-value"><%= phone %></span>
                            </div>
                            <div class="detail-item">
                                <span class="detail-label">Payment Method</span>
                                <span class="detail-value"><%= paymentMethod %></span>
                            </div>
                            <div class="detail-item">
                                <span class="detail-label">Shipping Address</span>
                                <span class="detail-value"><%= address %>, <%= city %>, <%= state %> - <%= zipCode %></span>
                            </div>
                        </div>
                        
                        <!-- Order Items -->
                        <div class="order-items">
                            <div class="items-header">
                                <i class="fas fa-box"></i> Order Items
                            </div>
                            <%
                                // Get order items
                                String itemSql = "SELECT * FROM order_items WHERE order_id = ?";
                                PreparedStatement itemPs = con.prepareStatement(itemSql);
                                itemPs.setString(1, orderId);
                                ResultSet itemRs = itemPs.executeQuery();
                                
                                while (itemRs.next()) {
                                    String productName = itemRs.getString("product_name");
                                    int quantity = itemRs.getInt("quantity");
                                    double price = itemRs.getDouble("price");
                                    double itemTotal = itemRs.getDouble("total");
                            %>
                            <div class="item-row">
                                <div>
                                    <div class="item-name"><%= productName %></div>
                                    <div class="item-details">Qty: <%= quantity %> × ₹<%= String.format("%.2f", price) %></div>
                                </div>
                                <div class="item-total">₹<%= String.format("%.2f", itemTotal) %></div>
                            </div>
                            <%
                                }
                                itemRs.close();
                                itemPs.close();
                            %>
                        </div>
                        
                        <div class="order-total">
                            <div class="total-amount">Total: ₹<%= String.format("%.2f", totalAmount) %></div>
                        </div>
                    </div>
                    
                    <%
                        }
                        
                        rs.close();
                        ps.close();
                        
                        if (!hasOrders) {
                    %>
                    
                    <!-- Empty Orders State -->
                    <div class="empty-orders fade-in">
                        <i class="fas fa-clipboard-list"></i>
                        <h3>No Orders Found</h3>
                        <p>You haven't placed any orders yet. Start shopping to see your orders here!</p>
                        <a href="user.jsp" class="continue-shopping">
                            <i class="fas fa-shopping-bag"></i> Start Shopping
                        </a>
                    </div>
                    
                    <%
                        }
                    } catch (Exception e) {
                    %>
                    <div class="alert alert-danger" role="alert">
                        <i class="fas fa-exclamation-triangle"></i>
                        <strong>Error!</strong> Unable to load orders: <%= e.getMessage() %>
                    </div>
                    <%
                    }
                    %>
                </div>
            </div>
        </div>
    </div>

    <!-- Bootstrap JS -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
    
    <!-- Custom JavaScript -->
    <script>
        document.addEventListener('DOMContentLoaded', function() {
            // Fade in animations
            const observerOptions = {
                threshold: 0.1,
                rootMargin: '0px 0px -50px 0px'
            };
            
            const observer = new IntersectionObserver(function(entries) {
                entries.forEach(entry => {
                    if (entry.isIntersecting) {
                        entry.target.style.opacity = '1';
                        entry.target.style.transform = 'translateY(0)';
                    }
                });
            }, observerOptions);
            
            document.querySelectorAll('.fade-in').forEach(el => {
                el.style.opacity = '0';
                el.style.transform = 'translateY(20px)';
                el.style.transition = 'opacity 0.6s ease, transform 0.6s ease';
                observer.observe(el);
            });
            
            // Navbar scroll effect
            window.addEventListener('scroll', function() {
                const navbar = document.querySelector('.custom-navbar');
                if (window.scrollY > 50) {
                    navbar.style.background = 'rgba(255, 255, 255, 0.98)';
                    navbar.style.boxShadow = '0 8px 25px rgba(0, 0, 0, 0.15)';
                } else {
                    navbar.style.background = 'rgba(255, 255, 255, 0.95)';
                    navbar.style.boxShadow = '0 4px 20px rgba(0, 0, 0, 0.1)';
                }
            });
        });
    </script>
</body>
</html>
