/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */

/**
 *
 * @author laksh
 */
import javax.swing.*;
import java.awt.*;
import java.io.File;
import java.io.FileInputStream;
import java.nio.IntBuffer;
import java.sql.*;
import java.util.HashMap;
import java.util.HashSet;
import java.util.Map;
import java.util.Set;

import org.bytedeco.javacpp.DoublePointer;
import org.bytedeco.javacpp.IntPointer;
import org.bytedeco.javacv.*;
import org.bytedeco.opencv.opencv_core.*;
import org.bytedeco.opencv.opencv_face.LBPHFaceRecognizer;
import org.bytedeco.opencv.opencv_objdetect.CascadeClassifier;

import static org.bytedeco.opencv.global.opencv_core.*;
import static org.bytedeco.opencv.global.opencv_imgproc.*;
import static org.bytedeco.opencv.global.opencv_imgcodecs.*;
import org.bytedeco.opencv.global.opencv_imgproc;
import org.bytedeco.opencv.opencv_core.Point;


public class demo extends JFrame {

    // === CONFIG ===================================================================
    private static final String CASCADE_FILE = "haarcascade_frontalface_default.xml";
    private static final String DB_URL      = "jdbc:mysql://localhost:3306/attendance_db";
    private static final String DB_USER     = "root";
    private static final String DB_PASS     = "laksh";
    // ==============================================================================

    // --- UI components ------------------------------------------------------------
    private final JButton registerBtn;
    private final JButton trainBtn;
    private final JButton recognizeBtn;
    private final JButton exitBtn;
    //private final JButton headcountBtn;
    private final JTextArea logArea;
    // ------------------------------------------------------------------------------
    // ------------------------------------------------------------------------------

    public demo() {
        setTitle("Face Recognition Attendance System - Dashboard");
        setSize(700, 500);
        setDefaultCloseOperation(EXIT_ON_CLOSE);
        setLocationRelativeTo(null);
        setLayout(new BorderLayout());

        // Sidebar panel with action buttons
        JPanel sidebar = new JPanel(new GridLayout(5, 1, 10, 10));
        sidebar.setPreferredSize(new Dimension(200, 0));

        registerBtn  = new JButton("Register Student");
        trainBtn     = new JButton("Train Faces");
        recognizeBtn = new JButton("Start Attendance");
        //headcountBtn = new JButton("Start Headcount");
        exitBtn      = new JButton("Exit");

        sidebar.add(registerBtn);
        sidebar.add(trainBtn);
        sidebar.add(recognizeBtn);
        //sidebar.add(headcountBtn);
        sidebar.add(exitBtn);

        add(sidebar, BorderLayout.WEST);

        // Log output area
        logArea = new JTextArea();
        logArea.setEditable(false);
        add(new JScrollPane(logArea), BorderLayout.CENTER);

        // Button listeners
        registerBtn.addActionListener(e -> registerStudent());
        trainBtn.addActionListener(e -> trainFaces());
        recognizeBtn.addActionListener(e -> startRecognition());
        //headcountBtn.addActionListener(e -> startHeadcountTracking());
        exitBtn.addActionListener(e -> System.exit(0));
    }
    // --- Convenience logger -------------------------------------------------------


