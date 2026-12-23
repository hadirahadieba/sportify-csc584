<%-- 
    Document   : manage-events
    Created on : Dec 22, 2026, 1:49:57 PM
    Author     : irdin
--%>

<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="java.util.List, model.Event, model.User" %>
<%
    response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
    response.setHeader("Pragma", "no-cache");
    response.setDateHeader("Expires", 0);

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
    List<Event> events = (List<Event>) request.getAttribute("events");
    @SuppressWarnings("unchecked")
    List<String> categories = (List<String>) request.getAttribute("categories");
    Event editingEvent = (Event) request.getAttribute("editingEvent");

    String searchQuery = (String) request.getAttribute("searchQuery");
    if (searchQuery == null) searchQuery = "";
    String selectedCategory = (String) request.getAttribute("selectedCategory");
    if (selectedCategory == null || selectedCategory.trim().isEmpty()) selectedCategory = "ALL";
    String selectedStatus = (String) request.getAttribute("selectedStatus");
    if (selectedStatus == null || selectedStatus.trim().isEmpty()) selectedStatus = "ALL";

    String flash = (String) session.getAttribute("flash");
    String flashType = (String) session.getAttribute("flashType");
    session.removeAttribute("flash");
    session.removeAttribute("flashType");

    boolean isEdit = (editingEvent != null);
    String formAction = isEdit ? "updateEvent" : "createEvent";
    String formTitle = isEdit ? "Edit Event (#" + editingEvent.getEventId() + ")" : "Create New Event";
    String defaultBanner = "https://images.unsplash.com/photo-1517649763962-0c623066013b?auto=format&fit=crop&w=800&q=80";
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Sportify | Manage Events</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/style.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css">
    <style>
        .event-modal-overlay {
            display: none;
            position: fixed;
            inset: 0;
            background: rgba(30, 22, 58, 0.65);
            justify-content: center;
            align-items: center;
            z-index: 1000;
            padding: 20px;
            overflow-y: auto;
        }
        .event-modal-overlay.is-open {
            display: flex;
        }
        .event-modal-card {
            background: #ffffff;
            border-radius: 16px;
            width: 100%;
            max-width: 780px;
            max-height: 90vh;
            overflow-y: auto;
            padding: 26px 28px;
            box-shadow: 0 20px 50px rgba(30, 22, 58, 0.28);
        }
        .event-modal-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 18px;
        }
        .modal-close-btn {
            background: #f3f2f8;
            color: #2d2a4a;
            border: none;
            width: 34px;
            height: 34px;
            border-radius: 8px;
            font-size: 16px;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            justify-content: center;
        }
        .modal-close-btn:hover {
            background: #e5e2f2;
        }
        .event-cell {
            display: flex;
            align-items: center;
            gap: 12px;
        }
        .event-thumb {
            width: 64px;
            height: 44px;
            object-fit: cover;
            border-radius: 8px;
            border: 1px solid #e2dfef;
            flex-shrink: 0;
        }
    </style>
