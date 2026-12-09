## Patch Classification Calibration

1. Create a physical environment like this with large, standard areas for each patch you want to classify

![](images/classification_setup.png)

2. Then using GRASS's raster digitizer, create a `classification` raster with patch class 1 as the background, and distinct classes for the other patches (2, 3, etc.)

![](images/classification_labels.png)

3. Install Superpixels, this is needed for the SVM color classification pipeline (I could think about trying to automate this installation in the future but it's good to mention)
Run the following command from your GRASS console: ```g.extension extension=i.superpixels.slic```

3. Run this command with your labeled classes `classification` and your input color group `color_scan` to generate the signature file `svm_rgb_sig`
```i.svm.train --overwrite group=color_scan@PERMANENT subgroup=color_scan trainingmap=classification@PERMANENT signaturefile=svm_rgb_sig```
If you would like to train the color-invariant classification using a Hue-Intensity-Saturation colorspace, please first use 
```i.rgb.his --overwrite red=color_scan_r@PERMANENT green=color_scan_g@PERMANENT blue=color_scan_b@PERMANENT hue=color_scan_h intensity=color_scan_i saturation=color_scan_s``` to generate the HIS color group. Then, use the following command to generate the signature file for the HIS colorspace:
```i.svm.train --overwrite group=color_scan_hs@PERMANENT subgroup=color_scan_hs trainingmap=classification@PERMANENT signaturefile=svm_hs_sig```