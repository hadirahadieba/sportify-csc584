<%-- 
    Document   : manage-categories
    Created on : Dec 23, 2026, 10:18:36 PM
    Author     : irdin
--%>

<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="java.util.List, model.Category, model.User" %>
<%!
    private String esc(String s) {
        return s == null ? "" : s.replace("&", "&amp;").replace("<", "&lt;")
                .replace(">", "&gt;").replace("\"", "&quot;");
    }
    private String escJs(String s) {
        return s == null ? "" : s.replace("\\", "\\\\").replace("'", "\\'")
                .replace("\r", "").replace("\n", " ");
    }
%>
<%
    User currentUser = (User) session.getAttribute("user");
    if (currentUser == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
    if (!"ADMIN".equalsIgnoreCase(currentUser.getRole())) {
        session.setAttribute("flash", "Access denied. Admin privileges required.");
        session.setAttribute("flashType", "error");
        response.sendRedirect(request.getContextPath() + "/dashboard");
        return;
    }

    @SuppressWarnings("unchecked")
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
        <a href="<%= request.getContextPath() %>/manage-categories" class="active">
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
            <h1>Manage Categories</h1>
            <button type="button" class="btn-small" style="border:none; cursor:pointer;" onclick="openAddModal()">
                <i class="fa-solid fa-plus" aria-hidden="true"></i>
                <span>Add Category</span>
            </button>
        </div>

        <% if (flash != null) {
            boolean isSuccess = "success".equalsIgnoreCase(flashType);
        %>
            <div class="<%= isSuccess ? "success-banner" : "error-banner" %>"
                 role="<%= isSuccess ? "status" : "alert" %>">
                <i class="fa-solid <%= isSuccess ? "fa-circle-check" : "fa-circle-exclamation" %>" aria-hidden="true"></i>
                <span><%= esc(flash) %></span>
            </div>
        <% } %>

        <section class="card-table">
            <table>
                <thead>
                    <tr>
                        <th>#</th>
                        <th>Category Name</th>
                        <th>Description</th>
                        <th>Action</th>
                    </tr>
                </thead>
                <tbody>
                <% if (categories.isEmpty()) { %>
                    <tr>
                        <td colspan="4" style="color:#6c6a80;">No categories yet. Click <strong>+ Add Category</strong> to create one.</td>
                    </tr>
                <% } else {
                    int idx = 1;
                    for (Category c : categories) {
                %>
                    <tr>
                        <td><%= idx++ %></td>
                        <td>
                            <strong><%= esc(c.getCategoryName()) %></strong>
                            <span class="cat-count-pill">(<%= c.getEventCount() %>)</span>
                        </td>
                        <td><%= esc(c.getCategoryDescription()) %></td>
                        <td class="action-icons">
                            <button type="button"
                                    class="btn-link-icon icon-edit"
                                    title="Edit"
                                    style="margin-right:12px;"
                                    onclick="openEditModal(<%= c.getCategoryId() %>, '<%= escJs(c.getCategoryName()) %>', '<%= escJs(c.getCategoryDescription()) %>')">
                                <i class="fa-solid fa-pen" aria-hidden="true"></i>
                            </button>
                            <form method="post" action="<%= ctx %>/manage-categories"
                                  style="display:inline;"
                                  onsubmit="return confirm('Delete this category?');">
                                <input type="hidden" name="action" value="delete">
                                <input type="hidden" name="categoryId" value="<%= c.getCategoryId() %>">
                                <button type="submit" class="btn-link-icon icon-delete" title="Delete">
                                    <i class="fa-solid fa-trash" aria-hidden="true"></i>
                                </button>
                            </form>
                        </td>
                    </tr>
                <%  }
                   } %>
                </tbody>
            </table>
        </section>
    </main>
</div>

<!-- Add New Sports Category Modal -->
<div id="addCategoryModal" class="cat-modal-overlay" role="dialog" aria-modal="true" aria-labelledby="addModalTitle">
    <div class="cat-modal-card">
        <h2 id="addModalTitle">Add New Sports Category</h2>
        <form method="post" action="<%= ctx %>/manage-categories">
            <input type="hidden" name="action" value="create">

            <div class="form-group">
                <label for="addCategoryName">Category Name</label>
                <input id="addCategoryName" type="text" name="categoryName"
                       maxlength="50" required placeholder="e.g. Sepak Takraw">
            </div>

            <div class="form-group">
                <label for="addCategoryDescription">Description</label>
                <textarea id="addCategoryDescription" name="categoryDescription" rows="4"
                          maxlength="255" placeholder="Brief description of the sport category"></textarea>
            </div>

            <div class="cat-modal-actions">
                <button type="button" class="btn-secondary" onclick="closeModals()">Cancel</button>
                <button type="submit" class="btn-primary" style="margin-top:0;">Save Category</button>
            </div>
        </form>
    </div>
</div>

<!-- Edit Sports Category Modal -->
<div id="editCategoryModal" class="cat-modal-overlay" role="dialog" aria-modal="true" aria-labelledby="editModalTitle">
    <div class="cat-modal-card">
        <h2 id="editModalTitle">Edit Sports Category</h2>
        <form method="post" action="<%= ctx %>/manage-categories">
            <input type="hidden" name="action" value="update">
            <input id="editCategoryId" type="hidden" name="categoryId">

            <div class="form-group">
                <label for="editCategoryName">Category Name</label>
                <input id="editCategoryName" type="text" name="categoryName"
                       maxlength="50" required placeholder="e.g. Sepak Takraw">
            </div>

            <div class="form-group">
                <label for="editCategoryDescription">Description</label>
                <textarea id="editCategoryDescription" name="categoryDescription" rows="4"
                          maxlength="255" placeholder="Brief description of the sport category"></textarea>
            </div>

            <div class="cat-modal-actions">
                <button type="button" class="btn-secondary" onclick="closeModals()">Cancel</button>
                <button type="submit" class="btn-primary" style="margin-top:0;">Save Changes</button>
            </div>
        </form>
    </div>
</div>

<script>
    function openAddModal() {
        document.getElementById("addCategoryModal").classList.add("open");
        document.getElementById("addCategoryName").focus();
    }

    function openEditModal(id, name, desc) {
        document.getElementById("editCategoryId").value = id;
        document.getElementById("editCategoryName").value = name;
        document.getElementById("editCategoryDescription").value = desc;
        document.getElementById("editCategoryModal").classList.add("open");
        document.getElementById("editCategoryName").focus();
    }

    function closeModals() {
        document.getElementById("addCategoryModal").classList.remove("open");
        document.getElementById("editCategoryModal").classList.remove("open");
    }

    document.querySelectorAll(".cat-modal-overlay").forEach(function (overlay) {
        overlay.addEventListener("click", function (e) {
            if (e.target === overlay) closeModals();
        });
    });

    document.addEventListener("keydown", function (e) {
        if (e.key === "Escape") closeModals();
    });
</script>
</body>
</html>