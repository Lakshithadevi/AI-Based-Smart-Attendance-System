/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */

/**
 *
 * @author laksh
 */
import org.bytedeco.javacv.*;
import org.bytedeco.opencv.opencv_core.*;
import org.bytedeco.opencv.opencv_objdetect.CascadeClassifier;
import static org.bytedeco.opencv.global.opencv_imgcodecs.imwrite;
import static org.bytedeco.opencv.global.opencv_imgproc.*;

import java.util.Scanner;

public class FaceCapture {
    public static void main(String[] args) throws Exception {
        Scanner sc = new Scanner(System.in);
        System.out.print("Enter Student ID (e.g., 23SUCS34): ");
        String studentId = sc.nextLine();

        OpenCVFrameGrabber grabber = new OpenCVFrameGrabber(0);
        grabber.start();

        CascadeClassifier faceDetector = new CascadeClassifier("haarcascade_frontalface_default.xml");
        CanvasFrame canvas = new CanvasFrame("Capture Face", CanvasFrame.getDefaultGamma() / grabber.getGamma());

        int count = 0;
        while (count < 10) {
            Frame frame = grabber.grab();
            if (frame == null) continue;

            OpenCVFrameConverter.ToMat converter = new OpenCVFrameConverter.ToMat();
            Mat mat = converter.convert(frame);
            Mat gray = new Mat();
            cvtColor(mat, gray, COLOR_BGR2GRAY);

            RectVector faces = new RectVector();
            faceDetector.detectMultiScale(gray, faces);

            for (int i = 0; i < faces.size(); i++) {
                Rect face = faces.get(i);
                Mat faceMat = new Mat(gray, face);
                resize(faceMat, faceMat, new Size(160, 160)); // standard size

                // Save image
                String filename = "captured_faces/" + studentId + "_" + count + ".jpg";
                imwrite(filename, faceMat);
                count++;

                rectangle(mat, face, new Scalar(0, 255, 0, 0));
                System.out.println("Saved: " + filename);

                if (count >= 10) break;
            }

            canvas.showImage(frame);
            Thread.sleep(100);
        }

        grabber.stop();
        canvas.dispose();
        System.out.println("✅ 10 Face images captured for " + studentId);
    }
}
