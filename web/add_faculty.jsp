<%-- 
    Document   : add_faculty
    Created on : 28-Aug-2025, 10:19:32 am
    Author     : laksh
--%>

<%@ page import="java.sql.*" %>
<%@ page session="true" %>
<%
    // Admin session check
    String adminUser = (String) session.getAttribute("adminUser");
    if(adminUser == null || !adminUser.equals("admin")){
        response.sendRedirect("admin_login.jsp");
        return;
    }

    String addUser = request.getParameter("addusername");
    String addName = request.getParameter("addname");
    String addDept = request.getParameter("adddept");
    String message = "";

    if(addUser != null && addName != null && addDept != null &&
       !addUser.trim().isEmpty() && !addName.trim().isEmpty() && !addDept.trim().isEmpty()){
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection con = DriverManager.getConnection("jdbc:mysql://localhost:3306/attendance_db","root","laksh");

            // Check if username exists
            PreparedStatement psCheck = con.prepareStatement("SELECT username FROM faculty WHERE username=?");
            psCheck.setString(1, addUser);
            ResultSet rsCheck = psCheck.executeQuery();
            if(rsCheck.next()){
                message = "Username already exists!";
            } else {
                PreparedStatement psAdd = con.prepareStatement(
                    "INSERT INTO faculty(username,name,password,department) VALUES(?,?,?,?)"
                );
                psAdd.setString(1, addUser);
                psAdd.setString(2, addName);
                psAdd.setString(3, "faculty123"); // default password
                psAdd.setString(4, addDept);       // department
                psAdd.executeUpdate();
                psAdd.close();
                message = "Faculty added successfully! Default password: faculty123";
            }

            rsCheck.close();
            psCheck.close();
            con.close();
        } catch(Exception e){
            message = "Error: " + e.getMessage();
        }
    }
%>

<!DOCTYPE html>
<html>
<head>
    <title>Add Faculty - Thiagarajar College</title>
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;600&family=Roboto+Slab:wght@600&display=swap" rel="stylesheet"/>
    <style>
        * { margin:0; padding:0; box-sizing:border-box; }
        body { font-family:'Poppins', sans-serif; background:#f9f9f9; padding:100px 20px 60px 20px; }
        header {
            background:#1565c0; color:white; padding:20px 40px; display:flex; align-items:center; gap:15px; 
            position: fixed; top:0; left:0; width:100%; z-index:100; box-shadow:0 2px 8px rgba(0,0,0,0.2);
        }
        header img { height:60px; }
        header h1 { font-family:'Roboto Slab', serif; font-size:26px; }
        h2 { text-align:center; margin-bottom:20px; color:#1565c0; font-family:'Roboto Slab', serif; }
        form { text-align:center; margin-top:30px; }
        input[type=text], select { padding:10px; width:250px; margin:10px; border:1px solid #aaa; border-radius:5px; }
        input[type=submit] { padding:10px 20px; background:#1565c0; color:white; border:none; border-radius:5px; cursor:pointer; }
        input[type=submit]:hover { background:#0d47a1; }
        .message { text-align:center; margin-top:20px; font-weight:600; color:green; }
        a { display:block; text-align:center; margin-top:30px; text-decoration:none; color:#1565c0; font-weight:600; }
        footer {
            background:#1565c0; color:white; text-align:center; padding:15px; font-size:14px;
            position: fixed; bottom:0; width:100%; box-shadow:0 -2px 8px rgba(0,0,0,0.2);
        }
    </style>
</head>
<body>
<header>
    <img src="images/tc_logo.png" alt="Logo" onerror="this.src='https://via.placeholder.com/60'"/>
    <h1>Thiagarajar College - Add Faculty</h1>
</header><br>

<h2>Add New Faculty</h2>

<form method="get">
    <input type="text" name="addusername" placeholder="Username" required />
    <input type="text" name="addname" placeholder="Name" required />
    <select name="adddept" required>
        <option value="">Select Department</option>
        <option value="CS">CS</option>
        <option value="IT">IT</option>
        <option value="BCA">BCA</option>
    </select>
    <input type="submit" value="Add Faculty" />
</form>

<div class="message"><%= message %></div>

<a href="adfaculty.jsp">Back to Faculty List</a>

<footer>
    &copy; 2025 Department of Computer Science, Thiagarajar College. All rights reserved.
</footer>
</body>
</html>
