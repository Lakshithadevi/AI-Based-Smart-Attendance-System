/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */

/**
 *
 * @author laksh
 */


import java.awt.*;
import java.awt.image.BufferedImage;
import java.sql.*;
import java.util.*;
import javax.swing.*;
import org.bytedeco.javacv.*;
import org.bytedeco.javacpp.*;
import org.bytedeco.opencv.opencv_core.*;
import org.bytedeco.opencv.opencv_face.LBPHFaceRecognizer;
import org.bytedeco.opencv.opencv_objdetect.CascadeClassifier;
import static org.bytedeco.opencv.global.opencv_imgproc.*;
import static org.bytedeco.opencv.global.opencv_imgcodecs.*;

public class test extends JFrame {

    // Database configuration
    static final String DB_URL = "jdbc:mysql://localhost:3306/attendance_db";
    static final String DB_USER = "root";
    static final String DB_PASS = "root";

    private JLabel cameraScreen;
    private JButton startBtn, stopBtn;
    private JTextArea logArea;
    private volatile boolean running = false;

    private static final String CASCADE_FILE = "haarcascade_frontalface_default.xml";

    public test() {
        super("AI Smart Attendance System");

        cameraScreen = new JLabel();
        startBtn = new JButton("Start Recognition");
        stopBtn = new JButton("Stop");
        logArea = new JTextArea(8, 40);

        JPanel panel = new JPanel(new BorderLayout());
        panel.add(cameraScreen, BorderLayout.CENTER);

        JPanel controls = new JPanel();
        controls.add(startBtn);
        controls.add(stopBtn);
        panel.add(controls, BorderLayout.SOUTH);

        JScrollPane logScroll = new JScrollPane(logArea);
        logArea.setEditable(false);

        add(panel, BorderLayout.CENTER);
        add(logScroll, BorderLayout.SOUTH);

        startBtn.addActionListener(e -> startRecognition());
        stopBtn.addActionListener(e -> stopRecognition());

        setDefaultCloseOperation(JFrame.EXIT_ON_CLOSE);
        setSize(700, 600);
        setLocationRelativeTo(null);
    }