    // === DATABASE HELPERS =========================================================
    private boolean isStudentRegistered(String studentId) {
        try (Connection con = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS)) {
            PreparedStatement ps = con.prepareStatement(
                    "SELECT student_id FROM student_faces WHERE student_id = ?");
            ps.setString(1, studentId);
            return ps.executeQuery().next();
        } catch (SQLException ex) {
            log("DB error while checking student: " + ex.getMessage());
            return false;
        }
    }

    private boolean isFaceCaptured(String studentId) {
        File dir = new File("captured_faces");
        if (!dir.exists()) return false;
        File[] matches = dir.listFiles((d, name) ->
                name.startsWith(studentId + "_") && name.toLowerCase().endsWith(".jpg"));
        return matches != null && matches.length > 0;
    }
    // ==============================================================================

    // === STUDENT REGISTRATION =====================================================
    private void registerStudent() {
        JTextField idField   = new JTextField();
        JTextField nameField = new JTextField();
        JTextField deptField = new JTextField();
        JTextField yearField = new JTextField();

        Object[] fields = {
                "Student ID:",   idField,
                "Student Name:", nameField,
                "Department:",   deptField,
                "Year of Study:",yearField
        };

        if (JOptionPane.showConfirmDialog(this, fields, "Register Student",
                JOptionPane.OK_CANCEL_OPTION) != JOptionPane.OK_OPTION) return;

        String id   = idField.getText().trim();
        String name = nameField.getText().trim();
        String dept = deptField.getText().trim();
        String yr   = yearField.getText().trim();

        if (id.isEmpty() || name.isEmpty() || dept.isEmpty() || yr.isEmpty()) {
            JOptionPane.showMessageDialog(this,
                    "Please enter valid Student ID, Name, Department, and Year.");
            return;
        }

        int year;
        try {
            year = Integer.parseInt(yr);
            if (year < 1 || year > 4) throw new NumberFormatException();
        } catch (NumberFormatException ex) {
            JOptionPane.showMessageDialog(this, "Year must be a number between 1 and 4.");
            return;
        }

        if (isStudentRegistered(id) || isFaceCaptured(id)) {
            JOptionPane.showMessageDialog(this,
                    "Student ID " + id +
                            " is already registered OR face images already exist.\nDuplicate capture aborted.");
            log("Duplicate registration attempt for student ID: " + id);
            return;
        }

        int finalYear = year;
        new Thread(() -> captureAndStoreFace(id, name, dept, finalYear)).start();
    }

    private void captureAndStoreFace(String studentId, String studentName,
                                     String department, int year) {
        try {
            log("Starting face capture for " + studentId);
            File dir = new File("captured_faces");
            if (!dir.exists()) dir.mkdirs();

            OpenCVFrameGrabber grabber = new OpenCVFrameGrabber(0);
            grabber.start();
            CanvasFrame canvas = new CanvasFrame("Capture Face - " + studentId);
            canvas.setDefaultCloseOperation(JFrame.DISPOSE_ON_CLOSE);

            CascadeClassifier faceDetector = new CascadeClassifier(CASCADE_FILE);
            OpenCVFrameConverter.ToMat converter = new OpenCVFrameConverter.ToMat();

            int count = 0;
            while (count < 5 && canvas.isVisible()) {
                org.bytedeco.javacv.Frame frame = grabber.grab();
                if (frame == null) continue;

                Mat mat  = converter.convert(frame);
                Mat gray = new Mat();
                cvtColor(mat, gray, COLOR_BGR2GRAY);

                RectVector faces = new RectVector();
                faceDetector.detectMultiScale(gray, faces);

                for (int i = 0; i < faces.size(); i++) {
                    Rect face = faces.get(i);
                    Mat faceMat = new Mat(gray, face);
                    resize(faceMat, faceMat, new Size(160, 160));

                    String fileName = "captured_faces/" + studentId + "_" + count + ".jpg";
                    imwrite(fileName, faceMat);
                    count++;

                    rectangle(mat, face, new Scalar(0, 255, 0, 0));
                    if (count >= 5) break;
                }

                canvas.showImage(frame);
                Thread.sleep(100);
            }

            grabber.stop();
            canvas.dispose();

            try (Connection con = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS)) {
                PreparedStatement ps = con.prepareStatement(
                        "INSERT INTO student_faces " +
                                "(student_id, student_name, department, year, photo) " +
                                "VALUES (?, ?, ?, ?, ?)");
                ps.setString(1, studentId);
                ps.setString(2, studentName);
                ps.setString(3, department);
                ps.setInt(4, year);

                File photoFile = new File("captured_faces/" + studentId + "_0.jpg");
                FileInputStream fis = new FileInputStream(photoFile);
                ps.setBinaryStream(5, fis, (int) photoFile.length());
                ps.executeUpdate();
                fis.close();
            }

            log("✅ Student registered successfully: " + studentId);
            JOptionPane.showMessageDialog(this, "Student Registered & Face Captured!");

        } catch (Exception ex) {
            ex.printStackTrace();
            log("Capture error: " + ex.getMessage());
            JOptionPane.showMessageDialog(this, "Error: " + ex.getMessage());
        }
    }
    // ==============================================================================

    // === TRAINING =================================================================
    private void trainFaces() {
        new Thread(() -> {
            try {
                log("Training started...");
                File dir = new File("captured_faces");
                File[] files = dir.listFiles((d, n) -> n.toLowerCase().endsWith(".jpg"));
                if (files == null || files.length == 0) {
                    JOptionPane.showMessageDialog(this, "No captured faces found.");
                    log("No faces found to train.");
                    return;
                }

                java.util.List<Mat> images  = new java.util.ArrayList<>();
                java.util.List<Integer> labels = new java.util.ArrayList<>();

                for (File f : files) {
                    Mat img = imread(f.getAbsolutePath(), 0);
                    if (img.empty()) continue;
                    String id = f.getName().split("_")[0];   // e.g., 23SUCS03
                    int label = Integer.parseInt(id.substring(id.length() - 2)); // last 2 digits
                    images.add(img);
                    labels.add(label);
                }

                MatVector matVector = new MatVector(images.size());
                Mat labelsMat = new Mat(images.size(), 1, CV_32SC1);
                IntBuffer labelsBuf = labelsMat.createBuffer();
                for (int i = 0; i < images.size(); i++) {
                    matVector.put(i, images.get(i));
                    labelsBuf.put(i, labels.get(i));
                }

                LBPHFaceRecognizer recognizer = LBPHFaceRecognizer.create();
                recognizer.train(matVector, labelsMat);

                File trainerDir = new File("trainer");
                if (!trainerDir.exists()) trainerDir.mkdirs();
                recognizer.save("trainer/trainer.yml");

                log("Training complete! Model saved.");
                JOptionPane.showMessageDialog(this, "Training Complete! Model Saved.");
            } catch (Exception ex) {
                ex.printStackTrace();
                log("Training error: " + ex.getMessage());
                JOptionPane.showMessageDialog(this, "Training Failed: " + ex.getMessage());
            }
        }).start();
    }
    // ==============================================================================

    // === ATTENDANCE (RECOGNITION) =================================================
 private void startRecognition() {
    new Thread(() -> {
        try {
            log("Starting recognition...");
            CascadeClassifier faceDetector = new CascadeClassifier(CASCADE_FILE);
            LBPHFaceRecognizer recognizer = LBPHFaceRecognizer.create();
            recognizer.read("trainer/trainer.yml");
            
            OpenCVFrameGrabber grabber = new OpenCVFrameGrabber(0);
            grabber.setImageWidth(640);
            grabber.setImageHeight(480);
            grabber.start();
            
            OpenCVFrameConverter.ToMat converter = new OpenCVFrameConverter.ToMat();
            CanvasFrame canvas = new CanvasFrame("Multi-Face Attendance");
            canvas.setDefaultCloseOperation(JFrame.DISPOSE_ON_CLOSE);
            
            Set<String> presentIds = new HashSet<>();
            Map<String, String> studentNameCache = new HashMap<>();
            
            long startTime = System.currentTimeMillis();
            long duration = 2 * 60 * 1000; // 2 minutes

            while (canvas.isVisible() && System.currentTimeMillis() - startTime < duration) {
                org.bytedeco.javacv.Frame frame = grabber.grab();
                if (frame == null) continue;
                
                Mat colorMat = converter.convert(frame);
                Mat gray = new Mat();
                cvtColor(colorMat, gray, COLOR_BGR2GRAY);
                
                RectVector faces = new RectVector();
                faceDetector.detectMultiScale(gray, faces);
                
                Set<String> detectedThisFrame = new HashSet<>();

                for (int i = 0; i < faces.size(); i++) {
                    Rect face = faces.get(i);
                    Mat roi = new Mat(gray, face);
                    resize(roi, roi, new Size(160, 160));
                    
                    IntPointer labelPtr = new IntPointer(1);
                    DoublePointer confPtr = new DoublePointer(1);
                    recognizer.predict(roi, labelPtr, confPtr);
                    
                    int label = labelPtr.get();
                    double conf = confPtr.get();
                    
                    if (conf < 80.0) {
                        String studentId = String.format("23SUCS%02d", label);

                        // Prevent multiple detection in same frame
                        if (detectedThisFrame.contains(studentId)) continue;
                        detectedThisFrame.add(studentId);

                        String studentName = studentNameCache.get(studentId);
                        if (studentName == null) {
                            try (Connection con = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS)) {
                                PreparedStatement ps = con.prepareStatement(
                                    "SELECT student_name FROM student_faces WHERE student_id = ?");
                                ps.setString(1, studentId);
                                ResultSet rs = ps.executeQuery();
                                if (rs.next()) {
                                    studentName = rs.getString("student_name");
                                    studentNameCache.put(studentId, studentName);
                                } else {
                                    studentName = "Unknown";
                                }
                            } catch (SQLException e) {
                                studentName = "Unknown";
                            }
                        }

                        if (!presentIds.contains(studentId)) {
                            presentIds.add(studentId);
                            markAttendance(studentId, "Present");
                            log("✅ Marked Present: " + studentId + " (conf " + conf + ")");
                        }

                        // Draw face box with name
                        rectangle(colorMat, face, new Scalar(0, 255, 0, 0));
                        putText(colorMat, studentId + " - " + studentName,
                                new org.bytedeco.opencv.opencv_core.Point(face.x(), face.y() - 10),
                                FONT_HERSHEY_SIMPLEX, 0.6, new Scalar(255, 255, 255, 0));
                    } else {
                        // Unknown
                        rectangle(colorMat, face, new Scalar(0, 0, 255, 0));
                        putText(colorMat, "Unknown",
                                new org.bytedeco.opencv.opencv_core.Point(face.x(), face.y() - 10),
                                FONT_HERSHEY_SIMPLEX, 0.6, new Scalar(255, 255, 255, 0));
                    }
                }

                // 👥 Attendance Count Display
                putText(colorMat, "👥 Count: " + presentIds.size(),
                        new org.bytedeco.opencv.opencv_core.Point(20, 30),
                        FONT_HERSHEY_SIMPLEX, 1.0, new Scalar(0, 255, 255, 0), 2, LINE_AA, false);

                canvas.showImage(converter.convert(colorMat));
                Thread.sleep(300);
            }

            grabber.stop();
            canvas.dispose();
            log("Attendance session ended.");
            JOptionPane.showMessageDialog(demo.this,
                    "✅ Attendance session ended. 👥 Final Count: " + presentIds.size());
        } catch (Exception ex) {
            ex.printStackTrace();
            log("Recognition error: " + ex.getMessage());
            JOptionPane.showMessageDialog(demo.this, "Recognition Error: " + ex.getMessage());
        }
    }).start();
}
    private void markAttendance(String studentId, String status) {
        try (Connection con = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS)) {
            PreparedStatement fetch = con.prepareStatement(
                    "SELECT student_name, department, year FROM student_faces WHERE student_id = ?");
            fetch.setString(1, studentId);
            ResultSet rs = fetch.executeQuery();

            if (rs.next()) {
                String name = rs.getString("student_name");
                String dept = rs.getString("department");
                int year    = rs.getInt("year");

                PreparedStatement insert = con.prepareStatement(
                        "INSERT INTO attendance " +
                                "(student_id, student_name, department, year, attendance_date, status) " +
                                "VALUES (?, ?, ?, ?, CURDATE(), ?)");
                insert.setString(1, studentId);
                insert.setString(2, name);
                insert.setString(3, dept);
                insert.setInt(4, year);
                insert.setString(5, status);
                insert.executeUpdate();
            }
        } catch (SQLException ex) {
            ex.printStackTrace();
            log("Attendance DB error: " + ex.getMessage());
        }
    } 

    private void log(String message) {
        System.out.println(message);
    }
    // ==============================================================================

    // === HEADCOUNT TRACKING =======================================================
