<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page isErrorPage="true" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>404 - Page Not Found</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <style>
        .error-container {
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            background: #f8f9fa;
        }
        .error-code {
            font-size: 8rem;
            font-weight: bold;
            color: #6c757d;
        }
    </style>
</head>
<body>
    <div class="error-container">
        <div class="text-center">
            <div class="error-code">404</div>
            <h1 class="mb-4">Page Not Found</h1>
            <p class="lead text-muted mb-4">The page you are looking for doesn't exist.</p>
            <a href="<%= request.getContextPath() %>/login" class="btn btn-primary">Go to Login</a>
        </div>
    </div>
</body>
</html>
