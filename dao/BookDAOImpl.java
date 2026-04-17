package dao;

import util.DBConnection;
import dao.BookDAO;
import model.Book;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * BookDAOImpl - Implementation of BookDAO interface
 * Uses PreparedStatement to prevent SQL injection
 */
public class BookDAOImpl implements BookDAO {

    private static final String ADD_BOOK = "INSERT INTO books (title, author, price) VALUES (?, ?, ?)";
    private static final String UPDATE_BOOK = "UPDATE books SET title = ?, author = ?, price = ? WHERE id = ?";
    private static final String DELETE_BOOK = "DELETE FROM books WHERE id = ?";
    private static final String GET_ALL_BOOKS = "SELECT * FROM books ORDER BY title ASC";
    private static final String GET_BOOK_BY_ID = "SELECT * FROM books WHERE id = ?";
    private static final String SEARCH_BOOKS = "SELECT * FROM books WHERE title LIKE ? ORDER BY title ASC";

    @Override
    public boolean addBook(Book book) throws SQLException {
        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = DBConnection.getConnection();
            pstmt = conn.prepareStatement(ADD_BOOK);
            pstmt.setString(1, book.getTitle());
            pstmt.setString(2, book.getAuthor());
            pstmt.setDouble(3, book.getPrice());

            int affectedRows = pstmt.executeUpdate();
            return affectedRows > 0;

        } catch (SQLException e) {
            System.err.println("Error adding book: " + e.getMessage());
            throw e;
        } finally {
            closeResources(conn, pstmt, null);
        }
    }

    @Override
    public boolean updateBook(Book book) throws SQLException {
        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = DBConnection.getConnection();
            pstmt = conn.prepareStatement(UPDATE_BOOK);
            pstmt.setString(1, book.getTitle());
            pstmt.setString(2, book.getAuthor());
            pstmt.setDouble(3, book.getPrice());
            pstmt.setInt(4, book.getId());

            int affectedRows = pstmt.executeUpdate();
            return affectedRows > 0;

        } catch (SQLException e) {
            System.err.println("Error updating book: " + e.getMessage());
            throw e;
        } finally {
            closeResources(conn, pstmt, null);
        }
    }

    @Override
    public boolean deleteBook(int id) throws SQLException {
        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = DBConnection.getConnection();
            pstmt = conn.prepareStatement(DELETE_BOOK);
            pstmt.setInt(1, id);

            int affectedRows = pstmt.executeUpdate();
            return affectedRows > 0;

        } catch (SQLException e) {
            System.err.println("Error deleting book: " + e.getMessage());
            throw e;
        } finally {
            closeResources(conn, pstmt, null);
        }
    }

    @Override
    public List<Book> getAllBooks() throws SQLException {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        List<Book> books = new ArrayList<>();

        try {
            conn = DBConnection.getConnection();
            pstmt = conn.prepareStatement(GET_ALL_BOOKS);
            rs = pstmt.executeQuery();

            while (rs.next()) {
                books.add(extractBookFromResultSet(rs));
            }

            return books;

        } catch (SQLException e) {
            System.err.println("Error getting all books: " + e.getMessage());
            throw e;
        } finally {
            closeResources(conn, pstmt, rs);
        }
    }

    @Override
    public Book getBookById(int id) throws SQLException {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBConnection.getConnection();
            pstmt = conn.prepareStatement(GET_BOOK_BY_ID);
            pstmt.setInt(1, id);

            rs = pstmt.executeQuery();

            if (rs.next()) {
                return extractBookFromResultSet(rs);
            }

            return null;

        } catch (SQLException e) {
            System.err.println("Error getting book by ID: " + e.getMessage());
            throw e;
        } finally {
            closeResources(conn, pstmt, rs);
        }
    }

    @Override
    public List<Book> searchBooks(String searchTerm) throws SQLException {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        List<Book> books = new ArrayList<>();

        try {
            conn = DBConnection.getConnection();
            pstmt = conn.prepareStatement(SEARCH_BOOKS);
            pstmt.setString(1, "%" + searchTerm + "%");

            rs = pstmt.executeQuery();

            while (rs.next()) {
                books.add(extractBookFromResultSet(rs));
            }

            return books;

        } catch (SQLException e) {
            System.err.println("Error searching books: " + e.getMessage());
            throw e;
        } finally {
            closeResources(conn, pstmt, rs);
        }
    }

    /**
     * Helper method to extract Book object from ResultSet
     * @param rs ResultSet containing book data
     * @return Book object
     * @throws SQLException if data extraction fails
     */
    private Book extractBookFromResultSet(ResultSet rs) throws SQLException {
        Book book = new Book();
        book.setId(rs.getInt("id"));
        book.setTitle(rs.getString("title"));
        book.setAuthor(rs.getString("author"));
        book.setPrice(rs.getDouble("price"));
        return book;
    }

    /**
     * Helper method to close database resources safely
     * @param conn Connection to close
     * @param pstmt PreparedStatement to close
     * @param rs ResultSet to close
     */
    private void closeResources(Connection conn, PreparedStatement pstmt, ResultSet rs) {
        try {
            if (rs != null) rs.close();
            if (pstmt != null) pstmt.close();
            if (conn != null) conn.close();
        } catch (SQLException e) {
            System.err.println("Error closing resources: " + e.getMessage());
        }
    }
}
