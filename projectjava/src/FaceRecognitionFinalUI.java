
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
import static org.bytedeco.opencv.global.opencv_imgproc.equalizeHist;

public class FaceRecognitionFinalUI extends JFrame {

    // === CONFIG ===================================================================
    private static final String CASCADE_FILE = "haarcascade_frontalface_default.xml";
    private static final String DB_URL = "jdbc:mysql://localhost:3306/attendance_db";
    private static final String DB_USER = "root";
    private static final String DB_PASS = "laksh";
    // ==============================================================================

    private final JButton registerBtn;
    private final JButton trainBtn;
    private final JButton recognizeBtn;
    private final JButton exitBtn;
    private final JTextArea logArea;

    private Map<String, String> predicted = new HashMap<>();

    public FaceRecognitionFinalUI() {
        setTitle("Face Recognition Attendance System");
        setSize(900, 650);
        setDefaultCloseOperation(EXIT_ON_CLOSE);
        setLocationRelativeTo(null);

        // Use a JPanel with a gradient background as the content pane
        JPanel contentPane = new JPanel(new BorderLayout()) {
            @Override
            protected void paintComponent(Graphics g) {
                super.paintComponent(g);
                Graphics2D g2d = (Graphics2D) g;
                g2d.setRenderingHint(RenderingHints.KEY_RENDERING, RenderingHints.VALUE_RENDER_QUALITY);
                int w = getWidth();
                int h = getHeight();
                Color color1 = new Color(44, 62, 80); // Dark Indigo
                Color color2 = new Color(52, 152, 219); // Sky Blue
                GradientPaint gp = new GradientPaint(0, 0, color1, 0, h, color2);
                g2d.setPaint(gp);
                g2d.fillRect(0, 0, w, h);
            }
        };
        this.setContentPane(contentPane);

        // --- Side Panel for Controls ---
        JPanel controlPanel = new JPanel();
        controlPanel.setLayout(new GridBagLayout());
        controlPanel.setOpaque(false); // Make panel transparent

        GridBagConstraints gbc = new GridBagConstraints();
        gbc.fill = GridBagConstraints.HORIZONTAL;
        gbc.insets = new Insets(20, 30, 20, 30);
        gbc.weightx = 1.0;
        gbc.gridx = 0;

        registerBtn = createStyledButton("Register Student");
        trainBtn = createStyledButton("Train Faces");
        recognizeBtn = createStyledButton("Start Attendance");
        exitBtn = createStyledButton("Exit");

        gbc.gridy = 0;
        controlPanel.add(registerBtn, gbc);
        gbc.gridy = 1;
        controlPanel.add(trainBtn, gbc);
        gbc.gridy = 2;
        controlPanel.add(recognizeBtn, gbc);
        gbc.gridy = 3;
        controlPanel.add(exitBtn, gbc);

        contentPane.add(controlPanel, BorderLayout.WEST);

        // --- Log Area ---
        JPanel logPanel = new JPanel(new BorderLayout());
        logPanel.setOpaque(false);
        logPanel.setBorder(BorderFactory.createEmptyBorder(20, 20, 20, 20));

        logArea = new JTextArea();
        logArea.setEditable(false);
        logArea.setBackground(new Color(255, 255, 255, 200)); // Semi-transparent white
        logArea.setForeground(Color.BLACK);
        logArea.setFont(new Font("Segoe UI", Font.PLAIN, 14));

        JScrollPane scrollPane = new JScrollPane(logArea);
        scrollPane.setBorder(BorderFactory.createLineBorder(new Color(50, 50, 50), 2));
        scrollPane.getViewport().setOpaque(false);
        scrollPane.setOpaque(false);

        logPanel.add(scrollPane, BorderLayout.CENTER);

        contentPane.add(logPanel, BorderLayout.CENTER);

        // --- Action Listeners ---
        registerBtn.addActionListener(e -> registerStudent());
        trainBtn.addActionListener(e -> trainFaces());
        recognizeBtn.addActionListener(e -> startRecognition());
        exitBtn.addActionListener(e -> System.exit(0));
    }

    private JButton createStyledButton(String text) {
        JButton button = new JButton(text);
        button.setContentAreaFilled(false);
        button.setOpaque(false);
        button.setForeground(Color.WHITE);
        button.setFont(new Font("Arial", Font.BOLD, 16));
        button.setFocusPainted(false);
        button.setBorder(BorderFactory.createLineBorder(Color.WHITE, 2, true));
        button.setPreferredSize(new Dimension(200, 60));
        button.addMouseListener(new java.awt.event.MouseAdapter() {
            public void mouseEntered(java.awt.event.MouseEvent evt) {
                button.setBorder(BorderFactory.createLineBorder(new Color(52, 152, 219), 4, true));
            }

            public void mouseExited(java.awt.event.MouseEvent evt) {
                button.setBorder(BorderFactory.createLineBorder(Color.WHITE, 2, true));
            }
        });
        return button;
    }

