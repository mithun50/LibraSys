<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.User" %>
<%@ page import="model.Book" %>
<%@ page import="java.util.List" %>
<%-- Check if user is logged in --%>
<% User user = (User) session.getAttribute("user");
   if (user == null) {
       response.sendRedirect("login");
       return;
   }
   List<Book> books = (List<Book>) request.getAttribute("books");
   String searchTerm = (String) request.getAttribute("searchTerm");
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>LibraSys - View Books</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <style>
        .book-table {
            background: white;
            border-radius: 10px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
        }
        .action-btn {
            margin-right: 5px;
        }
    </style>
</head>
<body>
    <!-- Navigation Bar -->
    <nav class="navbar navbar-expand-lg navbar-dark bg-primary">
        <div class="container">
            <a class="navbar-brand" href="dashboard">📚 LibraSys</a>
            <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#navbarNav">
                <span class="navbar-toggler-icon"></span>
            </button>
            <div class="collapse navbar-collapse" id="navbarNav">
                <ul class="navbar-nav me-auto">
                    <li class="nav-item">
                        <a class="nav-link" href="dashboard">Dashboard</a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link active" href="book?action=view">Books</a>
                    </li>
                </ul>
                <div class="d-flex align-items-center">
                    <span class="text-white me-3">Welcome, <%= user.getUsername() %></span>
                    <a href="logout" class="btn btn-outline-light btn-sm">Logout</a>
                </div>
            </div>
        </div>
    </nav>

    <!-- Main Content -->
    <div class="container my-4">
        <div class="d-flex justify-content-between align-items-center mb-4">
            <h2>📖 All Books</h2>
            <a href="book?action=add" class="btn btn-success">
                <i class="bi bi-plus-circle"></i> Add New Book
            </a>
        </div>

        <!-- Alert Messages -->
        <% if (session.getAttribute("success") != null) { %>
            <div class="alert alert-success alert-dismissible fade show" role="alert">
                <%= session.getAttribute("success") %>
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
            <% session.removeAttribute("success"); %>
        <% } %>

        <!-- Search Form -->
        <div class="card mb-4">
            <div class="card-body">
                <form action="book" method="get" class="d-flex">
                    <input type="hidden" name="action" value="search">
                    <input type="text" name="searchTerm" class="form-control me-2"
                           placeholder="Search by book title..." value="<%= searchTerm != null ? searchTerm : "" %>">
                    <button type="submit" class="btn btn-primary">Search</button>
                    <a href="book?action=view" class="btn btn-outline-secondary ms-2">Show All</a>
                </form>
            </div>
        </div>

        <!-- Books Table -->
        <div class="book-table">
            <table class="table table-hover mb-0">
                <thead class="table-light">
                    <tr>
                        <th>ID</th>
                        <th>Title</th>
                        <th>Author</th>
                        <th>Price</th>
                        <th>Actions</th>
                    </tr>
                </thead>
                <tbody>
                    <% if (books == null || books.isEmpty()) { %>
                        <tr>
                            <td colspan="5" class="text-center">
                                <div class="alert alert-info mb-0">
                                    <strong>No books found!</strong>
                                    <% if (searchTerm != null) { %>
                                        <br>Try searching for something else.
                                    <% } else { %>
                                        <br>Add your first book to get started.
                                    <% } %>
                                </div>
                            </td>
                        </tr>
                    <% } else {
                        for (Book book : books) { %>
                            <tr>
                                <td><%= book.getId() %></td>
                                <td><%= book.getTitle() %></td>
                                <td><%= book.getAuthor() %></td>
                                <td>$<%= String.format("%.2f", book.getPrice()) %></td>
                                <td>
                                    <a href="book?action=edit&id=<%= book.getId() %>"
                                       class="btn btn-sm btn-primary action-btn">Edit</a>
                                    <a href="javascript:void(0)" onclick="confirmDelete(<%= book.getId() %>)"
                                       class="btn btn-sm btn-danger action-btn">Delete</a>
                                </td>
                            </tr>
                        <% }
                    } %>
                </tbody>
            </table>
        </div>
    </div>

    <!-- Delete Confirmation Modal -->
    <div class="modal fade" id="deleteModal" tabindex="-1">
        <div class="modal-dialog">
            <div class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title">Confirm Delete</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body">
                    Are you sure you want to delete this book? This action cannot be undone.
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
                    <a id="confirmDeleteBtn" href="#" class="btn btn-danger">Delete</a>
                </div>
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        function confirmDelete(bookId) {
            var deleteModal = new bootstrap.Modal(document.getElementById('deleteModal'));
            document.getElementById('confirmDeleteBtn').href = 'book?action=delete&id=' + bookId;
            deleteModal.show();
        }
    </script>
</body>
</html>
