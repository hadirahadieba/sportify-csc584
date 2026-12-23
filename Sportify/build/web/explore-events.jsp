<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="java.util.List, model.Event" %>
<%
    List<Event> events = (List<Event>) request.getAttribute("events");
    if (events == null) {
        response.sendRedirect(request.getContextPath() + "/explore");
        return;
    }
    List<String> categories = (List<String>) request.getAttribute("categories");
    String selectedCategory = (String) request.getAttribute("selectedCategory");
    String searchQuery = (String) request.getAttribute("searchQuery");
    String defaultBanner = "https://images.unsplash.com/photo-1517649763962-0c623066013b?auto=format&fit=crop&w=800&q=80";
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Sportify | Explore Events</title>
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
        <div class="page-header">
            <div>
                <h1>Explore Events</h1>
                <p style="color:#6c6a80; font-size:14px;">Discover and join upcoming community sports events.</p>
            </div>
        </div>

        <form method="get" action="<%= request.getContextPath() %>/explore" class="card-table"
              style="display:flex; gap:12px; flex-wrap:wrap; align-items:center; margin-bottom:24px; padding:16px 20px;">
            <input type="text" name="search" value="<%= searchQuery %>" placeholder="Search event name or venue..."
                   style="flex:1; min-width:220px; padding:10px 14px; border:1px solid #e2dfef; border-radius:8px; font-size:14px;">
            <select name="category" style="padding:10px 14px; border:1px solid #e2dfef; border-radius:8px; font-size:14px;">
                <option value="ALL" <%= "ALL".equalsIgnoreCase(selectedCategory) ? "selected" : "" %>>All Categories</option>
                <% for (String cat : categories) { %>
                    <option value="<%= cat %>" <%= cat.equalsIgnoreCase(selectedCategory) ? "selected" : "" %>><%= cat %></option>
                <% } %>
            </select>
            <button type="submit" class="btn-small" style="border:none; cursor:pointer;">
                <i class="fa-solid fa-filter"></i> Filter
            </button>
            <a href="<%= request.getContextPath() %>/explore" style="font-size:13px; color:#5b469c; text-decoration:none; font-weight:600;">Reset</a>
        </form>

        <% if (events.isEmpty()) { %>
            <div class="card-table" style="text-align:center; padding:40px;">
                <p style="color:#6c6a80;">No events matched your search. Try a different keyword or category.</p>
            </div>
        <% } else { %>
            <div style="display:grid; grid-template-columns:repeat(auto-fill, minmax(290px, 1fr)); gap:20px;">
                <% for (Event e : events) {
                    boolean isOpen = "OPEN".equalsIgnoreCase(e.getEventStatus());
                    String rawImg = e.getEventImageUrl();
                    String imgSrc;
                    if (rawImg == null || rawImg.trim().isEmpty()) {
                        imgSrc = defaultBanner;
                    } else if (rawImg.startsWith("http://") || rawImg.startsWith("https://")) {
                        imgSrc = rawImg;
                    } else {
                        String normalized = rawImg.startsWith("/") ? rawImg.substring(1) : rawImg;
                        imgSrc = request.getContextPath() + "/" + normalized;
                    }
                %>
                <div class="card-table" style="padding:0; overflow:hidden; display:flex; flex-direction:column;">
                    <img src="<%= imgSrc %>" alt="<%= e.getEventName() %>"
                         style="width:100%; height:160px; object-fit:cover;">
                    <div style="padding:18px; flex:1; display:flex; flex-direction:column;">
                        <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:8px;">
                            <span style="font-size:12px; font-weight:600; color:#5b469c;"><%= e.getCategoryName() %></span>
                            <span class="badge <%= isOpen ? "badge-open" : "badge-closed" %>"><%= e.getEventStatus() %></span>
                        </div>
                        <h3 style="font-size:16px; margin-bottom:10px; color:#2d2a4a;"><%= e.getEventName() %></h3>
                        <div class="detail-row"><i class="fa-solid fa-calendar"></i> <%= e.getEventDate() %></div>
                        <div class="detail-row"><i class="fa-solid fa-location-dot"></i> <%= e.getEventVenue() %></div>
                        <a href="<%= request.getContextPath() %>/explore?id=<%= e.getEventId() %>"
                           class="btn-small" style="display:inline-block; text-align:center; text-decoration:none; margin-top:auto; padding-top:10px;">
                            View Details
                        </a>
                    </div>
                </div>
                <% } %>
            </div>
        <% } %>
    </main>
</div>
</body>
</html>
