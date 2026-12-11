# tangible-landscape-install
Install scripts for Tangible Landscape.

| script  | OS  | Kinect  |
|---|---|---|
| install_Ubuntu-24.04_femto-bolt.sh | Ubuntu 24.04  | Orbbec Femto Bolt |
| install_Ubuntu-24.04_k4a.sh        | Ubuntu 24.04  | Azure Kinect DK |
| install_Ubuntu-24.04_xbox-one.sh   | Ubuntu 24.04  | Kinect for Xbox One |
| install_Ubuntu-22.04_k4a.sh        | Ubuntu 22.04  | Azure Kinect DK |
| install_Ubuntu-22.04_xbox-one.sh   | Ubuntu 22.04  | Kinect for Xbox One |

## Docker

The Docker setup builds an Ubuntu 24.04 image with GRASS, PCL, the sensor driver
(`r.in.kinect`), `g.gui.tangible`, the Tangible Landscape activities, and Blender with
the Tangible Landscape and BlenderGIS add-ons installed and enabled.

This section only covers what is specific to the containers. For calibration and
general use of Tangible Landscape, see the
[Tangible Landscape wiki](https://github.com/tangible-landscape/grass-tangible-landscape/wiki).

| service  | Dockerfile          | Kinect              |
|---|---|---|
| femto    | Dockerfile.femto    | Orbbec Femto Bolt   |
| xbox-one | Dockerfile.xbox-one | Kinect for Xbox One |
| k4a      | Dockerfile.k4a      | Azure Kinect DK     |

The `k4a` image is older (Ubuntu 20.04, GRASS 8.2) and contains only GRASS and
`r.in.kinect`. The Blender and activity paths below do not apply to it.

### Build and run

Requires Docker with the Compose plugin and an X11 display on the host
(XWayland works).

```
./run_tangible_landscape.sh <femto|k4a|xbox-one>
```

The script allows local containers to use the host display (`xhost +local:docker`),
then builds the image and starts the container. The first build compiles PCL and
GRASS from source. The container runs privileged with the host's `/dev` mounted
to give it access to the sensor.

GRASS and Blender each need their own shell. From this directory, open one with:

```
sudo docker compose exec <femto|k4a|xbox-one> bash
```

Then run `grass` in one shell and `blender` in another.

### Paths inside the container

| what | path |
|---|---|
| GRASS projects | `/root/grassdata` |
| Activity configuration for `g.gui.tangible` | `/workspace/activities/combined_config.json` |
| Blender coupling directory and export folder for `g.gui.tangible` | `/tmp/tangible-landscape-install/blender-tangible-landscape/Watch` |
| Blender add-on source | `/tmp/tangible-landscape-install/blender-tangible-landscape` |
| Activities source (copied to `/workspace/activities`) | `/tmp/tangible-landscape-install/tangible-landscape-applications/blender5` |

No volumes are mounted for these paths. GRASS projects and anything else written
in the container are lost when the container is recreated, for example after the
image is rebuilt.

The `xbox-one` image also includes `Protonect` for testing the sensor outside GRASS.
