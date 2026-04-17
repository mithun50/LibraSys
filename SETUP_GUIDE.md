# LibraSys — Complete Setup & Troubleshooting Guide

## Environment

| Component | Version | Path |
|-----------|---------|------|
| Java JDK | 17.0.12 | `C:\Program Files\Java\jdk-17` |
| MySQL | 8.0.45 | `C:\Program Files\MySQL\MySQL Server 8.0` |
| Apache Tomcat | 11.0.21 | `C:\Program Files\Apache Software Foundation\Tomcat 11.0` |
| OS | Windows 11 | — |

---

## Issues We Hit & How We Fixed Them

### 1. `mysql` and `catalina.bat` not recognized in terminal
MySQL and Tomcat were installed but their `bin` folders were not in the system PATH.

**Fix — run once in Admin PowerShell:**
```powershell
$current = [System.Environment]::GetEnvironmentVariable("Path", "Machine")
[System.Environment]::SetEnvironmentVariable("Path", $current + ";C:\Program Files\MySQL\MySQL Server 8.0\bin;C:\Program Files\Apache Software Foundation\Tomcat 11.0\bin", "Machine")
[System.Environment]::SetEnvironmentVariable("JAVA_HOME", "C:\Program Files\Java\jdk-17", "Machine")
```
Then close and reopen the terminal.

---

### 2. `<` redirection not working in PowerShell
PowerShell does not support `<` for input redirection like CMD does.

**Fix — use cmd wrapper:**
```powershell
cmd /c '"C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe" -u root -p < D:\Projects\BookNest\librasys.sql'
```

---

### 3. `javac` wildcard `*.java` not working in CMD/PowerShell
`javac controller\*.java` fails in Windows because javac doesn't expand wildcards.

**Fix — collect files into a list first:**
```powershell
$sources = Get-ChildItem "D:\Projects\BookNest\controller","D:\Projects\BookNest\dao","D:\Projects\BookNest\model","D:\Projects\BookNest\util" -Filter "*.java" -Recurse
$sources.FullName | Out-File "$env:TEMP\src.txt" -Encoding ASCII
& "C:\Program Files\Java\jdk-17\bin\javac.exe" -cp "..." -d "..." "@$env:TEMP\src.txt"
```

---

### 4. Tomcat 11 incompatible with `javax.servlet`
Tomcat 10+ migrated from `javax.servlet` to `jakarta.servlet`. The project used the old `javax` imports, so servlets were silently ignored and all URLs returned 404.

**Fix — update all imports in controller files:**
```powershell
$files = Get-ChildItem "D:\Projects\BookNest\controller" -Filter "*.java"
foreach ($f in $files) {
    (Get-Content $f.FullName) -replace 'import javax\.servlet', 'import jakarta.servlet' | Set-Content $f.FullName
}
```
Also copy Tomcat's own `servlet-api.jar` (jakarta version) to replace the bundled one:
```powershell
Copy-Item "C:\Program Files\Apache Software Foundation\Tomcat 11.0\lib\servlet-api.jar" "D:\Projects\BookNest\librasys\WEB-INF\lib\servlet-api.jar" -Force
```

---

### 5. Wrong JSP forward paths in servlets
Servlets were forwarding to `WebContent/jsp/login.jsp` etc. which doesn't exist inside the deployed Tomcat context. The correct path is relative to the webapp root.

**Fix — updated all `getRequestDispatcher` calls:**

| Before | After |
|--------|-------|
| `WebContent/jsp/login.jsp` | `WEB-INF/jsp/login.jsp` |
| `WebContent/jsp/viewBooks.jsp` | `WEB-INF/jsp/viewBooks.jsp` |
| `WebContent/jsp/addBook.jsp` | `WEB-INF/jsp/addBook.jsp` |
| `WebContent/jsp/editBook.jsp` | `WEB-INF/jsp/editBook.jsp` |

---

### 6. Missing `DashboardServlet`
Both `LoginServlet` and `BookServlet` redirect to `"dashboard"` after login, but no servlet was mapped to `/dashboard`. This caused a 404 after successful login.

