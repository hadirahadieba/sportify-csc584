<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="model.Event" %>
<%
    Event e = (Event) request.getAttribute("event");
    if (e == null) {
        response.sendRedirect(request.getContextPath() + "/explore");
        return;
    }
    boolean isOpen = "OPEN".equalsIgnoreCase(e.getEventStatus());
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Sportify | <%= e.getEventName() %></title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/style.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css">
</head>
<body>
<div class="app-layout">
    <aside class="sidebar">
        <div class="logo"><span>🏃</span><span>Sportify Community</span></div>
        <a href="<%= request.getContextPath() %>/dashboard">
            <i class="fa-solid fa-house"></i> Dashboard
        </a>
        <a href="<%= request.getContextPath() %>/explore" class="active">
            <i class="fa-solid fa-compass"></i> Explore Events
        </a>
        <a href="<%= request.getContextPath() %>/app?action=logout">
            <i class="fa-solid fa-right-from-bracket"></i> Logout
        </a>
    </aside>

    <main class="main-content">
        <p style="margin-bottom: 16px;">
            <a href="<%= request.getContextPath() %>/explore" style="font-size:13px; color:#5b469c; text-decoration:none; font-weight:600;">
                <i class="fa-solid fa-arrow-left"></i> Back to Events
            </a>
        </p>

        <div class="card-table" style="padding: 28px;">
            <div style="display: flex; flex-wrap: wrap; gap: 28px; align-items: flex-start;">
                <div style="flex: 1; min-width: 280px;">
                    <img src="<%= (e.getEventImageUrl() != null && !e.getEventImageUrl().isEmpty()) ? e.getEventImageUrl() : "https://images.unsplash.com/photo-1517649763962-0c623066013b?auto=format&fit=crop&w=800&q=80" %>"
                         alt="<%= e.getEventName() %>"
                         style="width: 100%; max-height: 300px; object-fit: cover; border-radius: 12px;">
                </div>

                <div style="flex: 1; min-width: 260px;">
                    <span style="display: inline-block; font-size: 12px; font-weight: 600; color: #5b469c; margin-bottom: 6px;">
                        <%= e.getCategoryName() %>
                    </span>
                    <h1 style="margin-bottom: 10px; color: #2d2a4a;"><%= e.getEventName() %></h1>

                    <span class="badge <%= isOpen ? "badge-open" : "badge-closed" %>" style="margin-bottom: 18px; display: inline-block;">
                        <%= e.getEventStatus() %>
                    </span>

                    <div class="detail-row" style="font-size: 15px; margin-bottom: 10px;">
                        <i class="fa-solid fa-calendar"></i> <%= e.getEventDate() %>
                    </div>
                    <div class="detail-row" style="font-size: 15px; margin-bottom: 10px;">
                        <i class="fa-solid fa-clock"></i> <%= e.getEventTime() %>
                    </div>
                    <div class="detail-row" style="font-size: 15px; margin-bottom: 10px;">
                        <i class="fa-solid fa-location-dot"></i> <%= e.getEventVenue() %>
                    </div>
                    <div class="detail-row" style="font-size: 15px;">
                        <i class="fa-solid fa-users"></i> <%= e.getSlotsLeft() %> slots left (of <%= e.getMaxParticipants() %>)
                    </div>
                </div>
            </div>

            <div style="margin-top: 24px; padding-top: 20px; border-top: 1px solid #e9e6f4;">
                <h3 style="margin-bottom: 8px; color: #2d2a4a;">Description</h3>
                <p style="line-height: 1.6; color: #6c6a80; margin-bottom: 24px;">
                    <%= (e.getEventDescription() != null && !e.getEventDescription().isEmpty()) ? e.getEventDescription() : "No description provided." %>
                </p>

                <% if (isOpen) { %>
                    <a href="<%= request.getContextPath() %>/register-event?id=<%= e.getEventId() %>"
                       class="btn-small" style="display: inline-block; text-decoration: none; text-align: center; padding: 12px 32px; font-size: 14px;">
                        Register Now
                    </a>
                <% } else { %>
                    <button type="button" class="btn-small" disabled
                            style="opacity: 0.55; cursor: not-allowed; border: none; padding: 12px 32px; font-size: 14px;">
                        Registration Closed
                    </button>
                <% } %>
            </div>
        </div>
    </main>
</div>
</body>
</html>