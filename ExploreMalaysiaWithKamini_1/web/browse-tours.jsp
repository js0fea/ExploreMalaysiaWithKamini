<%--
    Document   : browse-tours
    Created on : Dec 3, 2026, 3:36:02 PM
    Author     : irdin
--%>

<%@page import="model.TourPackage"%>
<%@page import="model.Schedule"%>
<%@page import="java.util.List"%>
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
<%
    String[] CATEGORIES = {"Nature & Adventure", "Beach & Island", "City & Sightseeing", "Cultural & Heritage"};
    String selCategory = request.getAttribute("category") != null ? request.getAttribute("category").toString() : "";
    String selSort = request.getAttribute("sort") != null ? request.getAttribute("sort").toString() : "NEWEST";
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Browse Tours - Explore Malaysia with Kamini</title>
    <link rel="stylesheet" href="style.css">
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
        let unitPrice = 0;
        let currentTour = null;

        function openDetails(btn) {
            const d = btn.dataset;
            currentTour = btn;
            document.getElementById('dTitle').innerText = d.name;
            document.getElementById('dLoc').innerText = d.dest;
            document.getElementById('dPrice').innerText = 'RM' + Number(d.price).toFixed(2);
            document.getElementById('dDur').innerText = d.dur;
            document.getElementById('dCat').innerText = d.cat;
            document.getElementById('dDesc').innerText = d.desc;
            document.getElementById('dItin').innerText = d.itin;
            toggleModal('tourDetailsModal', true);
        }

        // BookingForm: only shows dates for this tour that still have seats (CheckDateForm)
        function openBook(btn) {
            const d = btn.dataset;
            unitPrice = Number(d.price);
            document.getElementById('bTourName').innerText = d.name + ' - RM' + unitPrice.toFixed(2) + ' per person';
            const select = document.getElementById('bSchedule');
            let firstVisible = null;
            Array.from(select.options).forEach(function (opt) {
                const match = opt.dataset.package === d.id;
                opt.hidden = !match;
                opt.disabled = !match;
                if (match && !firstVisible) firstVisible = opt;
            });
            const hasDates = firstVisible !== null;
            select.value = hasDates ? firstVisible.value : '';
            document.getElementById('noDates').style.display = hasDates ? 'none' : 'block';
            document.getElementById('bSubmit').disabled = !hasDates;
            document.getElementById('bPax').value = 2;
            updateSeats();
            toggleModal('bookModal', true);
        }

        function updateSeats() {
            const select = document.getElementById('bSchedule');
            const opt = select.options[select.selectedIndex];
            const pax = document.getElementById('bPax');
            if (opt && !opt.disabled) {
                pax.max = opt.dataset.seats;
                document.getElementById('seatNote').innerText = opt.dataset.seats + ' seats left on this date';
            } else {
                document.getElementById('seatNote').innerText = '';
            }
            updateTotal();
        }

        function updateTotal() {
            const pax = parseInt(document.getElementById('bPax').value || 0);
            document.getElementById('bTotal').innerText = 'RM' + (unitPrice * Math.max(pax, 0)).toFixed(2);
        }
    </script>
