# BookNest - Book Management System

A complete Java web application for managing book inventory using JSP, Servlets, and MySQL.

## Features

- ✅ Complete CRUD operations for books
- 🔍 Search functionality by title, author, or ISBN
- 📊 Filter by category
- 🎨 Modern responsive UI with Bootstrap
- 🔒 SQL injection prevention with PreparedStatement
- 📝 MVC architecture
- 🏗️ DAO pattern implementation

## Tech Stack

- **Backend**: Java 17, JSP, Servlets
- **Database**: MySQL with JDBC
- **UI**: Bootstrap 5 (via CDN)
- **Server**: Apache Tomcat 9+
- **Build**: Maven (optional, can use manual deployment)

## Project Structure

```
BookNest/
├── src/
│   ├── main/
│   │   ├── java/
│   │   │   └── com/
│   │   │       └── booknest/
│   │   │           ├── model/
│   │   │           │   └── Book.java
│   │   │           ├── dao/
│   │   │           │   ├── BookDAO.java
│   │   │           │   └── BookDAOImpl.java
│   │   │           ├── servlet/
│   │   │           │   └── BookController.java
│   │   │           ├── filter/
│   │   │           │   └── EncodingFilter.java
│   │   │           └── util/
│   │   │               └── DatabaseConnection.java
│   │   ├── resources/
│   │   │   └── database.properties
│   │   └── webapp/
│   │       ├── WEB-INF/
│   │       │   ├── web.xml
│   │       │   └── jsp/
│   │       │       ├── bookList.jsp
│   │       │       ├── bookForm.jsp
│   │       │       ├── bookView.jsp
│   │       │       ├── error404.jsp
│   │       │       └── error500.jsp
│   │       └── index.jsp
└── database/
    └── schema.sql
```

## Prerequisites

1. **Java Development Kit (JDK) 17** or higher
2. **Apache Tomcat 9** or higher
3. **MySQL 8.0** or higher
4. **MySQL JDBC Driver** (mysql-connector-j)

## Installation & Setup

### 1. Database Setup

```sql
-- Execute the schema.sql file to create database and tables
mysql -u root -p < database/schema.sql
```

Or run the SQL commands from the schema.sql file manually.

### 2. Configure Database Connection

Edit `src/main/resources/database.properties`:

```properties
db.url=jdbc:mysql://localhost:3306/booknest?useSSL=false&serverTimezone=UTC
db.username=root
db.password=your_password
```

### 3. Add MySQL JDBC Driver

Download the MySQL JDBC driver and place it in `src/main/webapp/WEB-INF/lib/`:
- Download from: https://dev.mysql.com/downloads/connector/j/
- Place the `.jar` file in `WEB-INF/lib/`

### 4. Deploy to Tomcat

#### Option A: Manual Deployment
1. Create a WAR file or copy the project structure
2. Copy the project to `TOMCAT_HOME/webapps/BookNest/`
3. Restart Tomcat
4. Access at: `http://localhost:8080/BookNest/`

#### Option B: WAR File Deployment
1. Create WAR file: `jar -cvf BookNest.war .`
2. Copy `BookNest.war` to `TOMCAT_HOME/webapps/`
3. Restart Tomcat
4. Access at: `http://localhost:8080/BookNest/`

## Usage

1. **Home Page**: `http://localhost:8080/BookNest/`
2. **Book List**: `http://localhost:8080/BookNest/books`
3. **Add Book**: Click "Add New Book" button
4. **Edit Book**: Click "Edit" on any book card
5. **View Book**: Click "View" on any book card
6. **Delete Book**: Click "Delete" on any book card
7. **Search**: Use the search form to find books

## Database Schema

### Books Table

```sql
CREATE TABLE books (
    id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    author VARCHAR(255) NOT NULL,
    isbn VARCHAR(20) UNIQUE NOT NULL,
    publisher VARCHAR(255),
    publication_year INT,
    category VARCHAR(100),
    quantity INT DEFAULT 1,
    price DECIMAL(10, 2) NOT NULL,
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);
```

## Features Details

### Security
- PreparedStatement for all SQL queries (SQL injection prevention)
- UTF-8 encoding for all requests/responses
- Input validation on server side

### MVC Architecture
- **Model**: `Book.java` - Entity class
- **View**: JSP pages - Presentation layer
- **Controller**: `BookController.java` - Handles HTTP requests
- **DAO**: `BookDAOImpl.java` - Data access layer

### Supported Categories
- Fiction
- Non-Fiction
- Science Fiction
- Fantasy
- Mystery
- Romance
- Thriller
- Biography
- History
- Science
- Technology
- Other

## Troubleshooting

### Database Connection Issues
- Check MySQL service is running
- Verify database credentials in `database.properties`
- Ensure the database `booknest` exists

### JDBC Driver Issues
- Ensure MySQL JDBC driver JAR is in `WEB-INF/lib/`
- Check for correct driver version compatibility

### Port Issues
- Default Tomcat port: 8080
- Change if needed in `TOMCAT_HOME/conf/server.xml`

## Development

### Adding New Features
1. Add methods to `BookDAO` interface
2. Implement methods in `BookDAOImpl`
3. Add actions in `BookController`
4. Create/update JSP pages as needed

### Code Style
- Follow Java naming conventions
- Add comments for complex logic
- Keep methods focused and concise
- Use proper exception handling

## License

This project is created for educational purposes.

## Author

BookNest Development Team

## Acknowledgments

- Bootstrap for UI framework
- MySQL for database
- Apache Tomcat for web server
