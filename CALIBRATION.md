## 1. Scanning Calibration
This process aligns the observed extent of `g.gui.tangible` with the physical bounding box of your scanned environment. Assumes you have GRASS and `g.gui.tangible` open and operational.

### 1. Select `Calibration 1` or manually calibrate the vertical extent of your region. The minimum clip should be the distance from your sensor to the highest point on the environment, and the max clip should be the lowest point.

### 2. Select `Calibration 2` or manually calibrate the horizontal extent of your region. This clips out areas that are not in your region, like the table or adjacent objects.

### 3. Select `Close` in `g.gui.tangible` to save your preferences. Then `g.gui.tangible` can be reopened immediately.

When you're done with this process, you should be seeing depth scans similar to the one below:

![Good calibration example](images/good_calibration.png)

## 2. Patch Classification Calibration
This process generates a calibrated training signature for different patch colors on your Tangible Landscape setup. Assumes you have GRASS and `g.gui.tangible` open and operational.

### 1. Create a physical environment like this with large, standard areas for each patch you want to classify. Use 
```
r.composite --overwrite red=color_scan_r@PERMANENT green=color_scan_g@PERMANENT blue=color_scan_b@PERMANENT output=color_scan@PERMANENT
``` 
to combine the channels. You may have to set your computational region with this: 
```
g.region raster=color_scan@PERMANENT
``` 
if you're getting a 1x1 gray raster.

![Patch environment](images/classification_setup.png)

### 2. Then using GRASS's raster digitizer, create a `classification` raster with patch class 1 as the background, and distinct classes for the other patches (2, 3, etc.)

![Classification labels](images/classification_labels.png)

### 3. Run this command with your labeled classes `classification` and your input color group `color_scan` to generate the signature file `svm_rgb_sig`
```
i.svm.train --overwrite group=color_scan@PERMANENT subgroup=color_scan trainingmap=classification@PERMANENT signaturefile=svm_rgb_sig
```
If you would like to train the color-invariant classification using a Hue-Intensity-Saturation colorspace, please first use 
```
i.rgb.his --overwrite red=color_scan_r@PERMANENT green=color_scan_g@PERMANENT blue=color_scan_b@PERMANENT hue=color_scan_h intensity=color_scan_i saturation=color_scan_s
``` 
to generate the HIS color group. Then, use the following command to generate the signature file for the HIS colorspace:
```
i.svm.train --overwrite group=color_scan_hs@PERMANENT subgroup=color_scan_hs trainingmap=classification@PERMANENT signaturefile=svm_hs_sig
```

## 3. Point of Interest Calibration
This process generates a calibrated filter file (kernel) for the Point of Interest (POI) detection algorithm. There are multiple methods, one which uses only a depth kernel (depth only), and one that uses kernels for depth, red, green, and blue (multichannel).

### 1. Begin with depth and color scans which have multiple POI markers placed on the terrain. This should look something like this: 

![POI_example.png](images/POI_example.png)

### 2. Generate a classification raster called `poi_labels` which has a single point at the centers of each point of interest. It should look this this when overlayed on `color_scan`.

![poi_labels.png](images/poi_labels.png)

### 3. From the GRASS console, run the following command to run the depth-only POI calibration script. For each of these you can change the dimension (default `21`) to work better with your marker size. This will save the calibrated kernel to `calibrated_kernel.txt`: 
```
python3 -c "import sys; sys.path.insert(0, '/tmp/tangible-landscape-install/tangible-landscape-applications/blender5'); import poi_calibration as pc; pc.calibrate_depth('scan', 'poi_labels', 'calibrated_kernel.txt', 21)"
```

You can also run the multichannel classification, which also uses the color rasters in `color_scan` and saves the output kernels to `calibrated_kernel_[drgb]` for each channel:
```
python3 -c "import sys; sys.path.insert(0, '/tmp/tangible-landscape-install/tangible-landscape-applications/blender5'); import poi_calibration as pc; pc.calibrate_color_depth('scan', 'color_scan', 'poi_labels', 'calibrated_kernel', 21)"
```