    private void log(String msg) {
        SwingUtilities.invokeLater(() -> {
            logArea.append(msg + '\n');
            logArea.setCaretPosition(logArea.getDocument().getLength());
        });
    }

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
        if (!dir.exists()) {
            return false;
        }
        File[] matches = dir.listFiles((d, name)
                -> name.startsWith(studentId + "_") && name.toLowerCase().endsWith(".jpg"));
        return matches != null && matches.length > 0;
    }

    private void registerStudent() {
        JTextField idField = new JTextField();
        JTextField nameField = new JTextField();
        JTextField deptField = new JTextField();
        JTextField yearField = new JTextField();

        Object[] fields = {
            "Student ID:", idField,
            "Student Name:", nameField,
            "Department:", deptField,
            "Year of Study:", yearField
        };

        if (JOptionPane.showConfirmDialog(this, fields, "Register Student",
                JOptionPane.OK_CANCEL_OPTION) != JOptionPane.OK_OPTION) {
            return;
        }

        String id = idField.getText().trim();
        String name = nameField.getText().trim();
        String dept = deptField.getText().trim();
        String yr = yearField.getText().trim();

        if (id.isEmpty() || name.isEmpty() || dept.isEmpty() || yr.isEmpty()) {
            JOptionPane.showMessageDialog(this,
                    "Please enter valid Student ID, Name, Department, and Year.");
            return;
        }

        int year;
        try {
            year = Integer.parseInt(yr);
            if (year < 1 || year > 4) {
                throw new NumberFormatException();
            }
        } catch (NumberFormatException ex) {
            JOptionPane.showMessageDialog(this, "Year must be a number between 1 and 4.");
            return;
        }

        if (isStudentRegistered(id) || isFaceCaptured(id)) {
            JOptionPane.showMessageDialog(this,
                    "Student ID " + id
                    + " is already registered OR face images already exist.\nDuplicate capture aborted.");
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
            if (!dir.exists()) {
                dir.mkdirs();
            }

            OpenCVFrameGrabber grabber = new OpenCVFrameGrabber(0);
            grabber.start();
            CanvasFrame canvas = new CanvasFrame("Capture Face - " + studentId);
            canvas.setDefaultCloseOperation(JFrame.DISPOSE_ON_CLOSE);

            CascadeClassifier faceDetector = new CascadeClassifier(CASCADE_FILE);
            OpenCVFrameConverter.ToMat converter = new OpenCVFrameConverter.ToMat();

            int count = 0;
            // Capture 30 images to improve training data
            while (count < 30 && canvas.isVisible()) {
                org.bytedeco.javacv.Frame frame = grabber.grab();
                if (frame == null) {
                    continue;
                }

                Mat mat = converter.convert(frame);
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
                    if (count >= 30) {
                        break;
                    }
                }

                // Add on-screen instructions for better data capture
                putText(mat, "Captured " + count + "/30 faces. Please change your pose.",
                        new org.bytedeco.opencv.opencv_core.Point(20, 30),
                        FONT_HERSHEY_SIMPLEX, 0.7, new Scalar(255, 255, 255, 0));

                canvas.showImage(converter.convert(mat));
                Thread.sleep(100);
            }

            grabber.stop();
            canvas.dispose();

            try (Connection con = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS)) {
                PreparedStatement ps = con.prepareStatement(
                        "INSERT INTO student_faces "
                        + "(student_id, student_name, department, year, photo) "
                        + "VALUES (?, ?, ?, ?, ?)");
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

                java.util.List<Mat> images = new java.util.ArrayList<>();
                java.util.List<Integer> labels = new java.util.ArrayList<>();

                for (File f : files) {
                    Mat img = imread(f.getAbsolutePath(), 0);
                    if (img.empty()) {
                        continue;
                    }
                    String id = f.getName().split("_")[0];
                    int label = Integer.parseInt(id.substring(id.length() - 2));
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
                if (!trainerDir.exists()) {
                    trainerDir.mkdirs();
                }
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

    private void startRecognition() {
        new Thread(() -> {
            try {
                log("Starting recognition...");
                CascadeClassifier faceDetector = new CascadeClassifier(CASCADE_FILE);
                LBPHFaceRecognizer recognizer = LBPHFaceRecognizer.create();
                recognizer.read("trainer/trainer.yml");

                Map<Integer, String> labelToIdMap = new HashMap<>();
                try (Connection con = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS)) {
                    PreparedStatement ps = con.prepareStatement("SELECT student_id FROM student_faces");
                    ResultSet rs = ps.executeQuery();
                    while (rs.next()) {
                        String studentId = rs.getString("student_id");
                        int label = Integer.parseInt(studentId.substring(studentId.length() - 2));
                        labelToIdMap.put(label, studentId);
                    }
                }

                OpenCVFrameGrabber grabber = new OpenCVFrameGrabber(0);
                grabber.setImageWidth(640);
                grabber.setImageHeight(480);
                grabber.start();

                OpenCVFrameConverter.ToMat converter = new OpenCVFrameConverter.ToMat();
                CanvasFrame canvas = new CanvasFrame("Multi-Face Attendance");
                canvas.setDefaultCloseOperation(JFrame.DISPOSE_ON_CLOSE);

                Set<String> presentIds = new HashSet<>();
                Map<String, String> studentNameCache = new HashMap<>();
                Map<String, Integer> recognitionCounts = new HashMap<>();

                final int REQUIRED_MATCHES = 5;
                final double CONFIDENCE_THRESHOLD = 70.0;

                long startTime = System.currentTimeMillis();
                long duration = 2 * 60 * 1000;

                while (canvas.isVisible() && System.currentTimeMillis() - startTime < duration) {
                    org.bytedeco.javacv.Frame frame = grabber.grab();
                    if (frame == null) {
                        continue;
                    }

                    Mat colorMat = converter.convert(frame);
                    Mat gray = new Mat();
                    cvtColor(colorMat, gray, COLOR_BGR2GRAY);
                    equalizeHist(gray, gray);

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

                        String studentId = labelToIdMap.getOrDefault(label, "Unknown");

                        if (conf < CONFIDENCE_THRESHOLD) {
                            if (detectedThisFrame.contains(studentId)) {
                                continue;
                            }
                            detectedThisFrame.add(studentId);

                            recognitionCounts.put(studentId, recognitionCounts.getOrDefault(studentId, 0) + 1);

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

                            if (recognitionCounts.get(studentId) >= REQUIRED_MATCHES) {
                                if (!presentIds.contains(studentId)) {
                                    presentIds.add(studentId);
                                    markAttendance(studentId, "Present");
                                    log("✅ Marked Present: " + studentId + " (conf " + conf + ")");
                                }
                            }

                            rectangle(colorMat, face, new Scalar(0, 255, 0, 0));
                            putText(colorMat, studentId + " - " + studentName,
                                    new org.bytedeco.opencv.opencv_core.Point(face.x(), face.y() - 10),
                                    FONT_HERSHEY_SIMPLEX, 0.6, new Scalar(255, 255, 255, 0));
                        } else {
                            recognitionCounts.put(studentId, 0);

                            rectangle(colorMat, face, new Scalar(0, 0, 255, 0));
                            putText(colorMat, "Unknown",
                                    new org.bytedeco.opencv.opencv_core.Point(face.x(), face.y() - 10),
                                    FONT_HERSHEY_SIMPLEX, 0.6, new Scalar(255, 255, 255, 0));
                        }
                    }

                    putText(colorMat, "👥 Count: " + presentIds.size(),
                            new org.bytedeco.opencv.opencv_core.Point(20, 30),
                            FONT_HERSHEY_SIMPLEX, 1.0, new Scalar(0, 255, 255, 0), 2, LINE_AA, false);

                    canvas.showImage(converter.convert(colorMat));
                    Thread.sleep(300);
                }

                grabber.stop();
                canvas.dispose();
                log("Attendance session ended.");
                JOptionPane.showMessageDialog(FaceRecognitionFinalUI.this,
                        "✅ Attendance session ended. 👥 Final Count: " + presentIds.size());

                computeAttendanceMetrics();

            } catch (Exception ex) {
                ex.printStackTrace();
                log("Recognition error: " + ex.getMessage());
                JOptionPane.showMessageDialog(FaceRecognitionFinalUI.this, "Recognition Error: " + ex.getMessage());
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
                int year = rs.getInt("year");

                PreparedStatement check = con.prepareStatement(
                        "SELECT COUNT(*) FROM attendance "
                        + "WHERE student_id = ? AND attendance_date = CURDATE()");
                check.setString(1, studentId);
                ResultSet rsCheck = check.executeQuery();
                rsCheck.next();
                int alreadyMarked = rsCheck.getInt(1);

                if (alreadyMarked == 0) {
                    PreparedStatement insert = con.prepareStatement(
                            "INSERT INTO attendance "
                            + "(student_id, student_name, department, year, attendance_date, status) "
                            + "VALUES (?, ?, ?, ?, CURDATE(), ?)");
                    insert.setString(1, studentId);
                    insert.setString(2, name);
                    insert.setString(3, dept);
                    insert.setInt(4, year);
                    insert.setString(5, status);
                    insert.executeUpdate();
                    log("✅ Attendance marked for: " + studentId);

                    predicted.put(studentId, status);

                    updateHeadcount(con);
                } else {
                    log("⚠️ Attendance already marked today for: " + studentId);
                }
            } else {
                log("Student ID not found in database: " + studentId);
            }
        } catch (SQLException ex) {
            ex.printStackTrace();
            log("Attendance DB error: " + ex.getMessage());
        }
    }

    private void updateHeadcount(Connection con) throws SQLException {
        PreparedStatement countStmt = con.prepareStatement(
                "SELECT COUNT(DISTINCT student_id) FROM attendance WHERE attendance_date = CURDATE() AND status = 'Present'");
        ResultSet rsCount = countStmt.executeQuery();
        rsCount.next();
        int totalPresent = rsCount.getInt(1);

        PreparedStatement upsert = con.prepareStatement(
                "INSERT INTO headcount (attendance_date, total_present) "
                + "VALUES (CURDATE(), ?) "
                + "ON DUPLICATE KEY UPDATE total_present = ?");
        upsert.setInt(1, totalPresent);
        upsert.setInt(2, totalPresent);
        upsert.executeUpdate();

        log("📊 Headcount updated: " + totalPresent + " students present today");
    }

    class Metrics {

        int TP = 0, TN = 0, FP = 0, FN = 0;

        void update(String actual, String pred) {
            if (actual.equals("Present") && pred.equals("Present")) {
                TP++;
            } else if (actual.equals("Absent") && pred.equals("Absent")) {
                TN++;
            } else if (actual.equals("Absent") && pred.equals("Present")) {
                FP++;
            } else if (actual.equals("Present") && pred.equals("Absent")) {
                FN++;
            }
        }

        double getAccuracy() {
            int total = TP + TN + FP + FN;
            return total == 0 ? 0 : (double) (TP + TN) / total;
        }

        double getPrecision() {
            int total = TP + FP;
            return total == 0 ? 0 : (double) TP / total;
        }

        double getRecall() {
            int total = TP + FN;
            return total == 0 ? 0 : (double) TP / total;
        }

        double getF1() {
            double p = getPrecision();
            double r = getRecall();
            double total = p + r;
            return total == 0 ? 0 : 2 * p * r / total;
        }

        void printConfusionMatrix() {
            log("\nConfusion Matrix:");
            log("\tPred Present\tPred Absent");
            log("Actual Present\t" + TP + "\t\t" + FN);
            log("Actual Absent\t" + FP + "\t\t" + TN);
        }
    }

    private void computeAttendanceMetrics() {
        try (Connection con = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS)) {
            Set<String> allStudents = new HashSet<>();
            PreparedStatement psAll = con.prepareStatement("SELECT student_id FROM student_faces");
            ResultSet rsAll = psAll.executeQuery();
            while (rsAll.next()) {
                allStudents.add(rsAll.getString("student_id"));
            }

            Set<String> actualPresent = new HashSet<>();
            PreparedStatement psActual = con.prepareStatement(
                    "SELECT student_id FROM attendance WHERE attendance_date = CURDATE() AND status = 'Present'");
            ResultSet rsActual = psActual.executeQuery();
            while (rsActual.next()) {
                actualPresent.add(rsActual.getString("student_id"));
            }

            Metrics metrics = new Metrics();

            for (String studentId : allStudents) {
                boolean isActualPresent = actualPresent.contains(studentId);
                boolean isPredictedPresent = predicted.containsKey(studentId);

                if (isActualPresent && isPredictedPresent) {
                    metrics.update("Present", "Present");
                } else if (!isActualPresent && !isPredictedPresent) {
                    metrics.update("Absent", "Absent");
                } else if (!isActualPresent && isPredictedPresent) {
                    metrics.update("Absent", "Present");
                } else if (isActualPresent && !isPredictedPresent) {
                    metrics.update("Present", "Absent");
                }
            }

            log("\n📊 Attendance Metrics:");
            log("Accuracy  : " + String.format("%.2f", metrics.getAccuracy() * 100) + "%");
            log("Precision : " + String.format("%.2f", metrics.getPrecision() * 100) + "%");
            log("Recall    : " + String.format("%.2f", metrics.getRecall() * 100) + "%");
            log("F1-score  : " + String.format("%.2f", metrics.getF1() * 100) + "%");
            metrics.printConfusionMatrix();

        } catch (SQLException e) {
            e.printStackTrace();
            log("Error computing metrics: " + e.getMessage());
        }
    }

    public static void main(String[] args) {
        SwingUtilities.invokeLater(() -> {
            try {
                UIManager.setLookAndFeel(UIManager.getSystemLookAndFeelClassName());
            } catch (Exception ignored) {
            }
            new FaceRecognitionFinalUI().setVisible(true);
        });
    }

    private void resize(Mat src, Mat dst, Size sz) {
        org.bytedeco.opencv.global.opencv_imgproc.resize(src, dst, sz);
    }
}
