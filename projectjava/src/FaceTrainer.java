/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */

/**
 *
 * @author laksh
 */
import org.bytedeco.opencv.opencv_core.*;
import org.bytedeco.opencv.opencv_face.LBPHFaceRecognizer;
import static org.bytedeco.opencv.global.opencv_imgcodecs.*;

import java.io.File;
import java.nio.IntBuffer;
import java.util.ArrayList;
import java.util.List;
import static org.bytedeco.opencv.global.opencv_core.CV_32SC1;

public class FaceTrainer {
    public static void main(String[] args) {
        File dir = new File("captured_faces");
        File[] files = dir.listFiles((d, name) -> name.endsWith(".jpg"));

        if (files == null || files.length == 0) {
            System.err.println("❌ No images found in captured_faces/");
            return;
        }

        List<Mat> images = new ArrayList<>();
        List<Integer> labels = new ArrayList<>();

        for (File file : files) {
            Mat img = imread(file.getAbsolutePath(), 0); // Grayscale
            if (!img.empty()) {
                String name = file.getName().split("_")[0]; // e.g., 23SUCS01
                int label = Integer.parseInt(name.substring(name.length() - 2)); // → 01 → label = 1
                images.add(img);
                labels.add(label);
                System.out.println("✅ Loaded: " + file.getName() + " → Label: " + label);
            }
        }

        MatVector imageVector = new MatVector(images.size());
        Mat labelsMat = new Mat(images.size(), 1, CV_32SC1);
        IntBuffer labelsBuf = labelsMat.createBuffer();

        for (int i = 0; i < images.size(); i++) {
            imageVector.put(i, images.get(i));
            labelsBuf.put(i, labels.get(i));
        }

        LBPHFaceRecognizer recognizer = LBPHFaceRecognizer.create();
        recognizer.train(imageVector, labelsMat);

        // ✅ Save model
        File trainerFolder = new File("trainer");
        if (!trainerFolder.exists()) trainerFolder.mkdirs();

        recognizer.save("trainer/trainer.yml");
        System.out.println("🎉 trainer.yml saved in trainer/");
    }
}