</head>
<body>
<div class="app-layout">
    <aside class="sidebar">
        <div class="logo"><span>🏃</span><span>Sportify</span></div>
        <a href="<%= request.getContextPath() %>/admin-dashboard">
            <i class="fa-solid fa-gauge-high"></i> Dashboard
        </a>
        <a href="<%= request.getContextPath() %>/manage-events" class="active">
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
                <h1>Manage Events</h1>
                <p style="color:#6c6a80; font-size:14px;">Create, update, toggle status, or remove community sports events.</p>
            </div>
            <div style="display:flex; gap:10px; flex-wrap:wrap;">
                <button type="button" id="openAddEventBtn" class="btn-small" style="border:none; cursor:pointer;">
                    <i class="fa-solid fa-plus"></i> Add Event
                </button>
                <% if (isEdit) { %>
                    <a href="<%= request.getContextPath() %>/manage-events" class="btn-small" style="background:#eceaf5; color:#2d2a4a;">
                        Cancel Edit
                    </a>
                <% } %>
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

        <form method="get" action="<%= request.getContextPath() %>/manage-events" class="card-table"
              style="display:flex; gap:12px; flex-wrap:wrap; align-items:center; margin-bottom:20px; padding:16px 20px;">
            <input type="text" name="search" value="<%= searchQuery %>" placeholder="Search event or venue..."
                   style="flex:1; min-width:200px; padding:10px 14px; border:1px solid #e2dfef; border-radius:8px; font-size:14px;">
            <select name="category" style="padding:10px 14px; border:1px solid #e2dfef; border-radius:8px; font-size:14px;">
                <option value="ALL" <%= "ALL".equalsIgnoreCase(selectedCategory) ? "selected" : "" %>>All Categories</option>
                <% if (categories != null) {
                    for (String cat : categories) { %>
                        <option value="<%= cat %>" <%= cat.equalsIgnoreCase(selectedCategory) ? "selected" : "" %>><%= cat %></option>
                <%  }
                } %>
            </select>
            <select name="status" style="padding:10px 14px; border:1px solid #e2dfef; border-radius:8px; font-size:14px;">
                <option value="ALL" <%= "ALL".equalsIgnoreCase(selectedStatus) ? "selected" : "" %>>All Statuses</option>
                <option value="OPEN" <%= "OPEN".equalsIgnoreCase(selectedStatus) ? "selected" : "" %>>OPEN</option>
                <option value="CLOSED" <%= "CLOSED".equalsIgnoreCase(selectedStatus) ? "selected" : "" %>>CLOSED</option>
            </select>
            <button type="submit" class="btn-small" style="border:none; cursor:pointer;">
                <i class="fa-solid fa-filter"></i> Filter
            </button>
            <a href="<%= request.getContextPath() %>/manage-events" style="font-size:13px; color:#5b469c; text-decoration:none; font-weight:600;">Reset</a>
        </form>

        <section class="card-table">
            <h2 style="font-size:17px; margin-bottom:16px;">Events Catalog</h2>
            <% if (events == null || events.isEmpty()) { %>
                <p style="color:#6c6a80; font-size:14px;">No events found matching the current filters.</p>
            <% } else { %>
                <table>
                    <thead>
                        <tr>
                            <th>ID</th>
                            <th>Event</th>
                            <th>Category</th>
                            <th>Schedule</th>
                            <th>Venue</th>
                            <th>Slots Left</th>
                            <th>Status</th>
                            <th>Actions</th>
                        </tr>
                    </thead>
                    <tbody>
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
                        <tr>
                            <td>#<%= e.getEventId() %></td>
                            <td>
                                <div class="event-cell">
                                    <img src="<%= imgSrc %>" alt="<%= e.getEventName() %>" class="event-thumb">
                                    <strong><%= e.getEventName() %></strong>
                                </div>
                            </td>
                            <td><%= e.getCategoryName() %></td>
                            <td><%= e.getEventDate() %><br><span style="color:#6c6a80; font-size:12px;"><%= e.getEventTime() %></span></td>
                            <td><%= e.getEventVenue() %></td>
                            <td><%= e.getSlotsLeft() %> / <%= e.getMaxParticipants() %></td>
                            <td>
                                <span class="badge <%= isOpen ? "badge-open" : "badge-closed" %>">
                                    <%= e.getEventStatus() %>
                                </span>
                            </td>
                            <td class="action-icons" style="white-space:nowrap;">
                                <a href="<%= request.getContextPath() %>/manage-events?editId=<%= e.getEventId() %>"
                                   class="icon-edit" title="Edit Event">
                                    <i class="fa-solid fa-pen-to-square"></i>
                                </a>

                                <form method="post" action="<%= request.getContextPath() %>/app" style="display:inline;">
                                    <input type="hidden" name="action" value="toggleEventStatus">
                                    <input type="hidden" name="eventId" value="<%= e.getEventId() %>">
                                    <input type="hidden" name="nextStatus" value="<%= isOpen ? "CLOSED" : "OPEN" %>">
                                    <button type="submit" title="<%= isOpen ? "Close Registration" : "Open Registration" %>"
                                            style="background:none; border:none; cursor:pointer; color:#5b469c; font-size:15px; margin-right:10px;">
                                        <i class="fa-solid <%= isOpen ? "fa-lock" : "fa-lock-open" %>"></i>
                                    </button>
                                </form>

                                <form method="post" action="<%= request.getContextPath() %>/app" style="display:inline;"
                                      onsubmit="return confirm('Delete event &quot;<%= e.getEventName().replace("\"", "&quot;") %>&quot;?');">
                                    <input type="hidden" name="action" value="deleteEvent">
                                    <input type="hidden" name="eventId" value="<%= e.getEventId() %>">
                                    <button type="submit" title="Delete Event"
                                            style="background:none; border:none; cursor:pointer; color:#e11d48; font-size:15px;">
                                        <i class="fa-solid fa-trash"></i>
                                    </button>
                                </form>
                            </td>
                        </tr>
                        <% } %>
                    </tbody>
                </table>
            <% } %>
        </section>
    </main>