// === HEADCOUNT TRACKING =======================================================
private boolean isHeadcountRunning = false;

/*private void startHeadcountTracking() {
    if (isHeadcountRunning) {
        JOptionPane.showMessageDialog(this, "Headcount tracking already running.");
        return;
    }
    isHeadcountRunning = true;

    new Thread(new Runnable() {
        @Override
        public void run() {
            try {
                log("🟢 Headcount tracking started.");
                
                // Load student ID to name map
                Map<String, String> studentIdToName = new HashMap<>();
                try (Connection conn = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);
                        Statement stmt = conn.createStatement();
                        ResultSet rs = stmt.executeQuery("SELECT student_id, student_name FROM student_faces")) {
                    while (rs.next()) {
                        studentIdToName.put(rs.getString("student_id"), rs.getString("student_name"));
                    }
                }
                
                // Map label -> student ID (e.g., 0 -> 23SUCS31)
                Map<Integer, String> labelToStudentId = buildLabelToStudentIdMapFromFiles();
                
                CascadeClassifier faceDetector = new CascadeClassifier(CASCADE_FILE);
                LBPHFaceRecognizer recognizer = LBPHFaceRecognizer.create();
                recognizer.read("trainer/trainer.yml");
                
                OpenCVFrameGrabber grabber = new OpenCVFrameGrabber(0);
                grabber.start();
                
                OpenCVFrameConverter.ToMat converter = new OpenCVFrameConverter.ToMat();
                CanvasFrame canvas = new CanvasFrame("Live Headcount");
                canvas.setDefaultCloseOperation(JFrame.DISPOSE_ON_CLOSE);
                
                Map<String, Long> activeFaces = new java.util.concurrent.ConcurrentHashMap<>();
                Set<String> lastCounted = new HashSet<>();
                
                while (canvas.isVisible() && isHeadcountRunning) {
                    org.bytedeco.javacv.Frame frame = grabber.grab();
                    if (frame == null) continue;
                    
                    Mat mat = converter.convert(frame);
                    Mat gray = new Mat();
                    cvtColor(mat, gray, COLOR_BGR2GRAY);
                    
                    RectVector faces = new RectVector();
                    faceDetector.detectMultiScale(gray, faces);
                    
                    long now = System.currentTimeMillis();
                    
                    for (int i = 0; i < faces.size(); i++) {
                        Rect face = faces.get(i);
                        Mat roi = new Mat(gray, face);
                        resize(roi, roi, new Size(160, 160));
                        
                        IntPointer labelPtr = new IntPointer(1);
                        DoublePointer confPtr = new DoublePointer(1);
                        recognizer.predict(roi, labelPtr, confPtr);
                        
                        int label = labelPtr.get();
                        double confidence = confPtr.get();
                        
                        String studentId = labelToStudentId.get(label);
                        String studentName = studentIdToName.get(studentId);
                        
                        if (confidence < 80.0 && studentId != null && studentName != null) {
                            activeFaces.put(studentId, now);
                            rectangle(mat, face, new Scalar(0, 255, 0, 0)); // Green box
                            putText(mat, studentName + " (" + studentId + ")",
                                    new org.bytedeco.opencv.opencv_core.Point(face.x(), face.y() - 5),
                                    FONT_HERSHEY_SIMPLEX, 0.6, new Scalar(255, 255, 255, 0));
                        } else {
                            rectangle(mat, face, new Scalar(0, 0, 255, 0)); // Red box
                            putText(mat, "Unknown",
                                    new org.bytedeco.opencv.opencv_core.Point(face.x(), face.y() - 5),
                                    FONT_HERSHEY_SIMPLEX, 0.6, new Scalar(0, 0, 255, 0));
                        }
                    }
                    
                    // Remove inactive faces after 60s
                    activeFaces.entrySet().removeIf(entry -> (now - entry.getValue()) > 60000);
                    
                    Set<String> current = activeFaces.keySet();
                    if (!lastCounted.equals(current)) {
                        lastCounted = new HashSet<>(current);
                        log("👥 Current Headcount: " + lastCounted.size());
                    }
                    
                    // Show total count on screen
                    putText(mat, "👥 Count: " + activeFaces.size(),
                            new org.bytedeco.opencv.opencv_core.Point(10, 30),
                            FONT_HERSHEY_SIMPLEX, 0.8, new Scalar(0, 255, 0, 0), 2, LINE_AA, false);
                    
                    canvas.showImage(converter.convert(mat));
                    Thread.sleep(500);
                }
                
                // Cleanup
                grabber.stop();
                canvas.dispose();
                log("🔴 Headcount tracking stopped.");
                
                // Store final headcount
                int finalCount = lastCounted.size();
                log("✅ Final Headcount: " + finalCount);
                
                try (Connection conn = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);
                        PreparedStatement stmt = conn.prepareStatement(
                                "INSERT INTO headcount_log (count, recorded_date) VALUES (?, CURDATE())")) {
                    stmt.setInt(1, finalCount);
                    stmt.executeUpdate();
                    log("📦 Final headcount stored in DB.");
                } catch (SQLException e) {
                    log("❌ Failed to store headcount: " + e.getMessage());
                }
                
            } catch (Exception e) {
                e.printStackTrace();
                log("Headcount error: " + e.getMessage());
                JOptionPane.showMessageDialog(demo.this, "Headcount Error: " + e.getMessage());
            } finally {
                isHeadcountRunning = false;
            }
        }
    }).start();
}

// 🔧 Reads image filenames like 23sucs31_0.png from captured_faces/
private Map<Integer, String> buildLabelToStudentIdMapFromFiles() {
    Map<Integer, String> map = new HashMap<>();
    File folder = new File("captured_faces");
    File[] files = folder.listFiles((dir, name) -> name.endsWith(".png") || name.endsWith(".jpg"));
    if (files != null) {
        Set<String> seen = new HashSet<>();
        int label = 0;
        for (File file : files) {
            String name = file.getName();
            String id = name.split("_")[0];  // e.g., "23sucs31"
            if (!seen.contains(id)) {
                map.put(label++, id);
                seen.add(id);
            }
        }
    }
    return map;
}*/
    // ==============================================================================

    // === MAIN =====================================================================
    public static void main(String[] args) {
        SwingUtilities.invokeLater(() -> {
            try {
                UIManager.setLookAndFeel(UIManager.getSystemLookAndFeelClassName());
            } catch (Exception ignored) {}
            new demo().setVisible(true);
        });
    }

    // === HELPER ===================================================================
    private void resize(Mat src, Mat dst, Size sz) {
        opencv_imgproc.resize(src, dst, sz);
    }
}
