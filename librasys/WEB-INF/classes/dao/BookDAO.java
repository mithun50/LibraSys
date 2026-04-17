package dao;

import model.Book;
import java.sql.SQLException;
import java.util.List;

/**
 * BookDAO - Data Access Object interface for Book entity
 * Defines CRUD operations for book management
 */
public interface BookDAO {

    /**
     * Add a new book
     * @param book Book object to add
     * @return true if addition successful, false otherwise
     * @throws SQLException if database operation fails
     */
    boolean addBook(Book book) throws SQLException;

    /**
     * Update an existing book
     * @param book Book object with updated data
     * @return true if update successful, false otherwise
     * @throws SQLException if database operation fails
     */
    boolean updateBook(Book book) throws SQLException;

    /**
     * Delete a book by ID
     * @param id Book ID
     * @return true if deletion successful, false otherwise
     * @throws SQLException if database operation fails
     */
    boolean deleteBook(int id) throws SQLException;

    /**
     * Get all books
     * @return List of all books
     * @throws SQLException if database operation fails
     */
    List<Book> getAllBooks() throws SQLException;

    /**
     * Find book by ID
     * @param id Book ID
     * @return Book object if found, null otherwise
     * @throws SQLException if database operation fails
     */
    Book getBookById(int id) throws SQLException;

    /**
     * Search books by title
     * @param searchTerm Search term
     * @return List of matching books
     * @throws SQLException if database operation fails
     */
    List<Book> searchBooks(String searchTerm) throws SQLException;
}
