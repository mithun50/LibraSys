-- LibraSys Database Schema
-- Library Management System Database

-- Create database
CREATE DATABASE IF NOT EXISTS librasys CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

USE librasys;

-- Create users table
CREATE TABLE IF NOT EXISTS users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create books table
CREATE TABLE IF NOT EXISTS books (
    id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    author VARCHAR(255) NOT NULL,
    price DOUBLE NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Insert sample users (passwords are stored as plain text for this example)
-- In production, always use proper password hashing (bcrypt, etc.)
INSERT INTO users (username, password) VALUES
('admin', 'admin123'),
('librarian', 'lib123'),
('user', 'user123');

-- Insert sample books
INSERT INTO books (title, author, price) VALUES
('The Great Gatsby', 'F. Scott Fitzgerald', 15.99),
('To Kill a Mockingbird', 'Harper Lee', 12.99),
('1984', 'George Orwell', 14.99),
('Pride and Prejudice', 'Jane Austen', 11.99),
('The Catcher in the Rye', 'J.D. Salinger', 13.99),
('The Hobbit', 'J.R.R. Tolkien', 16.99),
('Clean Code', 'Robert C. Martin', 42.99),
('Design Patterns', 'Erich Gamma', 54.99),
('The Da Vinci Code', 'Dan Brown', 17.99),
('Harry Potter', 'J.K. Rowling', 19.99);

-- Display sample data
SELECT * FROM users;
SELECT * FROM books;
