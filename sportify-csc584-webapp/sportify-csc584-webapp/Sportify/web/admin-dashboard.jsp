<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="java.util.List, model.Event, model.Category" %>
<%!
    private String esc(String s) {
        return s == null ? "" : s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;");
    }
%>
<%
    List<Category> categories = (List<Category>) request.getAttribute("categories");
    if (categories == null) {
        response.sendRedirect(request.getContextPath() + "/admin-dashboard");
        return;
    }
    List<Event> events = (List<Event>) request.getAttribute("recentEvents");
    String ctx = request.getContextPath();
    int total = (Integer) request.getAttribute("totalEvents");
    int open = (Integer) request.getAttribute("openEvents");
    int closed = (Integer) request.getAttribute("closedEvents");
    int openPct = total == 0 ? 0 : open * 100 / total;
    int closedEnd = total == 0 ? 0 : (open + closed) * 100 / total;
    int max = 1;
    for (Category c : categories) max = Math.max(max, c.getEventCount());

    String[][] stats = {
        {"Total events", String.valueOf(total)},
        {"Open events", String.valueOf(open)},
        {"Closed events", String.valueOf(closed)},
        {"Registrations", String.valueOf(request.getAttribute("totalRegistrations"))},
        {"Users", String.valueOf(request.getAttribute("totalUsers"))}
    };
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Sportify | Admin Dashboard</title>
    <link rel="stylesheet" href="<%= ctx %>/style.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css">
    <style>
        .charts { display:grid; grid-template-columns:repeat(auto-fit,minmax(300px,1fr)); gap:20px; margin-bottom:24px; }
        .bar-row { display:grid; grid-template-columns:110px 1fr 30px; gap:10px; align-items:center; margin-top:12px; font-size:13px; }
        .bar { height:14px; background:#6750a4; border-radius:4px; }
        .donut { width:160px; height:160px; border-radius:50%; margin:16px auto; }
    </style>
</head>
<body>
<div class="app-layout">
    <aside class="sidebar">
        <div class="logo"><span>🏃</span><span>Sportify</span></div>
        <a href="<%= ctx %>/admin-dashboard" class="active"><i class="fa-solid fa-gauge-high"></i> Dashboard</a>
        <a href="<%= ctx %>/manage-events"><i class="fa-solid fa-calendar-plus"></i> Manage Events</a>
        <a href="<%= ctx %>/manage-categories"><i class="fa-solid fa-tags"></i> Manage Categories</a>
        <a href="<%= ctx %>/manage-registrations"><i class="fa-solid fa-clipboard-list"></i> Manage Registrations</a>
        <a href="<%= ctx %>/app?action=logout"><i class="fa-solid fa-right-from-bracket"></i> Logout</a>
    </aside>

    <main class="main-content">
        <div class="page-header">
            <div>
                <h1>Admin Dashboard</h1>
                <p>Welcome back, <%= esc((String) request.getAttribute("displayName")) %>.</p>
            </div>
        </div>

        <section class="stats-grid">
            <% for (String[] s : stats) { %>
                <div class="stat-card">
                    <div>
                        <div class="stat-label"><%= s[0] %></div>
                        <div class="stat-value"><%= s[1] %></div>
                    </div>
                </div>
            <% } %>
        </section>

        <div class="charts">
            <section class="card-table">
                <h2 style="font-size:17px;">Events by category</h2>
                <% for (Category c : categories) { %>
                    <div class="bar-row">
                        <span><%= esc(c.getCategoryName()) %></span>
                        <div><div class="bar" style="width:<%= c.getEventCount() * 100 / max %>%;"></div></div>
                        <span><%= c.getEventCount() %></span>
                    </div>
                <% } %>
            </section>
            <section class="card-table" style="text-align:center;">
                <h2 style="font-size:17px;">Event status</h2>
                <div class="donut" style="background: radial-gradient(#fff 52%, transparent 53%), conic-gradient(#16a34a 0 <%= openPct %>%, #dc2626 <%= openPct %>% <%= closedEnd %>%, #d5d2e6 <%= closedEnd %>% 100%);"></div>
                <span class="badge badge-open">Open: <%= open %></span>
                <span class="badge badge-closed">Closed: <%= closed %></span>
                <span class="badge">Other: <%= total - open - closed %></span>
            </section>
        </div>

        <section class="card-table">
            <h2 style="font-size:17px;">Upcoming and past events</h2>
            <table>
                <tr><th>Event</th><th>Category</th><th>Date</th><th>Venue</th><th>Status</th><th>Edit</th></tr>
                <% for (Event e : events) { %>
                    <tr>
                        <td><%= esc(e.getEventName()) %></td>
                        <td><%= esc(e.getCategoryName()) %></td>
                        <td><%= e.getEventDate() %></td>
                        <td><%= esc(e.getEventVenue()) %></td>
                        <td><%= e.getEventStatus() %></td>
                        <td><a href="<%= ctx %>/manage-events?editId=<%= e.getEventId() %>" title="Edit event">
                            <i class="fa-solid fa-pen-to-square"></i></a></td>
                    </tr>
                <% } %>
            </table>
        </section>
    </main>
</div>
</body>
</html>