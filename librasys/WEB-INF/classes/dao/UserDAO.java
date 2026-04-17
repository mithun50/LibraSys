package dao;

import model.User;
import java.sql.SQLException;

/**
 * UserDAO - Data Access Object interface for User entity
 * Defines CRUD operations for user management
 */
public interface UserDAO {

    /**
     * Validate user credentials for login
     * @param username Username
     * @param password Password
     * @return User object if credentials valid, null otherwise
     * @throws SQLException if database operation fails
     */
    User validateUser(String username, String password) throws SQLException;

    /**
     * Create a new user
     * @param user User object to create
     * @return true if creation successful, false otherwise
     * @throws SQLException if database operation fails
     */
    boolean createUser(User user) throws SQLException;

    /**
     * Find user by ID
     * @param id User ID
     * @return User object if found, null otherwise
     * @throws SQLException if database operation fails
     */
    User findById(int id) throws SQLException;

    /**
     * Find user by username
     * @param username Username
     * @return User object if found, null otherwise
     * @throws SQLException if database operation fails
     */
    User findByUsername(String username) throws SQLException;
}
