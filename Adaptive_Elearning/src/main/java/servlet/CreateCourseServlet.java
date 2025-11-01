package servlet;

import controller.CategoriesJpaController;
import controller.CoursesJpaController;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import model.Categories;
import model.Courses;
import model.Instructors;
import model.Users;

import java.io.IOException;
import java.util.Date;
import java.util.List;
import java.util.UUID;
import jakarta.persistence.EntityManager;
import jakarta.persistence.EntityManagerFactory;
import jakarta.persistence.Persistence;
import jakarta.persistence.Query;

@WebServlet(urlPatterns = {"/create-course"})
public class CreateCourseServlet extends HttpServlet {
    
    private EntityManagerFactory emf;
    private CoursesJpaController coursesController;
    private CategoriesJpaController categoriesController;
    
    @Override
    public void init() throws ServletException {
        try {
            emf = Persistence.createEntityManagerFactory("Adaptive_ElearningPU");
            coursesController = new CoursesJpaController(emf);
            categoriesController = new CategoriesJpaController(emf);
        } catch (Exception e) {
            throw new ServletException("Failed to initialize EntityManagerFactory", e);
        }
    }
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("account") == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }
        
        Users user = (Users) session.getAttribute("account");
        if (!"Instructor".equalsIgnoreCase(user.getRole())) {
            response.sendRedirect(request.getContextPath() + "/access-denied.jsp");
            return;
        }
        
        try {
            // Load categories for dropdown
            List<Categories> categories = categoriesController.findCategoriesEntities();
            request.setAttribute("categories", categories);
            
            // Forward to create course JSP
            request.getRequestDispatcher("/create_course.jsp").forward(request, response);
            
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("errorMsg", "Failed to load form data: " + e.getMessage());
            request.getRequestDispatcher("/create_course.jsp").forward(request, response);
        }
    }
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");
        
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("account") == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }
        
        Users user = (Users) session.getAttribute("account");
        if (!"Instructor".equalsIgnoreCase(user.getRole())) {
            response.sendRedirect(request.getContextPath() + "/access-denied.jsp");
            return;
        }
        
        try {
            // Get form parameters
            String title = request.getParameter("title");
            String intro = request.getParameter("intro");
            String description = request.getParameter("description");
            String priceStr = request.getParameter("price"); // Fixed: was "priceValue"
            String level = request.getParameter("level");
            String outcomes = request.getParameter("outcomes");
            String requirements = request.getParameter("requirements");
            String categoryId = request.getParameter("categoryId");
            
            // Debug log parameters
            System.out.println("=== FORM PARAMETERS ===");
            System.out.println("Title: " + title);
            System.out.println("Intro: " + (intro != null ? intro.substring(0, Math.min(50, intro.length())) : "null"));
            System.out.println("Price String: " + priceStr);
            System.out.println("Level: " + level);
            System.out.println("CategoryId: " + categoryId);
            System.out.println("======================");
            
            // Validate inputs
            if (title == null || title.trim().isEmpty() ||
                intro == null || intro.trim().isEmpty() ||
                description == null || description.trim().isEmpty() ||
                priceStr == null || priceStr.trim().isEmpty() ||
                level == null || level.trim().isEmpty() ||
                outcomes == null || outcomes.trim().isEmpty() ||
                requirements == null || requirements.trim().isEmpty() ||
                categoryId == null || categoryId.trim().isEmpty()) {
                
                request.setAttribute("errorMsg", "All fields are required!");
                doGet(request, response);
                return;
            }
            
            // Parse price - remove comma separators first
            double price = 0;
            try {
                // Remove all commas and dots used as thousand separators
                String cleanPriceStr = priceStr.replaceAll("[,.]", "");
                price = Double.parseDouble(cleanPriceStr);
                System.out.println("Parsed price: " + price + " from string: " + priceStr);
            } catch (NumberFormatException e) {
                System.err.println("Failed to parse price: " + priceStr);
                request.setAttribute("errorMsg", "Invalid price format: " + priceStr);
                doGet(request, response);
                return;
            }
            
            // Get thumbnail URL from form
            String thumbUrl = request.getParameter("thumbnailUrl");
            
            // Validate thumbnail URL
            if (thumbUrl == null || thumbUrl.trim().isEmpty()) {
                request.setAttribute("errorMsg", "Thumbnail URL is required!");
                doGet(request, response);
                return;
            }
            
            // Validate URL format
            if (!thumbUrl.startsWith("http://") && !thumbUrl.startsWith("https://")) {
                request.setAttribute("errorMsg", "Thumbnail URL must start with http:// or https://");
                doGet(request, response);
                return;
            }
            
            System.out.println("Thumbnail URL: " + thumbUrl);
            
            // Load category entity
            Categories category = categoriesController.findCategories(categoryId);
            if (category == null) {
                request.setAttribute("errorMsg", "Invalid category selected!");
                doGet(request, response);
                return;
            }
            
            // Find or create instructor entity
            // Since instructor records should already exist from user registration,
            // we just need to load the existing instructor
            Instructors instructor = null;
            
            // Load instructor - should already exist for instructor role users
            EntityManager emInstructor = emf.createEntityManager();
            try {
                System.out.println("Loading instructor with ID: " + user.getId());
                instructor = emInstructor.find(Instructors.class, user.getId());
                
                if (instructor == null) {
                    System.out.println("Instructor not found in database, creating new record...");
                    
                    // Check if instructor with this CreatorId already exists (unique constraint)
                    try {
                        Query checkQuery = emInstructor.createQuery(
                            "SELECT i FROM Instructors i WHERE i.creatorId.id = :userId");
                        checkQuery.setParameter("userId", user.getId());
                        java.util.List<?> existingInstructors = checkQuery.getResultList();
                        
                        if (!existingInstructors.isEmpty()) {
                            Instructors existing = (Instructors) existingInstructors.get(0);
                            System.out.println("Found instructor by CreatorId: " + existing.getId());
                            instructor = existing;
                        }
                    } catch (Exception e) {
                        System.err.println("Error checking existing instructor: " + e.getMessage());
                    }
                    
                    // If still not found, create new
                    if (instructor == null) {
                        Instructors newInstructor = new Instructors();
                        newInstructor.setId(user.getId());
                        newInstructor.setIntro("");
                        newInstructor.setExperience("");
                        newInstructor.setCreationTime(new Date());
                        newInstructor.setLastModificationTime(new Date());
                        newInstructor.setBalance(0L);
                        newInstructor.setCourseCount((short) 0);
                        newInstructor.setCreatorId(user);
                        
                        emInstructor.getTransaction().begin();
                        try {
                            emInstructor.persist(newInstructor);
                            emInstructor.getTransaction().commit();
                            instructor = newInstructor;
                            System.out.println("New instructor created successfully with ID: " + instructor.getId());
                        } catch (Exception ex) {
                            if (emInstructor.getTransaction().isActive()) {
                                emInstructor.getTransaction().rollback();
                            }
                            System.err.println("Failed to create instructor: " + ex.getMessage());
                            
                            // If failed due to duplicate, try to find it again
                            emInstructor.clear();
                            instructor = emInstructor.find(Instructors.class, user.getId());
                            
                            if (instructor == null) {
                                throw new Exception("Could not create or find instructor after error: " + ex.getMessage());
                            }
                        }
                    }
                } else {
                    System.out.println("Found existing instructor: " + instructor.getId());
                }
            } catch (Exception e) {
                System.err.println("Error loading instructor: " + e.getMessage());
                e.printStackTrace();
            } finally {
                if (emInstructor != null && emInstructor.isOpen()) {
                    emInstructor.close();
                }
            }
            
            // Final check - if still null, fail with clear error
            if (instructor == null) {
                System.err.println("FATAL: Could not load or create instructor for user: " + user.getId());
                session.setAttribute("errorMsg", "Không tìm thấy thông tin giảng viên. Vui lòng liên hệ admin.");
                response.sendRedirect(request.getContextPath() + "/instructor-courses");
                return;
            }
            
            System.out.println("Instructor loaded successfully, proceeding to create course...");
            
            // Create new EntityManager for course creation
            EntityManager em = emf.createEntityManager();
            
            // Reload instructor to make it managed in this context
            Instructors managedInstructor = em.find(Instructors.class, instructor.getId());
            if (managedInstructor == null) {
                em.close();
                System.err.println("FATAL: Could not reload instructor in course EntityManager");
                session.setAttribute("errorMsg", "Lỗi hệ thống khi tải thông tin giảng viên");
                response.sendRedirect(request.getContextPath() + "/instructor-courses");
                return;
            }
            
            // Create Course object
            Courses newCourse = new Courses();
            newCourse.setId(UUID.randomUUID().toString());
            newCourse.setTitle(title);
            newCourse.setMetaTitle(generateMetaTitle(title));
            newCourse.setThumbUrl(thumbUrl);
            newCourse.setIntro(intro);
            newCourse.setDescription(description);
            newCourse.setStatus("Ongoing"); // Default status - changed from Draft to Ongoing
            newCourse.setPrice(price);
            newCourse.setDiscount(0.0);
            newCourse.setDiscountExpiry(new Date());
            newCourse.setLevel(level);
            newCourse.setOutcomes(outcomes);
            newCourse.setRequirements(requirements);
            newCourse.setLectureCount((short) 0);
            newCourse.setLearnerCount(0);
            newCourse.setRatingCount(0);
            newCourse.setTotalRating(0L);
            newCourse.setCreationTime(new Date());
            newCourse.setLastModificationTime(new Date());
            newCourse.setCreatorId(user);
            newCourse.setLastModifierId(user.getId());
            newCourse.setLeafCategoryId(category);
            newCourse.setInstructorId(managedInstructor); // Use managed instructor
            
            // Save to database
            try {
                System.out.println("=== ATTEMPTING TO CREATE COURSE ===");
                System.out.println("Course ID: " + newCourse.getId());
                System.out.println("Course Title: " + newCourse.getTitle());
                System.out.println("Creator ID: " + user.getId());
                System.out.println("Creator Username: " + user.getUserName());
                System.out.println("Instructor ID: " + managedInstructor.getId());
                System.out.println("Category ID: " + (category != null ? category.getId() : "NULL"));
                System.out.println("Status: " + newCourse.getStatus());
                
                coursesController.create(newCourse);
                
                System.out.println("=== COURSE CREATED SUCCESSFULLY ===");
                System.out.println("Course will appear in manage courses page");
                
                // Redirect to instructor courses page with success message
                session.setAttribute("successMsg", "Khóa học đã được tạo thành công!");
                response.sendRedirect(request.getContextPath() + "/instructor-courses");
                
            } catch (Exception createEx) {
                System.err.println("=== ERROR CREATING COURSE ===");
                System.err.println("Error message: " + createEx.getMessage());
                System.err.println("Error class: " + createEx.getClass().getName());
                createEx.printStackTrace();
                
                // Set error message with details
                String errorDetail = createEx.getMessage() != null ? createEx.getMessage() : createEx.getClass().getSimpleName();
                session.setAttribute("errorMsg", "Lỗi khi tạo khóa học: " + errorDetail);
                response.sendRedirect(request.getContextPath() + "/instructor-courses");
            } finally {
                if (em != null && em.isOpen()) {
                    em.close();
                }
            }
            
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("errorMsg", "Failed to create course: " + e.getMessage());
            doGet(request, response);
        }
    }
    
    private String generateMetaTitle(String title) {
        // Remove Vietnamese accents and convert to URL-friendly format
        return title.toLowerCase()
                    .replaceAll("[àáạảãâầấậẩẫăằắặẳẵ]", "a")
                    .replaceAll("[èéẹẻẽêềếệểễ]", "e")
                    .replaceAll("[ìíịỉĩ]", "i")
                    .replaceAll("[òóọỏõôồốộổỗơờớợởỡ]", "o")
                    .replaceAll("[ùúụủũưừứựửữ]", "u")
                    .replaceAll("[ỳýỵỷỹ]", "y")
                    .replaceAll("[đ]", "d")
                    .replaceAll("[^a-z0-9]+", "-")
                    .replaceAll("^-+|-+$", "");
    }
    
    @Override
    public void destroy() {
        if (emf != null && emf.isOpen()) {
            emf.close();
        }
    }
}