</div>

<div id="eventModal" class="event-modal-overlay <%= isEdit ? "is-open" : "" %>"
     role="dialog" aria-modal="true" aria-labelledby="eventModalTitle">
    <div class="event-modal-card">
        <div class="event-modal-header">
            <h2 id="eventModalTitle" style="font-size:18px; color:#2d2a4a;"><%= formTitle %></h2>
            <button type="button" id="closeEventModalBtn" class="modal-close-btn" aria-label="Close modal">
                <i class="fa-solid fa-xmark"></i>
            </button>
        </div>

        <form id="eventForm" method="post"
              action="<%= request.getContextPath() %>/manage-events"
              enctype="multipart/form-data">
            <input type="hidden" id="formAction" name="action" value="<%= formAction %>">
            <% if (isEdit) { %>
                <input type="hidden" id="eventIdField" name="eventId" value="<%= editingEvent.getEventId() %>">
                <input type="hidden" id="existingImageUrl" name="existingImageUrl"
                       value="<%= editingEvent.getEventImageUrl() != null ? editingEvent.getEventImageUrl() : "" %>">
            <% } %>

            <div style="display:grid; grid-template-columns:repeat(auto-fit, minmax(220px, 1fr)); gap:16px;">
                <div class="form-group" style="margin-bottom:0;">
                    <label for="eventName">Event Name</label>
                    <input id="eventName" type="text" name="eventName" required maxlength="120"
                           value="<%= isEdit && editingEvent.getEventName() != null ? editingEvent.getEventName() : "" %>"
                           placeholder="e.g. Sunset 5K Fun Run">
                </div>

                <div class="form-group" style="margin-bottom:0;">
                    <label for="categoryName">Category</label>
                    <input id="categoryName" type="text" name="categoryName" list="categoryOptions" required maxlength="60"
                           value="<%= isEdit && editingEvent.getCategoryName() != null ? editingEvent.getCategoryName() : "" %>"
                           placeholder="e.g. Running, Badminton, Cycling">
                    <datalist id="categoryOptions">
                        <% if (categories != null) {
                            for (String cat : categories) { %>
                                <option value="<%= cat %>"></option>
                        <%  }
                        } %>
                    </datalist>
                </div>

                <div class="form-group" style="margin-bottom:0;">
                    <label for="eventDate">Date</label>
                    <input id="eventDate" type="date" name="eventDate" required
                           value="<%= isEdit && editingEvent.getEventDate() != null ? editingEvent.getEventDate() : "" %>">
                </div>

                <div class="form-group" style="margin-bottom:0;">
                    <label for="eventTime">Time</label>
                    <input id="eventTime" type="text" name="eventTime" required maxlength="50"
                           value="<%= isEdit && editingEvent.getEventTime() != null ? editingEvent.getEventTime() : "" %>"
                           placeholder="e.g. 07:00 AM - 09:30 AM">
                </div>

                <div class="form-group" style="margin-bottom:0;">
                    <label for="eventVenue">Venue</label>
                    <input id="eventVenue" type="text" name="eventVenue" required maxlength="140"
                           value="<%= isEdit && editingEvent.getEventVenue() != null ? editingEvent.getEventVenue() : "" %>"
                           placeholder="e.g. Taman Merdeka">
                </div>

                <div class="form-group" style="margin-bottom:0;">
                    <label for="maxParticipants">Max Participants</label>
                    <input id="maxParticipants" type="number" name="maxParticipants" min="1" max="100000" required
                           value="<%= isEdit ? editingEvent.getMaxParticipants() : 50 %>">
                </div>

                <div class="form-group" style="margin-bottom:0;">
                    <label for="eventStatus">Status</label>
                    <% String currentStatus = isEdit && editingEvent.getEventStatus() != null ? editingEvent.getEventStatus() : "OPEN"; %>
                    <select id="eventStatus" name="eventStatus">
                        <option value="OPEN" <%= "OPEN".equalsIgnoreCase(currentStatus) ? "selected" : "" %>>OPEN</option>
                        <option value="CLOSED" <%= "CLOSED".equalsIgnoreCase(currentStatus) ? "selected" : "" %>>CLOSED</option>
                    </select>
                </div>

                <div class="form-group" style="margin-bottom:0;">
                    <label for="eventImageFile">Banner Image (Optional)</label>
                    <input id="eventImageFile" type="file" name="eventImageFile" accept="image/*">
                </div>
            </div>

            <div class="form-group" style="margin-top:16px;">
                <label for="eventDescription">Description</label>
                <textarea id="eventDescription" name="eventDescription" rows="3"
                          placeholder="Event rules, attire, check-in notes..."><%= isEdit && editingEvent.getEventDescription() != null ? editingEvent.getEventDescription() : "" %></textarea>
            </div>

            <div style="display:flex; justify-content:flex-end; gap:10px; flex-wrap:wrap;">
                <button type="button" id="cancelEventModalBtn" class="btn-small"
                        style="background:#eceaf5; color:#2d2a4a; border:none; cursor:pointer;">
                    Cancel
                </button>
                <button type="submit" class="btn-small" style="border:none; cursor:pointer;">
                    <i class="fa-solid <%= isEdit ? "fa-floppy-disk" : "fa-plus" %>"></i>
                    <%= isEdit ? "Save Changes" : "Create Event" %>
                </button>
            </div>
        </form>
    </div>
