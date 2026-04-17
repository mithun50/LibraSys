<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    // Invalidate the session to logout the user
    session.invalidate();
    // Redirect to login page
    response.sendRedirect("login");
%>
