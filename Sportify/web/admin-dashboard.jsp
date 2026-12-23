<%-- 
    Document   : admin-dashboard
    Created on : Dec 22, 2026, 2:06:55 PM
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

    String displayName = (String) request.getAttribute("displayName");
    if (displayName == null || displayName.trim().isEmpty()) {
        displayName = (currentUser.getFullName() != null && !currentUser.getFullName().trim().isEmpty())
                ? currentUser.getFullName()
                : "Admin";
    }

    Integer totalEventsObj = (Integer) request.getAttribute("totalEvents");
    Integer openEventsObj = (Integer) request.getAttribute("openEvents");
    Integer closedEventsObj = (Integer) request.getAttribute("closedEvents");
    Integer totalRegistrationsObj = (Integer) request.getAttribute("totalRegistrations");
    Integer totalUsersObj = (Integer) request.getAttribute("totalUsers");

    int totalEvents = (totalEventsObj != null) ? totalEventsObj : 0;
    int openEvents = (openEventsObj != null) ? openEventsObj : 0;
    int closedEvents = (closedEventsObj != null) ? closedEventsObj : Math.max(0, totalEvents - openEvents);
    int totalRegistrations = (totalRegistrationsObj != null) ? totalRegistrationsObj : 0;
    int totalUsers = (totalUsersObj != null) ? totalUsersObj : 0;

    @SuppressWarnings("unchecked")
    List<Event> recentEvents = (List<Event>) request.getAttribute("recentEvents");
    if (recentEvents == null) {
        @SuppressWarnings("unchecked")
        List<Event> fallbackEvents = (List<Event>) request.getAttribute("recommendedEvents");
        recentEvents = fallbackEvents;
    }

    String flash = (String) session.getAttribute("flash");
    String flashType = (String) session.getAttribute("flashType");
    session.removeAttribute("flash");
    session.removeAttribute("flashType");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Sportify | Admin Dashboard</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/style.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css">