</div>

<script>
    (function () {
        var modal = document.getElementById("eventModal");
        var openBtn = document.getElementById("openAddEventBtn");
        var closeBtn = document.getElementById("closeEventModalBtn");
        var cancelBtn = document.getElementById("cancelEventModalBtn");
        var isEditMode = <%= isEdit %>;
        var baseUrl = "<%= request.getContextPath() %>/manage-events";

        function resetToCreateForm() {
            var form = document.getElementById("eventForm");
            var actionInput = document.getElementById("formAction");
            var idField = document.getElementById("eventIdField");
            var existingImgField = document.getElementById("existingImageUrl");
            var titleEl = document.getElementById("eventModalTitle");

            form.reset();
            actionInput.value = "createEvent";
            if (idField) {
                idField.remove();
            }
            if (existingImgField) {
                existingImgField.remove();
            }
            document.getElementById("maxParticipants").value = 50;
            document.getElementById("eventStatus").value = "OPEN";
            titleEl.textContent = "Create New Event";
            isEditMode = false;
        }

        function openModal() {
            modal.classList.add("is-open");
            document.getElementById("eventName").focus();
        }

        function closeModal() {
            modal.classList.remove("is-open");
            if (isEditMode) {
                window.location.href = baseUrl;
            }
        }

        if (openBtn) {
            openBtn.addEventListener("click", function () {
                if (isEditMode) {
                    window.location.href = baseUrl;
                    return;
                }
                resetToCreateForm();
                openModal();
            });
        }

        if (closeBtn) {
            closeBtn.addEventListener("click", closeModal);
        }
        if (cancelBtn) {
            cancelBtn.addEventListener("click", closeModal);
        }

        modal.addEventListener("click", function (e) {
            if (e.target === modal) {
                closeModal();
            }
        });

        document.addEventListener("keydown", function (e) {
            if (e.key === "Escape" && modal.classList.contains("is-open")) {
                closeModal();
            }
        });
    })();
</script>
</body>
</html>