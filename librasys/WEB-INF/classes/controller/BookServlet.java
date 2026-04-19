package controller;

import dao.BookDAOImpl;
import dao.BookDAO;
import model.Book;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;

/**
 * BookServlet - Handles book CRUD operations
 * Follows MVC pattern as controller layer
 */
@WebServlet("/book")
public class BookServlet extends HttpServlet {

    private BookDAO bookDAO;

    @Override
    public void init() throws ServletException {
        // Initialize BookDAO
        bookDAO = new BookDAOImpl();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // Check if user is logged in
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect("login");
            return;
        }

        String action = request.getParameter("action");

        if (action == null) {
            action = "view";
        }

        try {
            switch (action) {
                case "add":
                    showAddBookForm(request, response);
                    break;
                case "edit":
                    showEditBookForm(request, response);
                    break;
                case "delete":
                    deleteBook(request, response);
                    break;
                case "search":
                    searchBooks(request, response);
                    break;
                default: // view
                    viewBooks(request, response);
                    break;
            }
        } catch (Exception e) {
            System.err.println("Error processing GET request: " + e.getMessage());
            throw new ServletException("Error processing request", e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // Check if user is logged in
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect("login");
            return;
        }

        String action = request.getParameter("action");

        try {
            switch (action) {
                case "add":
                    addBook(request, response);
                    break;
                case "update":
                    updateBook(request, response);
                    break;
                default:
                    response.sendRedirect("book?action=view");
                    break;
            }
        } catch (Exception e) {
            System.err.println("Error processing POST request: " + e.getMessage());
            throw new ServletException("Error processing request", e);
        }
    }

    /**
     * View all books
     */
    private void viewBooks(HttpServletRequest request, HttpServletResponse response)
            throws Exception {

        List<Book> books = bookDAO.getAllBooks();
        request.setAttribute("books", books);
        request.getRequestDispatcher("WEB-INF/jsp/viewBooks.jsp").forward(request, response);
    }

    /**
     * Search books by title
     */
    private void searchBooks(HttpServletRequest request, HttpServletResponse response)
            throws Exception {

        String searchTerm = request.getParameter("searchTerm");
        List<Book> books = bookDAO.searchBooks(searchTerm);
        request.setAttribute("books", books);
        request.setAttribute("searchTerm", searchTerm);
        request.getRequestDispatcher("WEB-INF/jsp/viewBooks.jsp").forward(request, response);
    }

    /**
     * Show form to add new book
     */
    private void showAddBookForm(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.getRequestDispatcher("WEB-INF/jsp/addBook.jsp").forward(request, response);
    }

    /**
     * Show form to edit existing book
     */
    private void showEditBookForm(HttpServletRequest request, HttpServletResponse response)
            throws Exception {

        int id = Integer.parseInt(request.getParameter("id"));
        Book book = bookDAO.getBookById(id);

        if (book == null) {
            request.setAttribute("error", "Book not found");
            viewBooks(request, response);
            return;
        }

        request.setAttribute("book", book);
        request.getRequestDispatcher("WEB-INF/jsp/editBook.jsp").forward(request, response);
    }

    /**
     * Add new book
     */
    private void addBook(HttpServletRequest request, HttpServletResponse response)
            throws Exception {

        String title = request.getParameter("title");
        String author = request.getParameter("author");
        String priceStr = request.getParameter("price");

        // Validate input
        if (title == null || title.trim().isEmpty() ||
            author == null || author.trim().isEmpty() ||
            priceStr == null || priceStr.trim().isEmpty()) {

            request.setAttribute("error", "All fields are required");
            showAddBookForm(request, response);
            return;
        }

        double price;
        try {
            price = Double.parseDouble(priceStr);
            if (price <= 0) {
                request.setAttribute("error", "Price must be greater than 0");
                showAddBookForm(request, response);
                return;
            }
        } catch (NumberFormatException e) {
            request.setAttribute("error", "Invalid price format");
            showAddBookForm(request, response);
            return;
        }

        // Create and save book
        Book book = new Book(title, author, price);
        bookDAO.addBook(book);

        // Redirect to view books with success message
        request.getSession().setAttribute("success", "Book added successfully");
        response.sendRedirect("book?action=view");
    }

    /**
     * Update existing book
     */
    private void updateBook(HttpServletRequest request, HttpServletResponse response)
            throws Exception {

        int id = Integer.parseInt(request.getParameter("id"));
        String title = request.getParameter("title");
        String author = request.getParameter("author");
        String priceStr = request.getParameter("price");

        // Validate input
        if (title == null || title.trim().isEmpty() ||
            author == null || author.trim().isEmpty() ||
            priceStr == null || priceStr.trim().isEmpty()) {

            request.setAttribute("error", "All fields are required");
            showEditBookForm(request, response);
            return;
        }

        double price;
        try {
            price = Double.parseDouble(priceStr);
            if (price <= 0) {
                request.setAttribute("error", "Price must be greater than 0");
                showEditBookForm(request, response);
                return;
            }
        } catch (NumberFormatException e) {
            request.setAttribute("error", "Invalid price format");
            showEditBookForm(request, response);
            return;
        }

        // Update book
        Book book = new Book(id, title, author, price);
        bookDAO.updateBook(book);

        // Redirect to view books with success message
        request.getSession().setAttribute("success", "Book updated successfully");
        response.sendRedirect("book?action=view");
    }

    /**
     * Delete book
     */
    private void deleteBook(HttpServletRequest request, HttpServletResponse response)
            throws Exception {

        int id = Integer.parseInt(request.getParameter("id"));
        bookDAO.deleteBook(id);

        // Redirect to view books with success message
        request.getSession().setAttribute("success", "Book deleted successfully");
        response.sendRedirect("book?action=view");
    }
}
