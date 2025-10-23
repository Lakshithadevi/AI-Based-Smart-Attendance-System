<%-- 
    Document   : student_attendance
    Created on : 01-Sep-2025, 1:14:43 pm
    Author     : laksh
--%>
<%@ page import="java.sql.*, java.time.*, java.time.format.DateTimeFormatter" %>
<%@ page session="true" %>
<%
    // Ensure student is logged in
    String studentRoll = (String) session.getAttribute("studentUser");
    if(studentRoll == null){
        response.sendRedirect("stud_login.jsp");
        return;
    }

    String studentName = studentRoll;
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        Connection con = DriverManager.getConnection(
            "jdbc:mysql://localhost:3306/attendance_db","root","laksh"
        );
        PreparedStatement ps = con.prepareStatement(
            "SELECT student_name FROM student_faces WHERE student_id=?"
        );
        ps.setString(1, studentRoll);
        ResultSet rs = ps.executeQuery();
        if(rs.next()){
            studentName = rs.getString("student_name");
        }
        rs.close(); ps.close(); con.close();
    } catch(Exception e){}

    // Generate months list from Aug 2025 to current
    LocalDate startMonth = LocalDate.of(2025, 8, 1);
    LocalDate now = LocalDate.now();
    java.util.List<String> monthsList = new java.util.ArrayList<>();
    for(LocalDate m = startMonth; !m.isAfter(now); m = m.plusMonths(1)){
        monthsList.add(m.format(DateTimeFormatter.ofPattern("yyyy-MM")));
    }

    String selectedMonth = request.getParameter("month");
    if(selectedMonth == null || selectedMonth.isEmpty()){
        selectedMonth = monthsList.get(monthsList.size() - 1); // default current month
    }

    LocalDate monthStart = LocalDate.parse(selectedMonth + "-01");
    LocalDate monthEnd = monthStart.withDayOfMonth(monthStart.lengthOfMonth());
