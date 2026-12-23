<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="java.util.List, model.Event" %>
<%
    String displayName = (String) request.getAttribute("displayName");
    if (displayName == null) {
        response.sendRedirect(request.getContextPath() + "/dashboard");
        return;
    }
    int totalEvents = (Integer) request.getAttribute("totalEvents");
    int openEvents = (Integer) request.getAttribute("openEvents");
    int myRegistrations = (Integer) request.getAttribute("myRegistrations");
    List<Event> recentRegistrations = (List<Event>) request.getAttribute("recentRegistrations");
    List<Event> recommendedEvents = (List<Event>) request.getAttribute("recommendedEvents");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Sportify | Customer Dashboard</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/style.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css">
</head>
<body>
<div class="app-layout">
    <aside class="sidebar">
        <div class="logo"><span>🏃</span><span>Sportify Community</span></div>
        <a href="<%= request.getContextPath() %>/dashboard" class="active">
            <i class="fa-solid fa-house"></i> Dashboard
        </a>
        <a href="<%= request.getContextPath() %>/explore">
            <i class="fa-solid fa-compass"></i> Explore Events
        </a>
        <a href="<%= request.getContextPath() %>/app?action=logout">
            <i class="fa-solid fa-right-from-bracket"></i> Logout
        </a>
    </aside>

    <main class="main-content">
        <div class="page-header">
            <div>
                <h1>Welcome back, <%= displayName %>!</h1>
                <p style="color:#6c6a80; font-size:14px;">Here is a quick overview of your community sports activity.</p>
            </div>
            <a href="<%= request.getContextPath() %>/explore" class="btn-small">
                <i class="fa-solid fa-magnifying-glass"></i> Browse Events
            </a>
        </div>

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
                    <div class="stat-label">Open for Registration</div>
                    <div class="stat-value"><%= openEvents %></div>
                </div>
            </div>
            <div class="stat-card">
                <div class="stat-icon" style="background:#fef3c7; color:#d97706;">
                    <i class="fa-solid fa-ticket"></i>
                </div>
                <div>
                    <div class="stat-label">My Registrations</div>
                    <div class="stat-value"><%= myRegistrations %></div>
                </div>
            </div>
        </section>

        <section class="card-table" style="margin-bottom:24px;">
            <h2 style="font-size:17px; margin-bottom:16px;">My Recent Registrations</h2>
            <% if (recentRegistrations == null || recentRegistrations.isEmpty()) { %>
                <p style="color:#6c6a80; font-size:14px;">You haven't registered for any events yet. <a href="<%= request.getContextPath() %>/explore" style="color:#5b469c; font-weight:600;">Explore events now</a>.</p>
            <% } else { %>
                <table>
                    <thead>
                        <tr>
                            <th>Event</th>
                            <th>Category</th>
                            <th>Date</th>
                            <th>Venue</th>
                            <th>Status</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% for (Event e : recentRegistrations) { %>
                        <tr>
                            <td><strong><%= e.getEventName() %></strong></td>
                            <td><%= e.getCategoryName() %></td>
                            <td><%= e.getEventDate() %></td>
                            <td><%= e.getEventVenue() %></td>
                            <td><span class="badge badge-open">CONFIRMED</span></td>
                        </tr>
                        <% } %>
                    </tbody>
                </table>
            <% } %>
        </section>

        <section class="card-table">
            <h2 style="font-size:17px; margin-bottom:16px;">Upcoming Events</h2>
            <table>
                <thead>
                    <tr>
                        <th>Event</th>
                        <th>Category</th>
                        <th>Date</th>
                        <th>Slots Left</th>
                        <th>Status</th>
                    </tr>
                </thead>
                <tbody>
                    <% for (Event e : recommendedEvents) {
                        boolean isOpen = "OPEN".equalsIgnoreCase(e.getEventStatus());
                    %>
                    <tr>
                        <td><strong><%= e.getEventName() %></strong></td>
                        <td><%= e.getCategoryName() %></td>
                        <td><%= e.getEventDate() %></td>
                        <td><%= e.getSlotsLeft() %> / <%= e.getMaxParticipants() %></td>
                        <td>
                            <span class="badge <%= isOpen ? "badge-open" : "badge-closed" %>">
                                <%= e.getEventStatus() %>
                            </span>
                        </td>
                    </tr>
                    <% } %>
                </tbody>
            </table>
        </section>
    </main>
</div>
</body>
</html>