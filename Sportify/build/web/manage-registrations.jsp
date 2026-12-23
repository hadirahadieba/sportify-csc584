<%-- 
    Document   : manage-registrations
    Created on : Dec 22, 2026, 1:52:31 PM
    Author     : irdin
--%>

<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="java.util.List, model.Event, model.User" %>
<%
    User currentUser = (User) session.getAttribute("user");
    if (currentUser == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    String role = currentUser.getRole();
    if (role != null && !"ADMIN".equalsIgnoreCase(role)) {
        response.sendRedirect(request.getContextPath() + "/dashboard");
        return;
    }

    @SuppressWarnings("unchecked")
    List<?> registrations = (List<?>) request.getAttribute("registrations");
    @SuppressWarnings("unchecked")
    List<Event> events = (List<Event>) request.getAttribute("events");

    String selectedEventId = request.getParameter("eventId");
    if (selectedEventId == null) selectedEventId = "ALL";
    String selectedStatus = request.getParameter("status");
    if (selectedStatus == null || selectedStatus.trim().isEmpty()) selectedStatus = "ALL";
    String searchQuery = request.getParameter("search");
    if (searchQuery == null) searchQuery = "";

    String flash = (String) session.getAttribute("flash");
    String flashType = (String) session.getAttribute("flashType");
    session.removeAttribute("flash");
    session.removeAttribute("flashType");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Sportify | Manage Registrations</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/style.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css">
</head>
<body>
<div class="app-layout">
    <aside class="sidebar">
        <div class="logo"><span>🏃</span><span>Sportify Community</span></div>
        <a href="<%= request.getContextPath() %>/admin-dashboard">
            <i class="fa-solid fa-gauge-high"></i> Dashboard
        </a>
        <a href="<%= request.getContextPath() %>/manage-events">
            <i class="fa-solid fa-calendar-plus"></i> Manage Events
        </a>
        <a href="<%= request.getContextPath() %>/manage-categories">
            <i class="fa-solid fa-clipboard-list"></i> Manage Categories
        </a>
        <a href="<%= request.getContextPath() %>/manage-registrations" class="active">
            <i class="fa-solid fa-clipboard-list"></i> Manage Registrations
        </a>
        <a href="<%= request.getContextPath() %>/app?action=logout">
            <i class="fa-solid fa-right-from-bracket"></i> Logout
        </a>
    </aside>

    <main class="main-content">
        <div class="page-header">
            <div>
                <h1>Manage Registrations</h1>
                <p style="color:#6c6a80; font-size:14px;">Review participant signups, confirm pending entries, or cancel registrations.</p>
            </div>
            <a href="<%= request.getContextPath() %>/manage-events" class="btn-small">
                <i class="fa-solid fa-calendar-days"></i> Manage Events
            </a>
        </div>

        <% if (flash != null) {
            boolean isSuccess = "success".equalsIgnoreCase(flashType);
        %>
            <div class="<%= isSuccess ? "success-banner" : "error-banner" %>" role="<%= isSuccess ? "status" : "alert" %>">
                <i class="fa-solid <%= isSuccess ? "fa-circle-check" : "fa-circle-exclamation" %>" aria-hidden="true"></i>
                <span><%= flash %></span>
            </div>
        <% } %>

        <form method="get" action="<%= request.getContextPath() %>/manage-registrations" class="card-table"
              style="display:flex; gap:12px; flex-wrap:wrap; align-items:center; margin-bottom:24px; padding:16px 20px;">
            <input type="text" name="search" value="<%= searchQuery %>" placeholder="Search participant name or email..."
                   style="flex:1; min-width:220px; padding:10px 14px; border:1px solid #e2dfef; border-radius:8px; font-size:14px;">

            <select name="eventId" style="padding:10px 14px; border:1px solid #e2dfef; border-radius:8px; font-size:14px;">
                <option value="ALL" <%= "ALL".equalsIgnoreCase(selectedEventId) ? "selected" : "" %>>All Events</option>
                <% if (events != null) {
                    for (Event e : events) {
                        String idStr = String.valueOf(e.getEventId());
                %>
                    <option value="<%= idStr %>" <%= idStr.equals(selectedEventId) ? "selected" : "" %>>
                        <%= e.getEventName() %>
                    </option>
                <%  }
                } %>
            </select>

            <select name="status" style="padding:10px 14px; border:1px solid #e2dfef; border-radius:8px; font-size:14px;">
                <option value="ALL" <%= "ALL".equalsIgnoreCase(selectedStatus) ? "selected" : "" %>>All Statuses</option>
                <option value="CONFIRMED" <%= "CONFIRMED".equalsIgnoreCase(selectedStatus) ? "selected" : "" %>>CONFIRMED</option>
                <option value="PENDING" <%= "PENDING".equalsIgnoreCase(selectedStatus) ? "selected" : "" %>>PENDING</option>
                <option value="CANCELLED" <%= "CANCELLED".equalsIgnoreCase(selectedStatus) ? "selected" : "" %>>CANCELLED</option>
            </select>

            <button type="submit" class="btn-small" style="border:none; cursor:pointer;">
                <i class="fa-solid fa-filter"></i> Filter
            </button>
            <a href="<%= request.getContextPath() %>/manage-registrations" style="font-size:13px; color:#5b469c; text-decoration:none; font-weight:600;">Reset</a>
        </form>

        <section class="card-table">
            <h2 style="font-size:17px; margin-bottom:16px;">Participant Registrations</h2>

            <% if (registrations == null || registrations.isEmpty()) { %>
                <p style="color:#6c6a80; font-size:14px;">No registrations found for the selected criteria.</p>
            <% } else { %>
                <table>
                    <thead>
                        <tr>
                            <th>Reg ID</th>
                            <th>Participant</th>
                            <th>Email</th>
                            <th>Event</th>
                            <th>Registered On</th>
                            <th>Status</th>
                            <th>Actions</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% for (Object row : registrations) {
                            java.util.Map<?, ?> mapRow = (row instanceof java.util.Map) ? (java.util.Map<?, ?>) row : null;
                            String regId = mapRow != null ? String.valueOf(mapRow.get("registrationId")) : String.valueOf(row);
                            String participant = mapRow != null && mapRow.get("participantName") != null ? String.valueOf(mapRow.get("participantName")) : "-";
                            String email = mapRow != null && mapRow.get("email") != null ? String.valueOf(mapRow.get("email")) : "-";
                            String eventName = mapRow != null && mapRow.get("eventName") != null ? String.valueOf(mapRow.get("eventName")) : "-";
                            String createdAt = mapRow != null && mapRow.get("createdAt") != null ? String.valueOf(mapRow.get("createdAt")) : "-";
                            String status = mapRow != null && mapRow.get("status") != null ? String.valueOf(mapRow.get("status")) : "PENDING";

                            boolean isConfirmed = "CONFIRMED".equalsIgnoreCase(status);
                            boolean isCancelled = "CANCELLED".equalsIgnoreCase(status);
                            String badgeClass = isConfirmed ? "badge-open" : (isCancelled ? "badge-closed" : "badge");
                        %>
                        <tr>
                            <td>#<%= regId %></td>
                            <td><strong><%= participant %></strong></td>
                            <td><%= email %></td>
                            <td><%= eventName %></td>
                            <td><%= createdAt %></td>
                            <td>
                                <span class="<%= badgeClass %>" <%= (!isConfirmed && !isCancelled) ? "style=\"background:#fef3c7; color:#b45309;\"" : "" %>>
                                    <%= status %>
                                </span>
                            </td>
                            <td style="white-space:nowrap;">
                                <% if (!isConfirmed) { %>
                                    <form method="post" action="<%= request.getContextPath() %>/app" style="display:inline; margin-right:6px;">
                                        <input type="hidden" name="action" value="updateRegistrationStatus">
                                        <input type="hidden" name="registrationId" value="<%= regId %>">
                                        <input type="hidden" name="status" value="CONFIRMED">
                                        <button type="submit" class="btn-small" style="padding:6px 12px; font-size:12px; border:none; cursor:pointer;">
                                            Confirm
                                        </button>
                                    </form>
                                <% } %>

                                <% if (!isCancelled) { %>
                                    <form method="post" action="<%= request.getContextPath() %>/app" style="display:inline;"
                                          onsubmit="return confirm('Cancel registration #<%= regId %>?');">
                                        <input type="hidden" name="action" value="updateRegistrationStatus">
                                        <input type="hidden" name="registrationId" value="<%= regId %>">
                                        <input type="hidden" name="status" value="CANCELLED">
                                        <button type="submit" class="btn-cancel-sm">Cancel</button>
                                    </form>
                                <% } %>
                            </td>
                        </tr>
                        <% } %>
                    </tbody>
                </table>
            <% } %>
        </section>
    </main>
</div>
</body>
</html>