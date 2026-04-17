<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.User" %>
<%@ page import="model.Book" %>
<%-- Check if user is logged in --%>
<% User user = (User) session.getAttribute("user");
   if (user == null) {
       response.sendRedirect("login");
       return;
   }
   Book book = (Book) request.getAttribute("book");
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>LibraSys - Edit Book</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
</head>
<body>
    <!-- Navigation Bar -->
    <nav class="navbar navbar-expand-lg navbar-dark bg-primary">
        <div class="container">
            <a class="navbar-brand" href="dashboard">📚 LibraSys</a>
            <div class="navbar-nav">
                <a class="nav-link" href="dashboard">Dashboard</a>
                <a class="nav-link active" href="book?action=view">Books</a>
            </div>
            <div class="d-flex align-items-center">
                <span class="text-white me-3">Welcome, <%= user.getUsername() %></span>
                <a href="logout" class="btn btn-outline-light btn-sm">Logout</a>
            </div>
        </div>
    </nav>

    <!-- Main Content -->
    <div class="container my-4">
        <div class="row justify-content-center">
            <div class="col-md-6">
                <div class="card">
                    <div class="card-header">
                        <h4 class="mb-0">✏️ Edit Book</h4>
                    </div>
                    <div class="card-body">
                        <!-- Error Message -->
                        <% if (request.getAttribute("error") != null) { %>
                            <div class="alert alert-danger" role="alert">
                                <%= request.getAttribute("error") %>
                            </div>
                        <% } %>

                        <form action="book" method="post">
                            <input type="hidden" name="action" value="update">
                            <input type="hidden" name="id" value="<%= book.getId() %>">

                            <div class="mb-3">
                                <label for="title" class="form-label">Book Title *</label>
                                <input type="text" class="form-control" id="title" name="title"
                                       value="<%= book.getTitle() %>" required>
                            </div>

                            <div class="mb-3">
                                <label for="author" class="form-label">Author Name *</label>
                                <input type="text" class="form-control" id="author" name="author"
                                       value="<%= book.getAuthor() %>" required>
                            </div>

                            <div class="mb-3">
                                <label for="price" class="form-label">Price ($) *</label>
                                <input type="number" class="form-control" id="price" name="price"
                                       value="<%= book.getPrice() %>" step="0.01" min="0" required>
                            </div>

                            <div class="d-grid gap-2 d-md-flex justify-content-md-end">
                                <a href="book?action=view" class="btn btn-secondary">Cancel</a>
                                <button type="submit" class="btn btn-primary">Update Book</button>
                            </div>
                        </form>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
