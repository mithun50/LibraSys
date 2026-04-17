# LibraSys - Library Management System

A complete Java web application for library management with user authentication and book CRUD operations.

## 🚀 Features

- ✅ **User Authentication** - Login/logout with session management
- ✅ **Secure Access** - Protected routes that require authentication
- ✅ **Book Management** - Add, edit, delete, and view books
- 🔍 **Search Functionality** - Search books by title
- 🎨 **Modern UI** - Responsive design with Bootstrap 5
- 🔒 **SQL Injection Prevention** - Uses PreparedStatement
- 📝 **MVC Architecture** - Proper separation of concerns

## 🛠 Tech Stack

- **Backend**: Java 17, JSP, Servlets
- **Database**: MySQL 8.0 with JDBC
- **UI Framework**: Bootstrap 5 (via CDN)
- **Server**: Apache Tomcat 9+
- **Architecture Pattern**: MVC (Model-View-Controller)

## 📁 Project Structure

```
LibraSys/
├── controller/
│   ├── LoginServlet.java          # Authentication controller
│   └── BookServlet.java           # Book CRUD controller
├── model/
│   ├── User.java                  # User entity model
│   └── Book.java                  # Book entity model
├── dao/
│   ├── UserDAO.java               # User DAO interface
│   ├── UserDAOImpl.java           # User DAO implementation
│   ├── BookDAO.java               # Book DAO interface
│   └── BookDAOImpl.java           # Book DAO implementation
├── WebContent/
│   ├── jsp/
│   │   ├── login.jsp              # Login page
│   │   ├── dashboard.jsp          # Dashboard after login
│   │   ├── addBook.jsp            # Add book form
│   │   ├── editBook.jsp           # Edit book form
│   │   ├── viewBooks.jsp          # View all books
│   │   ├── error404.jsp           # 404 error page
│   │   └── error500.jsp           # 500 error page
│   ├── css/
│   └── WEB-INF/
│       └── web.xml                # Web deployment descriptor
├── DBConnection.java              # Database connection utility
├── index.jsp                      # Redirects to login
├── logout.jsp                     # Logout handler
└── librasys.sql                   # Database schema and sample data
```

## 📋 Prerequisites

1. **Java Development Kit (JDK) 17** or higher
2. **Apache Tomcat 9** or higher
3. **MySQL 8.0** or higher
4. **MySQL JDBC Driver** (mysql-connector-j)

## 🗄 Database Setup

### 1. Create Database and Tables

Run the `librasys.sql` script:

```bash
mysql -u root -p < librasys.sql
```

Or manually execute:

```sql
CREATE DATABASE librasys;
USE librasys;

CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL
);

CREATE TABLE books (
    id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    author VARCHAR(255) NOT NULL,
    price DOUBLE NOT NULL
);
```

### 2. Sample Users

The database includes these sample users:

| Username | Password |
|----------|----------|
| admin    | admin123 |
| librarian| lib123   |
| user     | user123  |

⚠️ **Note**: Passwords are stored as plain text for this example. In production, always use password hashing (bcrypt, etc.).

## 🔧 Configuration

### Database Connection Settings

Edit `DBConnection.java` to configure database credentials:

```java
private static final String JDBC_URL = "jdbc:mysql://localhost:3306/librasys?useSSL=false&serverTimezone=UTC";
private static final String JDBC_USERNAME = "root";
private static final String JDBC_PASSWORD = "your_password";
```

## 🚀 Deployment Steps

### Step 1: Download MySQL JDBC Driver

1. Download MySQL Connector/J from: https://dev.mysql.com/downloads/connector/j/
2. Extract and copy the `.jar` file to: `WebContent/WEB-INF/lib/`

### Step 2: Create Project Structure

Ensure all files are in the correct directory structure as shown above.

### Step 3: Deploy to Tomcat

#### Option A: Manual Deployment
1. Copy the entire `LibraSys` folder to `TOMCAT_HOME/webapps/`
2. Start Tomcat
3. Access at: `http://localhost:8080/LibraSys/`

#### Option B: WAR File Deployment
1. Create a WAR file:
   ```bash
   cd LibraSys
   jar -cvf LibraSys.war .
   ```
2. Copy `LibraSys.war` to `TOMCAT_HOME/webapps/`
3. Restart Tomcat
4. Access at: `http://localhost:8080/LibraSys/`

## 📖 Usage Guide

### 1. Login

- Navigate to: `http://localhost:8080/LibraSys/`
- Enter credentials (default: admin/admin123)
- Click "Login"

### 2. Dashboard

After successful login, you'll see:
- Welcome message with your username
- Quick action cards
- Navigation menu

### 3. Manage Books

#### View All Books
- Click "Books" in navigation
- See all books in table format
- Search by title

#### Add New Book
1. Click "Add New Book"
2. Fill in title, author, and price
3. Click "Add Book"

#### Edit Book
1. Click "Edit" on any book row
2. Modify the details
3. Click "Update Book"

#### Delete Book
1. Click "Delete" on any book row
2. Confirm deletion in modal

### 4. Logout

- Click "Logout" button in navigation
- Session is terminated
- Redirected to login page

## 🔐 Security Features

- **Authentication**: User credentials validated from database
- **Session Management**: Secure session handling with timeout
- **Input Validation**: Server-side validation for all inputs
- **SQL Injection Prevention**: All queries use PreparedStatement
- **Protected Routes**: All pages check for active session

## 📊 Database Schema

### Users Table

```sql
CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL
);
```

### Books Table

```sql
CREATE TABLE books (
    id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    author VARCHAR(255) NOT NULL,
    price DOUBLE NOT NULL
);
```

## 🎨 UI Features

- **Responsive Design**: Works on mobile, tablet, and desktop
- **Bootstrap 5**: Modern, clean UI components
- **Navigation Bar**: Easy navigation with user info
- **Alert Messages**: Success/error feedback
- **Confirmation Modals**: Prevent accidental deletions
- **Search Function**: Quick book search

## 🐛 Troubleshooting

### Database Connection Issues

- Check MySQL service is running
- Verify database credentials in `DBConnection.java`
- Ensure `librasys` database exists

### JDBC Driver Issues

- Ensure MySQL JDBC driver JAR is in `WEB-INF/lib/`
- Check for correct driver version compatibility

### Login Not Working

- Check database has sample users
- Verify username and password in database
- Check database connection

### Page Not Found (404)

- Verify Tomcat is running
- Check URL is correct: `http://localhost:8080/LibraSys/`
- Ensure project is deployed in `webapps` folder

## 💻 Development Tips

### Adding New Features

1. **Model**: Add new fields to model classes
2. **DAO**: Add methods to DAO interface and implementation
3. **Controller**: Add new servlet methods or update existing ones
4. **View**: Create or update JSP pages

### Code Quality

- Follow Java naming conventions
- Add comments for complex logic
- Use proper exception handling
- Keep methods focused and concise

### Testing

1. Test all CRUD operations
2. Verify authentication flow
3. Test search functionality
4. Check error handling
5. Test on different browsers

## 📝 License

This project is created for educational purposes.

## 👥 Authors

LibraSys Development Team

## 🙏 Acknowledgments

- Bootstrap for UI framework
- MySQL for database
- Apache Tomcat for web server
- Java Servlets & JSP for backend

---

**Note**: This is a college-level project demonstrating proper MVC architecture with servlets, JSP, and JDBC. For production use, consider implementing:
- Password hashing (bcrypt)
- Role-based access control
- More comprehensive validation
- Logging framework
- Unit and integration tests
