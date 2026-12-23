<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="java.util.List, model.Category" %>
<%!
    private String esc(String s) {
        return s == null ? "" : s.replace("&", "&amp;").replace("<", "&lt;")
                .replace(">", "&gt;").replace("\"", "&quot;");
    }
%>
<%
    List<Category> categories = (List<Category>) request.getAttribute("categories");
    if (categories == null) {
        response.sendRedirect(request.getContextPath() + "/manage-categories");
        return;
    }
    String ctx = request.getContextPath();
    String flash = (String) session.getAttribute("flash");
    String flashType = (String) session.getAttribute("flashType");
    session.removeAttribute("flash");
    session.removeAttribute("flashType");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Sportify | Manage Categories</title>
    <link rel="stylesheet" href="<%= ctx %>/style.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css">
    <style>
        .row-form { display:flex; gap:10px; flex-wrap:wrap; align-items:center; }
        .row-form input { padding:9px 12px; border:1px solid #e2dfef; border-radius:8px; }
        .row-form input[name=categoryDescription] { flex:1; min-width:220px; }
        .row-form button { border:0; cursor:pointer; }
    </style>
</head>
<body>
<div class="app-layout">
    <aside class="sidebar">
        <div class="logo"><span>🏃</span><span>Sportify</span></div>
        <a href="<%= ctx %>/admin-dashboard"><i class="fa-solid fa-gauge-high"></i> Dashboard</a>
        <a href="<%= ctx %>/manage-events"><i class="fa-solid fa-calendar-plus"></i> Manage Events</a>
        <a href="<%= ctx %>/manage-categories" class="active"><i class="fa-solid fa-tags"></i> Manage Categories</a>
        <a href="<%= ctx %>/manage-registrations"><i class="fa-solid fa-clipboard-list"></i> Manage Registrations</a>
        <a href="<%= ctx %>/app?action=logout"><i class="fa-solid fa-right-from-bracket"></i> Logout</a>
    </aside>

    <main class="main-content">
        <div class="page-header"><h1>Manage Categories</h1></div>

        <% if (flash != null) { %>
            <div class="<%= "success".equals(flashType) ? "success-banner" : "error-banner" %>"><%= flash %></div>
        <% } %>

        <section class="card-table" style="margin-bottom:24px;">
            <h2 style="font-size:17px; margin-bottom:14px;">Add category</h2>
            <form method="post" action="<%= ctx %>/manage-categories" class="row-form">
                <input type="hidden" name="action" value="create">
                <input name="categoryName" placeholder="Name" maxlength="50" required>
                <input name="categoryDescription" placeholder="Description" maxlength="255">
                <button class="btn-small">Add category</button>
            </form>
        </section>

        <section class="card-table">
            <h2 style="font-size:17px; margin-bottom:14px;">All categories</h2>
            <% if (categories.isEmpty()) { %>
                <p>No categories yet. Add one above.</p>
            <% } %>
            <% for (Category c : categories) { %>
                <div style="display:flex; gap:10px; flex-wrap:wrap; padding:12px 0; border-bottom:1px solid #eceaf5;">
                    <form method="post" action="<%= ctx %>/manage-categories" class="row-form" style="flex:1;">
                        <input type="hidden" name="action" value="update">
                        <input type="hidden" name="categoryId" value="<%= c.getCategoryId() %>">
                        <input name="categoryName" value="<%= esc(c.getCategoryName()) %>" maxlength="50" required>
                        <input name="categoryDescription" value="<%= esc(c.getCategoryDescription()) %>" maxlength="255">
                        <span><%= c.getEventCount() %> event(s)</span>
                        <button class="btn-small">Save</button>
                    </form>
                    <form method="post" action="<%= ctx %>/manage-categories"
                          onsubmit="return confirm('Delete this category?');">
                        <input type="hidden" name="action" value="delete">
                        <input type="hidden" name="categoryId" value="<%= c.getCategoryId() %>">
                        <button class="btn-cancel-sm">Delete</button>
                    </form>
                </div>
            <% } %>
        </section>
    </main>
</div>
</body>
</html>