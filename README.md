# tangible-landscape-install
Install scripts for Tangible Landscape.

| script  | OS  | Kinect  |
|---|---|---|
| install_Ubuntu-24.04_femto-bolt.sh | Ubuntu 24.04  | Orbbec Femto Bolt |
| install_Ubuntu-24.04_k4a.sh        | Ubuntu 24.04  | Azure Kinect DK |
| install_Ubuntu-24.04_xbox-one.sh   | Ubuntu 24.04  | Kinect for Xbox One |
| install_Ubuntu-22.04_k4a.sh        | Ubuntu 22.04  | Azure Kinect DK |
| install_Ubuntu-22.04_xbox-one.sh   | Ubuntu 22.04  | Kinect for Xbox One |

## Docker image for Orbbec Femto Bolt

1. Build and run the image by calling
```cd tangible-landscape-install```
```chmod +x ./run_tangible_landscape.sh && ./run_tangible_landscape.sh [femto|k4a|xbox-one]```
2. Access a container instance by running ```sudo docker container list``` to get the container id, then pass that to ```sudo docker exec -it <container_id> bash``` to enter the container in a new shell. You may want to create multiple shells for Blender and GRASS instances.
3. In the container, open GRASS by calling ```grass``` and create a new GRASS project which uses EPSG:3358. Then, close and reopen GRASS from that project directory - ```grass /root/grassdata/<project_name>/PERMANENT```.
4. Calibrate Tangible Landscape: Follow the procedures in `CALIBRATION.md``` to calibrate the patch detection and POI location algorithms for your setup
5. Open the GRASS Tangible Landscape add-on in the GRASS shell by running ```g.gui.tangible```
6. Input parameters for g.gui.tangible to match the following:
* Blender coupling directory: ```/tmp/tangible-landscape-install/blender-tangible-landscape/Watch```
* Scanning Page
	* Resolutions: ```2mm```
	* Interpolation not binning
	* 3 scans each iteration
* Output Page
	* Save color rasters: ```color_scan```
	* Export folder for Blender coupling: ```/tmp/tangible-landscape-install/blender-tangible-landscape/Watch```
* Activities
	* Configuration: ```/tmp/tangible-landscape-applications/blender5/combined_config.json```
	* Select ```Start activity```
* Georeferencing
	* This is required for compatibility with Blender
	* The first recommended option is to use a georeferenced input raster from your actual physical region. Put this in the `Reference DEM` field. You can make an example region `tangible_landscape_region` with the commands: ```g.region n=129135 s=128510 e=705160 w=704460 res=6``` and ```r.mapcalc "tangible_landscape_region = 100"```.
	* The second option is to use a GRASS region that you've defined. Put this region name in the `Reference Region` field.
7. In another container shell (see step 2), run Blender with ```blender```.
8. With Blender open, most configurations should already be set. To enable updates from `g.gui.tangible`,
* Select the `Tangible Landscape` add-on box from the right menu.
* Select `Initialize Assets`
* Select `Turn on Watch Mode`
* This should now update live as files are exported from `g.gui.tangible`.