</head>
<body>
<div class="app-layout">
    <aside class="sidebar">
        <div>
            <div class="sidebar-brand">Explore Malaysia with Kamini</div>
            <ul class="nav-links">
                <li><a href="<%= request.getContextPath() %>/customer-dashboard">Dashboard</a></li>
                <li><a href="<%= request.getContextPath() %>/browse-tours" class="active">Browse Tours</a></li>
                <li><a href="<%= request.getContextPath() %>/my-bookings">My Bookings</a></li>
                <li><a href="<%= request.getContextPath() %>/reviews">Reviews &amp; Feedback</a></li>
            </ul>
        </div>
        <div class="sidebar-footer">
            <div class="sidebar-user-info">
                <strong><%= h(session.getAttribute("userName") != null ? session.getAttribute("userName") : "Customer") %></strong><br>
                <span>Traveller Account</span>
            </div>
            <a href="<%= request.getContextPath() %>/auth?action=logout" class="btn-logout">Log Out</a>
        </div>
    </aside>

    <main class="main-content">
        <header class="topbar">
            <h1>Browse Tours</h1>
            <p>Find the perfect tour for your next adventure</p>
        </header>

        <div class="content-area">
            <% if (request.getAttribute("statusMsg") != null) { %>
                <div class="alert-banner alert-green"><%= h(request.getAttribute("statusMsg")) %></div>
            <% } %>
            <% if (request.getAttribute("errorMsg") != null) { %>
                <div class="alert-banner alert-red"><%= h(request.getAttribute("errorMsg")) %></div>
            <% } %>

            <%-- SearchPackageForm + FilterPackageForm --%>
            <form class="panel-card filter-bar" action="<%= request.getContextPath() %>/browse-tours" method="get">
                <input type="text" name="search" class="form-control" style="flex:1;min-width:220px;" placeholder="Search destinations or tour name" value="<%= h(request.getAttribute("search")) %>">
                <select name="category" class="form-control" style="max-width:200px;">
                    <option value="">All categories</option>
                    <% for (String c : CATEGORIES) { %>
                        <option value="<%= h(c) %>" <%= c.equalsIgnoreCase(selCategory) ? "selected" : "" %>><%= h(c) %></option>
                    <% } %>
                </select>
                <select name="sort" class="form-control" style="max-width:180px;">
                    <option value="NEWEST" <%= "NEWEST".equals(selSort) ? "selected" : "" %>>Latest added</option>
                    <option value="PRICE_ASC" <%= "PRICE_ASC".equals(selSort) ? "selected" : "" %>>Price: low to high</option>
                    <option value="PRICE_DESC" <%= "PRICE_DESC".equals(selSort) ? "selected" : "" %>>Price: high to low</option>
                </select>
                <button type="submit" class="btn btn-primary">Search</button>
                <a href="<%= request.getContextPath() %>/browse-tours" class="btn btn-secondary">Clear</a>
            </form>

            <%-- BrowseTourListForm --%>
            <div class="tours-grid">
            <%
                List<TourPackage> pkgs = (List<TourPackage>) request.getAttribute("packages");
                if (pkgs != null && !pkgs.isEmpty()) {
                    for (TourPackage p : pkgs) {
                        String price = p.getPrice() != null ? p.getPrice().toPlainString() : "0";
            %>
                <div class="tour-card">
                    <div>
                        <div class="tour-img-box"><%= h(p.getCategory()) %></div>
                        <div class="tour-body">
                            <h3><%= h(p.getTourName()) %></h3>
                            <p class="muted small" style="margin-bottom:8px;"><%= h(p.getDestination()) %> &middot; <%= h(p.getDuration()) %></p>
                            <p style="font-size:13px;"><%= h(p.getDescription()) %></p>
                        </div>
                    </div>
                    <div class="tour-footer">
                        <div><span class="muted small">From</span><br><strong>RM<%= money(p.getPrice()) %>/pax</strong></div>
                        <div>
                            <button type="button" class="btn btn-secondary btn-sm"
                                    data-id="<%= h(p.getPackageId()) %>" data-name="<%= h(p.getTourName()) %>"
                                    data-dest="<%= h(p.getDestination()) %>" data-price="<%= price %>"
                                    data-dur="<%= h(p.getDuration()) %>" data-cat="<%= h(p.getCategory()) %>"
                                    data-desc="<%= h(p.getDescription()) %>" data-itin="<%= h(p.getItinerary()) %>"
                                    onclick="openDetails(this)">Details</button>
                            <button type="button" class="btn btn-primary btn-sm"
                                    data-id="<%= h(p.getPackageId()) %>" data-name="<%= h(p.getTourName()) %>" data-price="<%= price %>"
                                    onclick="openBook(this)">Book Now</button>
                        </div>
                    </div>
                </div>
            <%
                    }
                } else {
            %>
                <div class="panel-card empty-state">
                    <h3>No tours match your search</h3>
                    <p class="muted">Try another destination or clear the filters.</p>
                </div>
            <%
                }
            %>
            </div>
        </div>
    </main>