</head>
<body>
<div class="app-layout">
    <aside class="sidebar">
        <div class="logo"><span>🏃</span><span>Sportify Community</span></div>
        <a href="<%= request.getContextPath() %>/admin-dashboard" class="active">
            <i class="fa-solid fa-gauge-high"></i> Dashboard
        </a>
        <a href="<%= request.getContextPath() %>/manage-events">
            <i class="fa-solid fa-calendar-plus"></i> Manage Events
        </a>
        <a href="<%= request.getContextPath() %>/manage-categories">
            <i class="fa-solid fa-clipboard-list"></i> Manage Categories
        </a>
        <a href="<%= request.getContextPath() %>/manage-registrations">
            <i class="fa-solid fa-clipboard-list"></i> Manage Registrations
        </a>
        <a href="<%= request.getContextPath() %>/app?action=logout">
            <i class="fa-solid fa-right-from-bracket"></i> Logout
        </a>
    </aside>

    <main class="main-content">
        <div class="page-header">
            <div>
                <h1>Admin Dashboard</h1>
                <p style="color:#6c6a80; font-size:14px;">Welcome back, <%= displayName %>. Monitor events, capacity, and member signups.</p>
            </div>
            <div style="display:flex; gap:10px; flex-wrap:wrap;">
                <a href="<%= request.getContextPath() %>/manage-events.jsp" class="btn-small">
                    <i class="fa-solid fa-plus"></i> Manage Events
                </a>
                <a href="<%= request.getContextPath() %>/manage-registrations.jsp" class="btn-small" style="background:#eceaf5; color:#2d2a4a;">
                    <i class="fa-solid fa-users"></i> View Registrations
                </a>
            </div>
        </div>

        <% if (flash != null) {
            boolean isSuccess = "success".equalsIgnoreCase(flashType);
        %>
            <div class="<%= isSuccess ? "success-banner" : "error-banner" %>" role="<%= isSuccess ? "status" : "alert" %>">
                <i class="fa-solid <%= isSuccess ? "fa-circle-check" : "fa-circle-exclamation" %>" aria-hidden="true"></i>
                <span><%= flash %></span>
            </div>
        <% } %>

        <section class="stats-grid">
            <div class="stat-card">
                <div class="stat-icon" style="background:#ede9fe; color:#6750a4;">
                    <i class="fa-solid fa-calendar-days"></i>
                </div>
                <div>
                    <div class="stat-label">Total Events</div>
                    <div class="stat-value"><%= totalEvents %></div>
                </div>
            </div>
            <div class="stat-card">
                <div class="stat-icon" style="background:#dcfce7; color:#16a34a;">
                    <i class="fa-solid fa-door-open"></i>
                </div>
                <div>
                    <div class="stat-label">Open Events</div>
                    <div class="stat-value"><%= openEvents %></div>
                </div>
            </div>
            <div class="stat-card">
                <div class="stat-icon" style="background:#fee2e2; color:#dc2626;">
                    <i class="fa-solid fa-door-closed"></i>
                </div>
                <div>
                    <div class="stat-label">Closed Events</div>
                    <div class="stat-value"><%= closedEvents %></div>
                </div>
            </div>
            <div class="stat-card">
                <div class="stat-icon" style="background:#fef3c7; color:#d97706;">
                    <i class="fa-solid fa-ticket"></i>
                </div>
                <div>
                    <div class="stat-label">Total Registrations</div>
                    <div class="stat-value"><%= totalRegistrations %></div>
                </div>
            </div>
            <div class="stat-card">
                <div class="stat-icon" style="background:#e0e7ff; color:#4338ca;">
                    <i class="fa-solid fa-user-group"></i>
                </div>
                <div>
                    <div class="stat-label">Registered Members</div>
                    <div class="stat-value"><%= totalUsers %></div>
                </div>
            </div>
        </section>

        <section class="card-table">
            <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:16px; flex-wrap:wrap; gap:10px;">
                <h2 style="font-size:17px;">Recent &amp; Active Events</h2>
                <a href="<%= request.getContextPath() %>/manage-events.jsp" style="font-size:13px; color:#5b469c; font-weight:600; text-decoration:none;">
                    Open Event Manager <i class="fa-solid fa-arrow-right"></i>
                </a>
            </div>

            <% if (recentEvents == null || recentEvents.isEmpty()) { %>
                <p style="color:#6c6a80; font-size:14px;">
                    No events available yet. Head to <a href="<%= request.getContextPath() %>/manage-events.jsp" style="color:#5b469c; font-weight:600;">Manage Events</a> to create one.
                </p>
            <% } else { %>
                <table>
                    <thead>
                        <tr>
                            <th>Event</th>
                            <th>Category</th>
                            <th>Date</th>
                            <th>Venue</th>
                            <th>Capacity</th>
                            <th>Status</th>
                            <th>Actions</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% for (Event e : recentEvents) {
                            boolean isOpen = "OPEN".equalsIgnoreCase(e.getEventStatus());
                        %>
                        <tr>
                            <td><strong><%= e.getEventName() %></strong></td>
                            <td><%= e.getCategoryName() %></td>
                            <td><%= e.getEventDate() %></td>
                            <td><%= e.getEventVenue() %></td>
                            <td><%= e.getSlotsLeft() %> / <%= e.getMaxParticipants() %> left</td>
                            <td>
                                <span class="badge <%= isOpen ? "badge-open" : "badge-closed" %>">
                                    <%= e.getEventStatus() %>
                                </span>
                            </td>
                            <td class="action-icons">
                                <a href="<%= request.getContextPath() %>/explore?id=<%= e.getEventId() %>" class="icon-edit" title="View Event">
                                    <i class="fa-solid fa-eye"></i>
                                </a>
                                <a href="<%= request.getContextPath() %>/manage-events.jsp?editId=<%= e.getEventId() %>" class="icon-edit" title="Edit Event">
                                    <i class="fa-solid fa-pen-to-square"></i>
                                </a>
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