%>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>My Attendance - Thiagarajar College</title>
<link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;600&family=Roboto+Slab:wght@600&display=swap" rel="stylesheet">
<script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
<style>
    body { font-family: 'Poppins', sans-serif; background:#f9f9f9; margin:0; padding:0 0 80px 0; }
    header { background:#1565c0; color:#fff; padding:20px 40px; display:flex; align-items:center; gap:15px; }
    header img { height:60px; }
    header h1 { font-family:'Roboto Slab', serif; font-size:28px; }
    h2 { text-align:center; color:#1565c0; margin:20px 0; font-family:'Roboto Slab', serif; }

    table { border-collapse:collapse; width:80%; margin:20px auto; background:#fff; box-shadow:0 2px 10px rgba(0,0,0,0.1); }
    th, td { padding:12px; border:1px solid #ddd; text-align:center; }
    th { background:#1565c0; color:#fff; }
    tr.present { background:#e8f5e9; }   /* Green */
    tr.absent { background:#ffebee; }    /* Red */
    tr.future { background:#eeeeee; }    /* Grey */

    footer { background:#1565c0; color:#fff; text-align:center; padding:15px; position:fixed; bottom:0; width:100%; }

    .chart-container { width: 350px; max-width: 90%; height: 350px; margin: 30px auto; position: relative; }
    .chart-center-text { position: absolute; top: 50%; left: 50%; transform: translate(-50%, -50%); font-size: 28px; font-weight: bold; color: #1565c0; font-family: 'Roboto Slab', serif; }

    /* Month dropdown styling */
    .month-selection { text-align:center; margin:20px 0; }
    .month-selection select {
        padding:8px 12px;
        border-radius:8px;
        border:1px solid #1565c0;
        font-size:16px;
        font-family:'Poppins', sans-serif;
        color:#1565c0;
        background:#fff;
        cursor:pointer;
        transition:0.3s;
    }
    .month-selection select:focus { border-color:#0d47a1; outline:none; }
    .month-selection input[type="submit"] {
        padding:8px 16px;
        border-radius:8px;
        border:none;
        background:#1565c0;
        color:#fff;
        font-weight:bold;
        cursor:pointer;
        transition:0.3s;
        margin-left:10px;
    }
    .month-selection input[type="submit"]:hover { background:#0d47a1; }
</style>
</head>
<body>

<header>
    <img src="images/tc_logo.png" alt="Logo" onerror="this.src='https://via.placeholder.com/60'"/>
    <h1>Thiagarajar College - Student Attendance</h1>
</header><br>

<h2>Welcome, <%= studentName %>! Your Attendance</h2>

<!-- Month Selection -->
<div class="month-selection">
    <form method="get">
        <label for="month">Select Month:</label>
        <select name="month" id="month">
            <%
                for(String m : monthsList){
                    String selected = m.equals(selectedMonth) ? "selected" : "";
                    String displayMonth = LocalDate.parse(m + "-01").format(DateTimeFormatter.ofPattern("MMMM yyyy"));
            %>
            <option value="<%= m %>" <%= selected %> ><%= displayMonth %></option>
            <%
                }
            %>
        </select>
        <input type="submit" value="View"/>
    </form>
</div>

<%
int rowNo = 1, presentDays = 0, absentDays = 0;
try {
    Class.forName("com.mysql.cj.jdbc.Driver");
    Connection con = DriverManager.getConnection("jdbc:mysql://localhost:3306/attendance_db","root","laksh");

    PreparedStatement ps = con.prepareStatement(
        "SELECT attendance_date, status FROM attendance WHERE student_id=? AND attendance_date BETWEEN ? AND ?"
    );
    ps.setString(1, studentRoll);
    ps.setDate(2, java.sql.Date.valueOf(monthStart));
    ps.setDate(3, java.sql.Date.valueOf(monthEnd));

    ResultSet rs = ps.executeQuery();
    java.util.Map<String,String> attMap = new java.util.HashMap<>();
    while(rs.next()){
        attMap.put(rs.getDate("attendance_date").toString(), rs.getString("status"));
    }
    rs.close(); ps.close(); con.close();
%>

<table>
<tr>
    <th>#</th>
    <th>Date</th>
    <th>Status</th>
</tr>
<%
    for(LocalDate d = monthStart; !d.isAfter(monthEnd); d = d.plusDays(1)){
        DayOfWeek dow = d.getDayOfWeek();
        if(dow == DayOfWeek.SATURDAY || dow == DayOfWeek.SUNDAY) continue;

        String dateStr = d.format(DateTimeFormatter.ofPattern("yyyy-MM-dd"));
        String status = attMap.getOrDefault(dateStr,"Absent");

        if("Present".equalsIgnoreCase(status)) presentDays++;
        else absentDays++;
%>
<tr class="<%= "Present".equalsIgnoreCase(status) ? "present" : "absent" %>">
    <td><%= rowNo++ %></td>
    <td><%= dateStr %></td>
    <td><%= status %></td>
</tr>
<%
    }
} catch(Exception e){
%>
<tr><td colspan="3" style="text-align:center; color:red;">Error: <%= e.getMessage() %></td></tr>
<%
}
%>
</table>

<!-- Doughnut Chart -->
<div class="chart-container">
    <canvas id="attendanceChart"></canvas>
    <div class="chart-center-text"><%= (presentDays+absentDays) > 0 ? String.format("%.1f", ((double)presentDays/(presentDays+absentDays)*100)) : "0.0" %>%</div>
</div>

<script>
const ctx = document.getElementById('attendanceChart').getContext('2d');
new Chart(ctx, {
    type: 'doughnut',
    data: {
        labels: ['Present', 'Absent'],
        datasets: [{
            data: [<%= presentDays %>, <%= absentDays %>],
            backgroundColor: ['#2e7d32','#c62828'],
            hoverOffset: 10
        }]
    },
    options: {
        responsive: true,
        cutout: '70%',
        plugins: { legend: { position:'bottom' } }
    }
});
</script>
<br>
<div class="des" style="text-align:center; margin-bottom:15px;">
    <a href="stud_dashboard.jsp" style="text-decoration:none; color:#1565c0; font-weight:600; font-family:'Poppins',sans-serif;">Back to Student-Dashboard</a>
</div>

<footer>
    &copy; 2025 Department of Computer Science, Thiagarajar College. All rights reserved.
</footer>

</body>
</html>

