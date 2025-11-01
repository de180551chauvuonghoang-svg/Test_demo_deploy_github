<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="model.Users"%>
<%@page import="model.Instructors"%>
<%@page import="jakarta.persistence.*"%>
<%
    Users user = (Users) session.getAttribute("account");
    if (user == null) {
        out.println("<h2>Please login first</h2>");
        return;
    }
%>
<!DOCTYPE html>
<html>
<head>
    <title>Test Instructor Data</title>
    <style>
        body { font-family: monospace; padding: 20px; background: #f5f5f5; }
        .box { background: white; padding: 20px; margin: 10px 0; border-radius: 8px; box-shadow: 0 2px 4px rgba(0,0,0,0.1); }
        .success { background: #d4edda; color: #155724; border-left: 4px solid #28a745; }
        .error { background: #f8d7da; color: #721c24; border-left: 4px solid #dc3545; }
        .info { background: #d1ecf1; color: #0c5460; border-left: 4px solid #17a2b8; }
        h2 { color: #333; margin-top: 0; }
        pre { background: #f8f9fa; padding: 10px; border-radius: 4px; overflow-x: auto; }
        button { background: #007bff; color: white; border: none; padding: 10px 20px; border-radius: 4px; cursor: pointer; font-size: 14px; }
        button:hover { background: #0056b3; }
    </style>
</head>
<body>
    <h1>🔍 Test Instructor Database</h1>
    
    <div class="box info">
        <h2>Current User Info</h2>
        <strong>User ID:</strong> <%= user.getId() %><br>
        <strong>Username:</strong> <%= user.getUserName() %><br>
        <strong>Role:</strong> <%= user.getRole() %>
    </div>
    
    <%
    EntityManagerFactory emf = null;
    EntityManager em = null;
    
    try {
        emf = Persistence.createEntityManagerFactory("Adaptive_ElearningPU");
        em = emf.createEntityManager();
        
        out.println("<div class='box success'>");
        out.println("<h2>✅ EntityManager Created Successfully</h2>");
        out.println("</div>");
        
        // Test 1: Find instructor
        out.println("<div class='box'>");
        out.println("<h2>Test 1: Find Instructor by ID</h2>");
        Instructors instructor = em.find(Instructors.class, user.getId());
        if (instructor != null) {
            out.println("<div class='success'>✅ Instructor FOUND!</div>");
            out.println("<pre>");
            out.println("ID: " + instructor.getId());
            out.println("Intro: " + instructor.getIntro());
            out.println("Experience: " + instructor.getExperience());
            out.println("Balance: " + instructor.getBalance());
            out.println("Course Count: " + instructor.getCourseCount());
            out.println("Creation Time: " + instructor.getCreationTime());
            out.println("Creator ID: " + (instructor.getCreatorId() != null ? instructor.getCreatorId().getId() : "NULL"));
            out.println("</pre>");
        } else {
            out.println("<div class='error'>❌ Instructor NOT FOUND</div>");
            out.println("<p>This is the problem! Instructor with ID " + user.getId() + " does not exist in database.</p>");
        }
        out.println("</div>");
        
        // Test 2: Query all instructors
        out.println("<div class='box'>");
        out.println("<h2>Test 2: All Instructors in Database</h2>");
        Query query = em.createQuery("SELECT i FROM Instructors i");
        java.util.List<Instructors> allInstructors = query.getResultList();
        out.println("<p>Total instructors: <strong>" + allInstructors.size() + "</strong></p>");
        
        if (!allInstructors.isEmpty()) {
            out.println("<pre>");
            for (Instructors inst : allInstructors) {
                out.println("- ID: " + inst.getId() + " | Creator: " + (inst.getCreatorId() != null ? inst.getCreatorId().getUserName() : "NULL"));
            }
            out.println("</pre>");
        }
        out.println("</div>");
        
        // Test 3: Check if user exists in Users table
        out.println("<div class='box'>");
        out.println("<h2>Test 3: User Exists Check</h2>");
        Users foundUser = em.find(Users.class, user.getId());
        if (foundUser != null) {
            out.println("<div class='success'>✅ User found in database</div>");
            out.println("<pre>");
            out.println("ID: " + foundUser.getId());
            out.println("Username: " + foundUser.getUserName());
            out.println("Role: " + foundUser.getRole());
            out.println("</pre>");
        } else {
            out.println("<div class='error'>❌ User not found</div>");
        }
        out.println("</div>");
        
    } catch (Exception e) {
        out.println("<div class='box error'>");
        out.println("<h2>❌ Error Occurred</h2>");
        out.println("<pre>");
        e.printStackTrace(new java.io.PrintWriter(out));
        out.println("</pre>");
        out.println("</div>");
    } finally {
        if (em != null && em.isOpen()) {
            em.close();
        }
        if (emf != null && emf.isOpen()) {
            emf.close();
        }
    }
    %>
    
    <div class="box">
        <h2>🔗 Quick Links</h2>
        <a href="<%= request.getContextPath() %>/instructor-courses"><button>← Back to Manage Courses</button></a>
        <a href="<%= request.getContextPath() %>/create-course"><button>Create New Course</button></a>
    </div>
    
    <script>
        // Auto refresh every 5 seconds
        setTimeout(function() {
            location.reload();
        }, 10000);
    </script>
</body>
</html>
