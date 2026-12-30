<%--
    Document   : PaymentForm
    Created on : Dec 3, 2026, 3:34:18 PM
    Author     : irdin
    Controller : PaymentController (/manage-payments)
    Includes   : FilterPaymentForm, ReviewReceiptForm, ApprovePaymentForm, RejectPaymentForm
--%>

<%@page import="model.Booking"%>
<%@page import="model.Payment"%>
<%@page import="model.Receipt"%>
<%@page import="java.util.List"%>
<%@page import="java.util.Map"%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%!
    // Escapes text before it is written into the page, so names with < > & ' " display safely
    private String h(Object o) {
        if (o == null) return "";
        String s = o.toString();
        StringBuilder sb = new StringBuilder(s.length());
        for (int i = 0; i < s.length(); i++) {
            char ch = s.charAt(i);
            switch (ch) {
                case '<': sb.append("&lt;"); break;
                case '>': sb.append("&gt;"); break;
                case '&': sb.append("&amp;"); break;
                case '"': sb.append("&quot;"); break;
                case '\'': sb.append("&#39;"); break;
                default: sb.append(ch);
            }
        }
        return sb.toString();
    }

    private String money(java.math.BigDecimal amount) {
        return amount == null ? "0.00" : String.format("%,.2f", amount);
    }

    private String badge(String status) {
        String s = status == null ? "" : status.toUpperCase();
        if (s.equals("CONFIRMED") || s.equals("COMPLETED") || s.equals("ACTIVE") || s.equals("APPROVED")) return "badge-confirmed";
        if (s.equals("CANCELLED") || s.equals("REJECTED") || s.equals("NOT ACCEPTED") || s.equals("INACTIVE")) return "badge-cancelled";
        return "badge-pending";
    }

    private String label(String status) {
        if (status == null || status.isEmpty()) return "";
        String s = status.toUpperCase();
        if (s.equals("TO CHECK")) return "Waiting for check";
        if (s.equals("NOT ACCEPTED")) return "Rejected";
        if (s.equals("NEED BANK")) return "Needs bank details";
        String lower = s.toLowerCase();
        return Character.toUpperCase(lower.charAt(0)) + lower.substring(1);
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Payments - Explore Malaysia with Kamini</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/style.css">
    <script>
        function toggleModal(id, show) {
            document.getElementById(id).style.display = show ? 'flex' : 'none';
        }
        // Close a modal by clicking the dark background or pressing Esc
        document.addEventListener('click', function (e) {
            if (e.target.classList && e.target.classList.contains('modal-overlay')) {
                e.target.style.display = 'none';
            }
        });
        document.addEventListener('keydown', function (e) {
            if (e.key === 'Escape') {
                document.querySelectorAll('.modal-overlay').forEach(function (m) { m.style.display = 'none'; });
            }
        });
    </script>
</head>
<body>
<div class="app-layout">
    <aside class="sidebar">
        <div>
            <div class="sidebar-brand">Explore Malaysia with Kamini</div>
            <ul class="nav-links">
                <li><a href="<%= request.getContextPath() %>/admin-dashboard">Dashboard</a></li>
                <li><a href="<%= request.getContextPath() %>/manage-packages">Packages</a></li>
                <li><a href="<%= request.getContextPath() %>/manage-schedules">Schedules</a></li>
                <li><a href="<%= request.getContextPath() %>/manage-bookings">Bookings</a></li>
                <li><a href="<%= request.getContextPath() %>/manage-payments" class="active">Payments</a></li>
                <li><a href="<%= request.getContextPath() %>/reports">Reports</a></li>
            </ul>
        </div>
        <div class="sidebar-footer">
            <div class="sidebar-user-info">
                <strong><%= h(session.getAttribute("userName") != null ? session.getAttribute("userName") : "Kamini") %></strong><br>
                <span><%= h(session.getAttribute("userEmail") != null ? session.getAttribute("userEmail") : "kamini@gmail.com") %></span>
            </div>
            <a href="<%= request.getContextPath() %>/auth?action=logout" class="btn-logout">Log Out</a>
        </div>
    </aside>

    <main class="main-content">
        <header class="topbar">
            <h1>Payments</h1>
            <p>Check payment receipts and transfer refunds</p>
        </header>

        <div class="content-area">
            <% if (request.getAttribute("statusMsg") != null) { %>
                <div class="alert-banner alert-green"><%= h(request.getAttribute("statusMsg")) %></div>
            <% } %>
            <% if (request.getAttribute("errorMsg") != null) { %>
                <div class="alert-banner alert-red"><%= h(request.getAttribute("errorMsg")) %></div>
            <% } %>

            <div class="tabs">
                <a href="<%= request.getContextPath() %>/manage-payments" class="tab-item active">Receipts</a>
                <a href="<%= request.getContextPath() %>/manage-refunds" class="tab-item">Refunds</a>
            </div>

            <div class="page-actions">
                <jsp:include page="/Payment/FilterPaymentForm.jsp" />
            </div>

            <%
                List<Payment> payments = (List<Payment>) request.getAttribute("payments");
                Map<String, Receipt> receiptMap = (Map<String, Receipt>) request.getAttribute("receiptMap");
                Map<String, Booking> bookingMap = (Map<String, Booking>) request.getAttribute("bookingMap");
            %>
            <div class="panel-card">
                <table>
                    <thead>
                        <tr><th>Payment ID</th><th>Booking</th><th>Customer</th><th>Tour</th><th>Amount</th><th>Receipt</th><th>Status</th><th>Action</th></tr>
                    </thead>
                    <tbody>
                    <%
                        if (payments != null && !payments.isEmpty()) {
                            for (Payment p : payments) {
                                Booking b = bookingMap != null ? bookingMap.get(p.getBookingId()) : null;
                                Receipt r = receiptMap != null ? receiptMap.get(p.getPaymentId()) : null;
                                String file = r != null && r.getFilePath() != null ? r.getFilePath() : "";
                                String cust = b != null ? b.getCustomerName() : "";
                                String pkg = b != null ? b.getPackageName() : "";
                    %>
                        <tr>
                            <td><%= h(p.getPaymentId()) %></td>
                            <td><%= h(p.getBookingId()) %></td>
                            <td><%= h(cust) %></td>
                            <td><%= h(pkg) %></td>
                            <td>RM<%= money(p.getAmount()) %></td>
                            <td><% if (!file.isEmpty()) { %><a href="<%= request.getContextPath() %>/<%= h(file) %>" target="_blank"><%= h(file) %></a><% } else { %>-<% } %></td>
                            <td>
                                <span class="badge <%= badge(p.getStatus()) %>"><%= label(p.getStatus()) %></span>
                                <% if (p.getRejectionReason() != null && !p.getRejectionReason().isEmpty()) { %>
                                    <div class="muted small"><%= h(p.getRejectionReason()) %></div>
                                <% } %>
                            </td>
                            <td>
                                <% if ("TO CHECK".equalsIgnoreCase(p.getStatus())) { %>
                                    <button type="button" class="btn btn-primary btn-sm"
                                            data-id="<%= h(p.getPaymentId()) %>" data-booking="<%= h(p.getBookingId()) %>"
                                            data-cust="<%= h(cust) %>" data-pkg="<%= h(pkg) %>"
                                            data-amount="<%= money(p.getAmount()) %>" data-file="<%= h(file) %>"
                                            onclick="openReviewReceipt(this)">Review</button>
                                <% } else { %>
                                    <span class="muted small">Checked</span>
                                <% } %>
                            </td>
                        </tr>
                    <%
                            }
                        } else {
                    %>
                        <tr><td colspan="8" class="empty-cell">No receipts found.</td></tr>
                    <%
                        }
                    %>
                    </tbody>
                </table>
            </div>
        </div>
    </main>
</div>

<jsp:include page="/Payment/ReviewReceiptForm.jsp" />
<jsp:include page="/Payment/ApprovePaymentForm.jsp" />
<jsp:include page="/Payment/RejectPaymentForm.jsp" />
</body>
</html>
