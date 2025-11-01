<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="servlet.InstructorCoursesServlet.CourseInfo"%>
<%@page import="java.util.List"%>
<%@page import="model.Users"%>
<%@page import="java.text.NumberFormat"%>
<%@page import="java.util.Locale"%>

<%
    Users user = (Users) session.getAttribute("account");
    if (user == null || !"Instructor".equalsIgnoreCase(user.getRole())) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }
    
    @SuppressWarnings("unchecked")
    List<CourseInfo> courses = (List<CourseInfo>) request.getAttribute("courses");
    Integer totalCourses = (Integer) request.getAttribute("totalCourses");
    Integer activeCourses = (Integer) request.getAttribute("activeCourses");
    Integer draftCourses = (Integer) request.getAttribute("draftCourses");
    Integer totalStudents = (Integer) request.getAttribute("totalStudents");
    
    if (courses == null) courses = new java.util.ArrayList<>();
    if (totalCourses == null) totalCourses = 0;
    if (activeCourses == null) activeCourses = 0;
    if (draftCourses == null) draftCourses = 0;
    if (totalStudents == null) totalStudents = 0;
    
    NumberFormat formatter = NumberFormat.getInstance(new Locale("vi", "VN"));
%>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Khóa Học Của Tôi - Instructor Dashboard</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }
        
        body {
            font-family: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
            background: linear-gradient(135deg, #f5f7fa 0%, #e8eaf0 100%);
            color: #2d3748;
            min-height: 100vh;
        }
        
        /* Layout Container */
        .dashboard-container {
            display: flex;
            min-height: 100vh;
        }
        
        /* Modern Sidebar */
        .sidebar {
            width: 280px;
            background: linear-gradient(180deg, #1a365d 0%, #2c5282 100%);
            color: white;
            position: fixed;
            height: 100vh;
            overflow-y: auto;
            z-index: 1000;
            box-shadow: 4px 0 24px rgba(0,0,0,0.12);
        }
        
        .sidebar::-webkit-scrollbar {
            width: 6px;
        }
        
        .sidebar::-webkit-scrollbar-track {
            background: rgba(255,255,255,0.05);
        }
        
        .sidebar::-webkit-scrollbar-thumb {
            background: rgba(255,255,255,0.2);
            border-radius: 3px;
        }
        
        .sidebar-header {
            padding: 28px 24px;
            border-bottom: 1px solid rgba(255,255,255,0.08);
        }
        
        .logo {
            font-size: 22px;
            font-weight: 700;
            display: flex;
            align-items: center;
            gap: 12px;
            color: white;
            text-decoration: none;
            transition: opacity 0.2s;
        }
        
        .logo i {
            font-size: 28px;
        }
        
        .logo:hover {
            opacity: 0.9;
        }
        
        .nav-menu {
            list-style: none;
            padding: 16px 12px;
        }
        
        .nav-item {
            margin-bottom: 4px;
        }
        
        .nav-link {
            display: flex;
            align-items: center;
            gap: 14px;
            padding: 14px 16px;
            color: rgba(255,255,255,0.75);
            text-decoration: none;
            border-radius: 10px;
            transition: all 0.2s ease;
            font-size: 15px;
            font-weight: 500;
        }
        
        .nav-link:hover {
            background: rgba(255,255,255,0.12);
            color: white;
            transform: translateX(4px);
        }
        
        .nav-link.active {
            background: rgba(255,255,255,0.18);
            color: white;
            box-shadow: 0 4px 12px rgba(0,0,0,0.1);
        }
        
        .nav-link i {
            width: 22px;
            font-size: 18px;
            text-align: center;
        }
        
        /* Main Content Area */
        .main-content {
            margin-left: 280px;
            flex: 1;
            padding: 40px;
            max-width: 1600px;
        }
        
        /* Page Header with Gradient */
        .page-header {
            margin-bottom: 36px;
            background: white;
            padding: 32px;
            border-radius: 16px;
            box-shadow: 0 2px 12px rgba(0,0,0,0.06);
        }
        
        .page-title {
            font-size: 32px;
            font-weight: 800;
            background: linear-gradient(135deg, #1a365d 0%, #2563eb 100%);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            margin-bottom: 8px;
        }
        
        .page-subtitle {
            color: #718096;
            font-size: 15px;
        }
        
        /* Modern Stats Cards */
        .stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(240px, 1fr));
            gap: 24px;
            margin-bottom: 32px;
        }
        
        .stat-card {
            background: white;
            padding: 28px;
            border-radius: 16px;
            box-shadow: 0 2px 12px rgba(0,0,0,0.06);
            display: flex;
            align-items: center;
            gap: 20px;
            transition: all 0.3s ease;
            border: 1px solid transparent;
        }
        
        .stat-card:hover {
            transform: translateY(-4px);
            box-shadow: 0 8px 24px rgba(0,0,0,0.12);
            border-color: #e2e8f0;
        }
        
        .stat-icon {
            width: 64px;
            height: 64px;
            border-radius: 14px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 28px;
            flex-shrink: 0;
        }
        
        .stat-icon.blue { 
            background: linear-gradient(135deg, #dbeafe 0%, #bfdbfe 100%);
            color: #2563eb; 
        }
        .stat-icon.green { 
            background: linear-gradient(135deg, #dcfce7 0%, #bbf7d0 100%);
            color: #16a34a; 
        }
        .stat-icon.orange { 
            background: linear-gradient(135deg, #ffedd5 0%, #fed7aa 100%);
            color: #ea580c; 
        }
        .stat-icon.purple { 
            background: linear-gradient(135deg, #f3e8ff 0%, #e9d5ff 100%);
            color: #9333ea; 
        }
        
        .stat-info h3 {
            font-size: 36px;
            font-weight: 800;
            margin-bottom: 6px;
            color: #1a202c;
        }
        
        .stat-info p {
            font-size: 14px;
            color: #718096;
            font-weight: 500;
        }
        
        /* Enhanced Action Bar */
        .action-bar {
            background: white;
            padding: 24px;
            border-radius: 16px;
            box-shadow: 0 2px 12px rgba(0,0,0,0.06);
            margin-bottom: 28px;
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 16px;
        }
        
        .search-box {
            flex: 1;
            min-width: 280px;
            max-width: 450px;
            position: relative;
        }
        
        .search-box input {
            width: 100%;
            padding: 13px 20px 13px 48px;
            border: 2px solid #e2e8f0;
            border-radius: 12px;
            font-size: 15px;
            transition: all 0.2s;
            background: #f8fafc;
        }
        
        .search-box input:focus {
            outline: none;
            border-color: #2563eb;
            background: white;
            box-shadow: 0 0 0 3px rgba(37, 99, 235, 0.1);
        }
        
        .search-box i {
            position: absolute;
            left: 18px;
            top: 50%;
            transform: translateY(-50%);
            color: #94a3b8;
            font-size: 16px;
        }
        
        .filter-group {
            display: flex;
            gap: 12px;
            flex-wrap: wrap;
        }
        
        .filter-btn {
            padding: 12px 18px;
            border: 2px solid #e2e8f0;
            background: white;
            border-radius: 12px;
            cursor: pointer;
            font-size: 14px;
            font-weight: 500;
            transition: all 0.2s;
            color: #475569;
        }
        
        .filter-btn:hover {
            border-color: #2563eb;
            color: #2563eb;
            background: #eff6ff;
        }
        
        .btn-primary {
            background: linear-gradient(135deg, #2563eb 0%, #1d4ed8 100%);
            color: white;
            border: none;
            padding: 13px 24px;
            border-radius: 12px;
            cursor: pointer;
            display: flex;
            align-items: center;
            gap: 10px;
            font-weight: 600;
            font-size: 15px;
            transition: all 0.2s;
            box-shadow: 0 4px 12px rgba(37, 99, 235, 0.3);
        }
        
        .btn-primary:hover {
            transform: translateY(-2px);
            box-shadow: 0 6px 20px rgba(37, 99, 235, 0.4);
        }
        
        /* Modern Table Styles */
        .table-responsive {
            overflow-x: auto;
            -webkit-overflow-scrolling: touch;
        }
        
        .modern-table {
            width: 100%;
            border-collapse: separate;
            border-spacing: 0;
        }
        
        .modern-table thead {
            background: #f8fafc;
            position: sticky;
            top: 0;
            z-index: 2;
        }
        
        .modern-table thead th {
            padding: 16px 12px;
            text-align: left;
            font-weight: 700;
            color: #1e293b;
            font-size: 14px;
            text-transform: uppercase;
            letter-spacing: 0.5px;
            border-bottom: 2px solid #e2e8f0;
        }
        
        .modern-table thead th:first-child {
            border-radius: 18px 0 0 0;
            padding-left: 24px;
        }
        
        .modern-table thead th:last-child {
            border-radius: 0 18px 0 0;
            padding-right: 24px;
        }
        
        .modern-table tbody tr {
            border-bottom: 1px solid #f1f5f9;
            transition: all 0.2s ease;
        }
        
        .modern-table tbody tr:hover {
            background: #f8fafc;
        }
        
        .modern-table tbody tr:last-child {
            border-bottom: none;
        }
        
        .modern-table tbody td {
            padding: 16px 12px;
            vertical-align: middle;
        }
        
        .modern-table tbody td:first-child {
            padding-left: 24px;
        }
        
        .modern-table tbody td:last-child {
            padding-right: 24px;
        }
        
        .course-thumbnail-img {
            width: 52px;
            height: 52px;
            object-fit: cover;
            border-radius: 12px;
            box-shadow: 0 2px 8px rgba(0,0,0,0.08);
        }
        
        .course-thumbnail-placeholder {
            width: 52px;
            height: 52px;
            border-radius: 12px;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
        }
        
        .course-status {
            padding: 6px 16px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 0.5px;
            display: inline-block;
            min-width: 80px;
            text-align: center;
        }
        
        .status-active {
            background: linear-gradient(135deg, #dcfce7 0%, #bbf7d0 100%);
            color: #15803d;
        }
        
        .status-draft {
            background: linear-gradient(135deg, #ffedd5 0%, #fed7aa 100%);
            color: #c2410c;
        }
        
        .status-inactive {
            background: linear-gradient(135deg, #fee2e2 0%, #fecaca 100%);
            color: #b91c1c;
        }
        
        .course-title {
            font-size: 18px;
            font-weight: 700;
            margin-bottom: 14px;
            color: #1e293b;
            line-height: 1.4;
            display: -webkit-box;
            -webkit-line-clamp: 2;
            -webkit-box-orient: vertical;
            overflow: hidden;
            min-height: 50px;
        }
        
        .course-meta {
            display: flex;
            gap: 18px;
            margin-bottom: 18px;
            font-size: 14px;
            color: #64748b;
        }
        
        .course-meta-item {
            display: flex;
            align-items: center;
            gap: 6px;
        }
        
        .course-meta-item i {
            color: #94a3b8;
        }
        
        .course-footer {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding-top: 18px;
            border-top: 2px solid #f1f5f9;
        }
        
        .course-price {
            font-size: 22px;
            font-weight: 800;
            background: linear-gradient(135deg, #2563eb 0%, #7c3aed 100%);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
        }
        
        .course-actions {
            display: flex;
            gap: 8px;
        }
        
        .btn-icon {
            width: 38px;
            height: 38px;
            border-radius: 10px;
            border: 2px solid #e2e8f0;
            background: white;
            display: flex;
            align-items: center;
            justify-content: center;
            cursor: pointer;
            transition: all 0.2s;
            color: #64748b;
        }
        
        .btn-icon:hover {
            border-color: #2563eb;
            color: #2563eb;
            background: #eff6ff;
            transform: scale(1.08);
        }
        
        /* Modern Empty State */
        .empty-state {
            text-align: center;
            padding: 80px 32px;
            background: white;
            border-radius: 18px;
            box-shadow: 0 2px 12px rgba(0,0,0,0.06);
        }
        
        .empty-state i {
            font-size: 80px;
            color: #cbd5e1;
            margin-bottom: 24px;
        }
        
        .empty-state h3 {
            font-size: 24px;
            margin-bottom: 12px;
            color: #1e293b;
            font-weight: 700;
        }
        
        .empty-state p {
            color: #64748b;
            margin-bottom: 32px;
            font-size: 15px;
        }
        
        /* Enhanced Responsive Design */
        @media (max-width: 1200px) {
            .courses-grid {
                grid-template-columns: repeat(auto-fill, minmax(280px, 1fr));
            }
        }
        
        @media (max-width: 968px) {
            .sidebar {
                transform: translateX(-100%);
                transition: transform 0.3s ease;
            }
            
            .sidebar.mobile-open {
                transform: translateX(0);
            }
            
            .main-content {
                margin-left: 0;
                padding: 24px;
            }
            
            .stats-grid {
                grid-template-columns: repeat(auto-fit, minmax(160px, 1fr));
                gap: 16px;
            }
            
            .stat-card {
                padding: 20px;
            }
            
            .stat-icon {
                width: 52px;
                height: 52px;
                font-size: 24px;
            }
            
            .stat-info h3 {
                font-size: 28px;
            }
        }
        
        @media (max-width: 640px) {
            .main-content {
                padding: 16px;
            }
            
            .page-header {
                padding: 24px;
            }
            
            .page-title {
                font-size: 26px;
            }
            
            .action-bar {
                flex-direction: column;
                align-items: stretch;
            }
            
            .search-box {
                max-width: 100%;
            }
            
            .filter-group {
                width: 100%;
            }
            
            .filter-btn {
                flex: 1;
            }
            
            .stats-grid {
                grid-template-columns: 1fr;
            }
            
            /* Mobile Table Optimization */
            .table-responsive {
                border-radius: 12px;
            }
            
            .modern-table {
                font-size: 13px;
            }
            
            .modern-table thead th {
                padding: 12px 8px;
                font-size: 11px;
            }
            
            .modern-table tbody td {
                padding: 12px 8px;
            }
            
            .modern-table thead th:first-child,
            .modern-table tbody td:first-child {
                padding-left: 16px;
            }
            
            .modern-table thead th:last-child,
            .modern-table tbody td:last-child {
                padding-right: 16px;
            }
            
            .course-thumbnail-img,
            .course-thumbnail-placeholder {
                width: 40px;
                height: 40px;
            }
        }
    </style>
</head>
<body>
    <div class="dashboard-container">
        <!-- Sidebar -->
        <aside class="sidebar">
            <div class="sidebar-header">
                <a href="<%= request.getContextPath() %>/" class="logo">
                    <i class="fas fa-graduation-cap"></i>
                    <span>FlyUp Instructor</span>
                </a>
            </div>
            
            <nav>
                <ul class="nav-menu">
                    <li class="nav-item">
                        <a href="<%= request.getContextPath() %>/instructor_dashboard.jsp" class="nav-link">
                            <i class="fas fa-home"></i>
                            <span class="nav-text">Tổng quan</span>
                        </a>
                    </li>
                    <li class="nav-item">
                        <a href="<%= request.getContextPath() %>/instructor-courses" class="nav-link active">
                            <i class="fas fa-book"></i>
                            <span class="nav-text">Tạo Khóa Học Mới</span>
                        </a>
                    </li>
                    <li class="nav-item">
                        <a href="#students" class="nav-link">
                            <i class="fas fa-users"></i>
                            <span class="nav-text">Học viên</span>
                        </a>
                    </li>
                    <li class="nav-item">
                        <a href="#assignments" class="nav-link">
                            <i class="fas fa-tasks"></i>
                            <span class="nav-text">Bài tập</span>
                        </a>
                    </li>
                    <li class="nav-item">
                        <a href="#discussions" class="nav-link">
                            <i class="fas fa-comments"></i>
                            <span class="nav-text">Thảo luận</span>
                        </a>
                    </li>
                    <li class="nav-item">
                        <a href="#analytics" class="nav-link">
                            <i class="fas fa-chart-line"></i>
                            <span class="nav-text">Phân tích</span>
                        </a>
                    </li>
                    <li class="nav-item">
                        <a href="#resources" class="nav-link">
                            <i class="fas fa-folder"></i>
                            <span class="nav-text">Tài liệu</span>
                        </a>
                    </li>
                    <li class="nav-item">
                        <a href="#calendar" class="nav-link">
                            <i class="fas fa-calendar"></i>
                            <span class="nav-text">Lịch học</span>
                        </a>
                    </li>
                    <li class="nav-item">
                        <a href="#settings" class="nav-link">
                            <i class="fas fa-cog"></i>
                            <span class="nav-text">Cài đặt</span>
                        </a>
                    </li>
                </ul>
            </nav>
        </aside>
        
        <!-- Main Content -->
        <main class="main-content">
            <!-- Page Header -->
            <div class="page-header">
                <h1 class="page-title">Khóa Học Của Tôi</h1>
                <p class="page-subtitle">Quản lý và theo dõi tất cả các khóa học bạn đang giảng dạy</p>
            </div>
            
            <!-- Stats Cards -->
            <div class="stats-grid">
                <div class="stat-card">
                    <div class="stat-icon blue">
                        <i class="fas fa-book"></i>
                    </div>
                    <div class="stat-info">
                        <h3><%= totalCourses %></h3>
                        <p>Tổng khóa học</p>
                    </div>
                </div>
                
                <div class="stat-card">
                    <div class="stat-icon green">
                        <i class="fas fa-check-circle"></i>
                    </div>
                    <div class="stat-info">
                        <h3><%= activeCourses %></h3>
                        <p>Đang hoạt động</p>
                    </div>
                </div>
                
                <div class="stat-card">
                    <div class="stat-icon orange">
                        <i class="fas fa-edit"></i>
                    </div>
                    <div class="stat-info">
                        <h3><%= draftCourses %></h3>
                        <p>Bản nháp</p>
                    </div>
                </div>
                
                <div class="stat-card">
                    <div class="stat-icon purple">
                        <i class="fas fa-users"></i>
                    </div>
                    <div class="stat-info">
                        <h3><%= formatter.format(totalStudents) %></h3>
                        <p>Tổng học viên</p>
                    </div>
                </div>
            </div>
            
            <!-- Action Bar -->
            <div class="action-bar">
                <div class="search-box">
                    <i class="fas fa-search"></i>
                    <input type="text" placeholder="Tìm kiếm khóa học..." id="searchInput">
                </div>
                
                <div class="filter-group">
                    <select class="filter-btn" id="statusFilter">
                        <option value="all">Tất cả trạng thái</option>
                        <option value="Active">Đang hoạt động</option>
                        <option value="Draft">Bản nháp</option>
                        <option value="Inactive">Không hoạt động</option>
                    </select>
                    
                    <select class="filter-btn" id="sortFilter">
                        <option value="newest">Mới nhất</option>
                        <option value="oldest">Cũ nhất</option>
                        <option value="popular">Phổ biến nhất</option>
                        <option value="rating">Đánh giá cao</option>
                    </select>
                </div>
                
                <button class="btn-primary" onclick="window.location.href='<%= request.getContextPath() %>/create-course'">
                    <i class="fas fa-plus"></i>
                    <span>Tạo khóa học mới</span>
                </button>
            </div>
            
            <!-- Courses Grid -->
                        <% if (courses.isEmpty()) { %>
                                <div class="empty-state">
                                        <i class="fas fa-book-open"></i>
                                        <h3>Chưa có khóa học nào</h3>
                                        <p>Bắt đầu tạo khóa học đầu tiên của bạn để chia sẻ kiến thức với học viên</p>
                                        <button class="btn-primary" onclick="window.location.href='<%= request.getContextPath() %>/create-course'">
                                                <i class="fas fa-plus"></i>
                                                <span>Tạo khóa học đầu tiên</span>
                                        </button>
                                </div>
                        <% } else { %>
                                <div class="table-responsive" style="background:white; border-radius:18px; box-shadow:0 2px 12px rgba(0,0,0,0.06); padding:0; margin-bottom:32px;">
                                    <table class="modern-table" style="width:100%; border-collapse:separate; border-spacing:0;">
                                        <thead style="background:#f8fafc; position:sticky; top:0; z-index:2;">
                                            <tr style="height:56px;">
                                                <th style="padding:16px 8px; text-align:left; font-weight:700; color:#1e293b;">Title</th>
                                                <th style="padding:16px 8px; text-align:left; font-weight:700; color:#1e293b;">Thumbnail</th>
                                                <th style="padding:16px 8px; text-align:left; font-weight:700; color:#1e293b;">Status</th>
                                                <th style="padding:16px 8px; text-align:right; font-weight:700; color:#1e293b;">Price</th>
                                                <th style="padding:16px 8px; text-align:left; font-weight:700; color:#1e293b;">Level</th>
                                                <th style="padding:16px 8px; text-align:center; font-weight:700; color:#1e293b;">Rating</th>
                                                <th style="padding:16px 8px; text-align:center; font-weight:700; color:#1e293b;">Learners</th>
                                                <th style="padding:16px 8px; text-align:left; font-weight:700; color:#1e293b;">Category</th>
                                                <th style="padding:16px 8px; text-align:left; font-weight:700; color:#1e293b;">Created</th>
                                            </tr>
                                        </thead>
                                        <tbody>
                                            <% for (CourseInfo course : courses) { 
                                                    String statusClass = "status-draft";
                                                    String statusText = "Draft";
                                                    String status = course.status != null ? course.status : "Draft";
                                                    if ("Active".equalsIgnoreCase(status) || "Ongoing".equalsIgnoreCase(status)) {
                                                            statusClass = "status-active";
                                                            statusText = "Ongoing";
                                                    } else if ("Inactive".equalsIgnoreCase(status)) {
                                                            statusClass = "status-inactive";
                                                            statusText = "Inactive";
                                                    }
                                                    String createdTime = course.createdTime != null ? course.createdTime.toString().replace("T", " ").substring(0,19) : "-";
                                            %>
                                            <tr style="border-bottom:1px solid #f1f5f9;">
                                                <td style="padding:14px 8px; font-weight:600; color:#2563eb;">
                                                    <a href="<%= request.getContextPath() %>/course-detail?id=<%= course.id %>" style="color:#2563eb; text-decoration:none;"> <%= course.title %> </a>
                                                </td>
                                                <td style="padding:14px 8px;">
                                                    <% if (course.thumbUrl != null && !course.thumbUrl.isEmpty()) { %>
                                                        <img src="<%= course.thumbUrl %>" alt="thumb" style="width:48px; height:48px; object-fit:cover; border-radius:12px; box-shadow:0 2px 8px rgba(0,0,0,0.08);">
                                                    <% } else { %>
                                                        <div style="width:48px; height:48px; border-radius:12px; background:linear-gradient(135deg,#667eea,#764ba2);"></div>
                                                    <% } %>
                                                </td>
                                                <td style="padding:14px 8px;">
                                                    <span class="course-status <%= statusClass %>" style="padding:6px 16px; border-radius:20px; font-size:13px; font-weight:700; background:#e8f5e9; color:#16a34a; display:inline-block; min-width:80px; text-align:center;">
                                                        <%= statusText %>
                                                    </span>
                                                </td>
                                                <td style="padding:14px 8px; text-align:right; font-weight:700; color:#1e293b;">
                                                    <%= formatter.format(course.price) %> đ
                                                </td>
                                                <td style="padding:14px 8px; color:#475569;">
                                                    <%= course.level != null ? course.level : "-" %>
                                                </td>
                                                <td style="padding:14px 8px; text-align:center;">
                                                    <span style="color:#f59e42; font-weight:700;">
                                                        <i class="fas fa-star"></i> <%= String.format("%.2f", course.rating) %>
                                                    </span>
                                                </td>
                                                <td style="padding:14px 8px; text-align:center; color:#2563eb; font-weight:600;">
                                                    <%= course.learnerCount %>
                                                </td>
                                                <td style="padding:14px 8px; color:#475569;">
                                                    <%= course.category != null ? course.category : "-" %>
                                                </td>
                                                <td style="padding:14px 8px; color:#64748b; font-size:13px;">
                                                    <%= createdTime %>
                                                </td>
                                            </tr>
                                            <% } %>
                                        </tbody>
                                    </table>
                                </div>
                        <% } %>
        </main>
    </div>
    
    <script>
        // Debounce utility function
        function debounce(func, wait) {
            let timeout;
            return function executedFunction(...args) {
                clearTimeout(timeout);
                timeout = setTimeout(() => func(...args), wait);
            };
        }
        
        // Search with debounce for better performance
        document.getElementById('searchInput').addEventListener('input', debounce(function() {
            filterCourses();
        }, 300));
        
        // Filter event listeners
        document.getElementById('statusFilter').addEventListener('change', filterCourses);
        document.getElementById('sortFilter').addEventListener('change', sortCourses);
        
        // Optimized filter function
        function filterCourses() {
            const searchTerm = document.getElementById('searchInput').value.toLowerCase();
            const statusFilter = document.getElementById('statusFilter').value;
            const cards = document.querySelectorAll('.course-card');
            
            requestAnimationFrame(() => {
                cards.forEach(card => {
                    const title = card.getAttribute('data-title') || '';
                    const status = card.getAttribute('data-status') || '';
                    
                    const matchesSearch = !searchTerm || title.includes(searchTerm);
                    const matchesStatus = statusFilter === 'all' || 
                                        status === statusFilter || 
                                        (statusFilter === 'Active' && status === 'Ongoing');
                    
                    card.style.display = (matchesSearch && matchesStatus) ? 'block' : 'none';
                });
            });
        }
        
        function sortCourses() {
            const sortValue = document.getElementById('sortFilter').value;
            console.log('Sorting by:', sortValue);
            // TODO: Implement sorting logic
        }
        
        function editCourse(courseId) {
            window.location.href = '<%= request.getContextPath() %>/edit-course?id=' + courseId;
        }
        
        function viewCourse(courseId) {
            window.location.href = '<%= request.getContextPath() %>/course-detail?id=' + courseId;
        }
        
        function viewStats(courseId) {
            window.location.href = '<%= request.getContextPath() %>/course-analytics?id=' + courseId;
        }
    </script>
</body>
</html>