</div>

<div id="tourDetailsModal" class="modal-overlay">
    <div class="modal-box">
        <h3 id="dTitle"></h3>
        <p id="dLoc" class="muted"></p>
        <dl class="detail-list">
            <dt>Price</dt><dd><span id="dPrice"></span> per person</dd>
            <dt>Duration</dt><dd id="dDur"></dd>
            <dt>Category</dt><dd id="dCat"></dd>
        </dl>
        <p><strong>Overview</strong></p>
        <p id="dDesc" style="font-size:13px;margin-bottom:10px;"></p>
        <p><strong>Itinerary</strong></p>
        <div id="dItin" class="text-box"></div>
        <div class="modal-actions">
            <button type="button" class="btn btn-secondary" onclick="toggleModal('tourDetailsModal', false)">Close</button>
            <button type="button" class="btn btn-primary" onclick="toggleModal('tourDetailsModal', false); openBook(currentTour);">Book Now</button>
        </div>
    </div>
</div>

<%-- BookingForm + CheckDateForm --%>
<div id="bookModal" class="modal-overlay">
    <div class="modal-box">
        <h3>Book Your Tour</h3>
        <p id="bTourName" class="muted" style="margin-bottom:14px;"></p>
        <form action="<%= request.getContextPath() %>/book-tour" method="post">
            <input type="hidden" name="action" value="create">
            <div class="form-group">
                <label>Tour date <span class="req">*</span></label>
                <select name="scheduleId" id="bSchedule" class="form-control" onchange="updateSeats()" required>
                <%
                    List<Schedule> scheds = (List<Schedule>) request.getAttribute("schedules");
                    if (scheds != null) {
                        for (Schedule sc : scheds) {
                            int seats = sc.getCapacity() - sc.getBookedCount();
                %>
                    <option value="<%= h(sc.getScheduleId()) %>" data-package="<%= h(sc.getPackageId()) %>" data-seats="<%= seats %>">
                        <%= h(sc.getTourDate()) %>, <%= h(sc.getStartTime()) %> (<%= seats %> seats left)
                    </option>
                <%
                        }
                    }
                %>
                </select>
                <p id="noDates" class="field-error" style="display:none;">No dates are open for this tour yet. Please check again later.</p>
            </div>
            <div class="form-group">
                <label>Number of people <span class="req">*</span></label>
                <input type="number" name="pax" id="bPax" class="form-control" value="2" min="1" max="15" oninput="updateTotal()" required>
                <small id="seatNote" class="field-hint"></small>
            </div>
            <div class="form-group">
                <label>Hotel name <span class="req">*</span></label>
                <input type="text" name="hotelName" class="form-control" placeholder="e.g. Shangri-La Kuala Lumpur" required>
            </div>
            <div class="form-group">
                <label>Pickup details and address <span class="req">*</span></label>
                <input type="text" name="pickupDetails" class="form-control" placeholder="e.g. Hotel lobby" required>
            </div>
            <div class="form-group">
                <label>Special requests</label>
                <input type="text" name="specialRequests" class="form-control" placeholder="Dietary needs, wheelchair access, child seats">
            </div>
            <div class="total-box">
                <span>Estimated total</span>
                <strong id="bTotal">RM0.00</strong>
            </div>
            <div class="modal-actions">
                <button type="button" class="btn btn-secondary" onclick="toggleModal('bookModal', false)">Cancel</button>
                <button type="submit" id="bSubmit" class="btn btn-primary">Confirm &amp; Book</button>
            </div>
        </form>
    </div>
</div>
</body>
</html>