**Fix — created `controller/DashboardServlet.java`:**
```java
@WebServlet("/dashboard")
public class DashboardServlet extends HttpServlet {
    protected void doGet(HttpServletRequest request, HttpServletResponse response) {
        // session check + forward to WEB-INF/jsp/dashboard.jsp
    }
}
```

---

### 7. Missing `LogoutServlet`
The logout button linked to `/logout` but only a `logout.jsp` existed at the root — not mapped to any URL. Clicking logout gave 404.

**Fix — created `controller/LogoutServlet.java`:**
```java
@WebServlet("/logout")
public class LogoutServlet extends HttpServlet {
    protected void doGet(...) {
        session.invalidate();
        response.sendRedirect("login");
    }
}
```

---

### 8. Database connection failing at login
`DBConnection.java` had an empty password `""` but MySQL was installed with a password.

**Fix — updated `util/DBConnection.java`:**
```java
private static final String JDBC_PASSWORD = "@Mithun#7411";
```

---

### 9. Tomcat `Program Files` folder access denied
Deploying to Tomcat's `webapps` folder requires Administrator privileges since it's under `C:\Program Files`.

**Fix — always run deploy commands in Admin PowerShell.**

---

## Final Working Setup

### One-time setup (already done)
- [x] MySQL PATH added
- [x] Tomcat PATH added  
- [x] JAVA_HOME set
- [x] Database imported via `librasys.sql`
- [x] All servlet imports fixed to `jakarta.servlet`
- [x] JSP paths fixed
- [x] DashboardServlet created
- [x] LogoutServlet created
- [x] DB password set in DBConnection.java

---

## Deploy Command (use this every time you change code)

Run in **Admin PowerShell**:

```powershell
# Compile
$sources = Get-ChildItem "D:\Projects\BookNest\controller","D:\Projects\BookNest\dao","D:\Projects\BookNest\model","D:\Projects\BookNest\util" -Filter "*.java" -Recurse
$sources.FullName | Out-File "$env:TEMP\src.txt" -Encoding ASCII
& "C:\Program Files\Java\jdk-17\bin\javac.exe" -cp "D:\Projects\BookNest\librasys\WEB-INF\lib\servlet-api.jar" -d "D:\Projects\BookNest\librasys\WEB-INF\classes" "@$env:TEMP\src.txt"

# Deploy
$webapp = "C:\Program Files\Apache Software Foundation\Tomcat 11.0\webapps\LibraSys"
Remove-Item $webapp -Recurse -Force
Copy-Item "D:\Projects\BookNest\librasys" -Destination $webapp -Recurse

# Restart Tomcat
net stop Tomcat11; Start-Sleep 3; net start Tomcat11

Write-Host "Done! Open http://localhost:8080/LibraSys/"
```

---

## Import the Database (if resetting)

```powershell
cmd /c '"C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe" -u root -p < D:\Projects\BookNest\librasys.sql'
```

---

## Access the App

```
URL:      http://localhost:8080/LibraSys/
Username: admin
Password: admin123
```

Other accounts:

| Username | Password |
|----------|----------|
| admin | admin123 |
| librarian | lib123 |
| user | user123 |

---

## Troubleshooting

| Problem | Cause | Fix |
|---------|-------|-----|
| `mysql` not recognized | PATH not set | Add MySQL bin to system PATH |
| 404 on all pages | `javax.servlet` used with Tomcat 10+ | Change to `jakarta.servlet` |
| 404 on `/dashboard` | No DashboardServlet | Created `DashboardServlet.java` |
| 404 on `/logout` | No LogoutServlet | Created `LogoutServlet.java` |
| Login error | Wrong DB password | Update `JDBC_PASSWORD` in `DBConnection.java` |
| Deploy fails | Not running as Admin | Right-click → Run as Administrator |
| Port 8080 in use | Another app on 8080 | `netstat -ano \| findstr :8080` then kill the PID |

---

## Tomcat Logs Location

```
C:\Program Files\Apache Software Foundation\Tomcat 11.0\logs\catalina.<date>.log
```

Read latest log in Admin PowerShell:
```powershell
Get-Content "C:\Program Files\Apache Software Foundation\Tomcat 11.0\logs\catalina.$(Get-Date -Format 'yyyy-MM-dd').log" -Tail 50
```
