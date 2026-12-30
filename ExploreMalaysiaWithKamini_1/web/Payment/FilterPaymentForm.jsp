<%--
    Document   : FilterPaymentForm
    Author     : irdin
    Included in: Payment/PaymentForm.jsp
    Controller : PaymentController (GET /manage-payments?status=)
--%>

<%@ page pageEncoding="UTF-8" %>
<%
    String sel = request.getAttribute("filterStatus") != null ? request.getAttribute("filterStatus").toString() : "";
%>
<form action="<%= request.getContextPath() %>/manage-payments" method="get" class="filter-bar">
    <select name="status" class="form-control" style="width:220px;">
        <option value="">All receipts</option>
        <option value="TO CHECK" <%= "TO CHECK".equals(sel) ? "selected" : "" %>>Waiting for check</option>
        <option value="APPROVED" <%= "APPROVED".equals(sel) ? "selected" : "" %>>Approved</option>
        <option value="NOT ACCEPTED" <%= "NOT ACCEPTED".equals(sel) ? "selected" : "" %>>Rejected</option>
    </select>
    <button type="submit" class="btn btn-secondary">Filter</button>
</form>