    // ------------------- MARK ALL ABSENT -------------------
    private void markAllAbsentForToday() {
        try (Connection con = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS)) {
            PreparedStatement ps = con.prepareStatement(
                    "SELECT student_id, student_name, department, year FROM student_faces");
            ResultSet rs = ps.executeQuery();

            while (rs.next()) {
                String id = rs.getString("student_id");
                String name = rs.getString("student_name");
                String dept = rs.getString("department");
                int year = rs.getInt("year");

                PreparedStatement insert = con.prepareStatement(
                        "INSERT IGNORE INTO attendance (student_id, student_name, department, year, attendance_date, status) " +
                        "VALUES (?, ?, ?, ?, CURDATE(), 'Absent')");
                insert.setString(1, id);
                insert.setString(2, name);
                insert.setString(3, dept);
                insert.setInt(4, year);
                insert.executeUpdate();
            }
            log("⚙️ Initialized attendance: All students marked Absent for today.");
        } catch (SQLException ex) {
            log("Error initializing attendance: " + ex.getMessage());
        }
    }

    // ------------------- START RECOGNITION -------------------
    private void startRecognition() {
        new Thread(new Runnable() {
            @Override
            public void run() {
                try {
                    log("🎬 Starting recognition...");
                    markAllAbsentForToday(); // ✅ Mark all as Absent at start
                    
                    CascadeClassifier faceDetector = new CascadeClassifier(CASCADE_FILE);
                    LBPHFaceRecognizer recognizer = LBPHFaceRecognizer.create();
                    recognizer.read("trainer/trainer.yml");
                    
                    OpenCVFrameGrabber grabber = new OpenCVFrameGrabber(0);
                    grabber.start();
                    
                    CanvasFrame frame = new CanvasFrame("Camera Feed", CanvasFrame.getDefaultGamma() / grabber.getGamma());
                    frame.setDefaultCloseOperation(JFrame.DISPOSE_ON_CLOSE);
                    
                    running = true;
                    while (running && frame.isVisible()) {
                        org.bytedeco.javacv.Frame capturedFrame = grabber.grab();
                        if (capturedFrame == null) continue;
                        
                        OpenCVFrameConverter.ToMat converter = new OpenCVFrameConverter.ToMat();
                        Mat img = converter.convert(capturedFrame);
                        if (img == null) continue;
                        
                        Mat gray = new Mat();
                        cvtColor(img, gray, COLOR_BGR2GRAY);
                        RectVector faces = new RectVector();
                        faceDetector.detectMultiScale(gray, faces);
                        
                        for (int i = 0; i < faces.size(); i++) {
                            Rect rect = faces.get(i);
                            rectangle(img, rect, new Scalar(0, 255, 0, 0));
                            
                            Mat face = new Mat(gray, rect);
                            resize(face, face, new Size(160, 160));
                            
                            IntPointer label = new IntPointer(1);
                            DoublePointer confidence = new DoublePointer(1);
                            recognizer.predict(face, label, confidence);
                            
                            int predictedLabel = label.get(0);
                            double conf = confidence.get(0);
                            
                            if (conf < 80) {
                                String studentId = getStudentId(predictedLabel);
                                log("Recognized: " + studentId + " | Confidence: " + String.format("%.2f", conf));
                                markAttendance(studentId, "Present");
                            } else {
                                log("Unknown face detected (confidence=" + String.format("%.2f", conf) + ")");
                            }
                        }
                        
                        frame.showImage(converter.convert(img));
                    }
                    
                    grabber.stop();
                    frame.dispose();
                    log("🛑 Recognition stopped.");
                    
                } catch (Exception e) {
                    log("Error: " + e.getMessage());
                    e.printStackTrace();
                }
            }

            private void resize(Mat face, Mat face0, Size size) {
                throw new UnsupportedOperationException("Not supported yet."); // Generated from nbfs://nbhost/SystemFileSystem/Templates/Classes/Code/GeneratedMethodBody
            }
        }).start();
    }

    private void stopRecognition() {
        running = false;
    }

    // ------------------- GET STUDENT ID -------------------
    private String getStudentId(int label) {
        try (Connection con = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS)) {
            PreparedStatement ps = con.prepareStatement(
                    "SELECT student_id FROM student_faces WHERE label = ?");
            ps.setInt(1, label);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                return rs.getString("student_id");
            }
        } catch (SQLException e) {
            log("Error fetching student ID: " + e.getMessage());
        }
        return "Unknown";
    }

    // ------------------- MARK ATTENDANCE -------------------
    private void markAttendance(String studentId, String status) {
        try (Connection con = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS)) {
            // Check if record exists for today
            PreparedStatement check = con.prepareStatement(
                    "SELECT COUNT(*) FROM attendance WHERE student_id = ? AND attendance_date = CURDATE()");
            check.setString(1, studentId);
            ResultSet rs = check.executeQuery();
            rs.next();
            int alreadyMarked = rs.getInt(1);

            if (alreadyMarked == 0) {
                PreparedStatement insert = con.prepareStatement(
                        "INSERT INTO attendance (student_id, attendance_date, status) VALUES (?, CURDATE(), ?)");
                insert.setString(1, studentId);
                insert.setString(2, status);
                insert.executeUpdate();
            } else {
                // ✅ Update if currently Absent
                PreparedStatement update = con.prepareStatement(
                        "UPDATE attendance SET status = 'Present' " +
                        "WHERE student_id = ? AND attendance_date = CURDATE() AND status = 'Absent'");
                update.setString(1, studentId);
                int rows = update.executeUpdate();
                if (rows > 0)
                    log("✅ Updated: " + studentId + " marked Present");
            }
        } catch (SQLException e) {
            log("DB Error (markAttendance): " + e.getMessage());
        }
    }

    // ------------------- LOGGING -------------------
    private void log(String msg) {
        SwingUtilities.invokeLater(() -> logArea.append(msg + "\n"));
    }

    // ------------------- MAIN -------------------
    public static void main(String[] args) {
        SwingUtilities.invokeLater(() -> new FaceRecognition1().setVisible(true));
    }
}
