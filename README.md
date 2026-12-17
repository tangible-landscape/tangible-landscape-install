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
(`r.in.kinect`), `g.gui.tangible`, and Blender with the Tangible Landscape and
BlenderGIS add-ons installed and enabled.

The image contains software only. GRASS projects and activities stay on the host,
and the container runs as your user, so the same projects and activities can be
used from the container and from a direct installation.

This section only covers what is specific to the containers. For calibration and
general use of Tangible Landscape, see the
[Tangible Landscape wiki](https://github.com/tangible-landscape/grass-tangible-landscape/wiki).

| service  | Dockerfile          | Kinect              |
|---|---|---|
| femto    | Dockerfile.femto    | Orbbec Femto Bolt   |
| xbox-one | Dockerfile.xbox-one | Kinect for Xbox One |

### Build and run

Requires Docker with the Compose plugin and an X11 display on the host
(XWayland works). Run the script as your regular user:

```
./run_tangible_landscape.sh <femto|xbox-one>
```

The script allows local containers to use the host display (`xhost +local:docker`),
builds the image, starts the container in the background and opens a shell in it.
The first build compiles PCL and GRASS from source. The container runs privileged
with the host's `/dev` mounted to give it access to the sensor.

GRASS and Blender each need their own shell. From this directory, open another
one with:

```
sudo docker compose exec <femto|xbox-one> bash
```

Then run `grass` in one shell and `blender` in another.

The container keeps running after the shells are closed. Running the script again
opens a shell in the same container. To stop it:

```
sudo docker compose stop <femto|xbox-one>
```

### Settings in `.env`

Docker Compose reads its settings from the `.env` file in this directory. Variables
set in the shell do not reach it, because the script runs it with `sudo`. On the
first run the script adds the following to `.env`, unless they are already there:

| variable | default | meaning |
|---|---|---|
| `TL_UID`, `TL_GID` | your user and group ID | user the container runs as |
| `TL_GRASSDATA_DIR` | `~/grassdata` | directory with GRASS projects |

Other variables can be added by hand:

| variable | default | meaning |
|---|---|---|
| `TL_ACTIVITIES_DIR` | `./activities` | directory with activities |
| `TL_DOCKER_RUNTIME` | Docker's default | set to `nvidia` on a host with an NVIDIA graphics card, see below |
| `NCORES` | 4 | number of cores used for compiling |
| `BLENDER_VERSION`, `GRASS_RELEASE`, `PCL_RELEASE`, `ORBBEC_SDK_VERSION` | see `docker-compose.yaml` | versions to build |

The directories must exist. Changing `TL_UID` or `TL_GID` rebuilds the last steps
of the image.

### GRASS projects and activities

The directory with GRASS projects is mounted in the container as
`/home/tangible/grassdata`, where GRASS looks for projects by default. Do not open
the same mapset in the container and directly on the host at the same time.

Activity files (configuration JSON and Python analyses) are mounted in the
container as `/workspace/activities`. By default this is the `activities` directory
next to `docker-compose.yaml`, whose content is ignored by git. Activities to start
from are in
[tangible-landscape-applications](https://github.com/tangible-landscape/tangible-landscape-applications).

### Access to the sensor

Because the container does not run as root, the sensor's device files on the host
must be accessible to your user, as for a direct installation. If the sensor already
works on the host without `sudo`, nothing needs to be done. Otherwise install the
udev rules for the sensor on the host and plug the sensor in again:

- Orbbec Femto Bolt: [99-obsensor-libusb.rules](https://github.com/orbbec/OrbbecSDK_v2/blob/main/scripts/env_setup/99-obsensor-libusb.rules)
- Kinect for Xbox One: [90-kinect2.rules](https://github.com/OpenKinect/libfreenect2/blob/master/platform/linux/udev/90-kinect2.rules)

```
sudo cp <rules file> /etc/udev/rules.d/
sudo udevadm control --reload-rules
```

### Graphics card

Processing of the Femto Bolt depth data and Blender need OpenGL on the graphics
card. On a host with an NVIDIA card and NVIDIA's driver, the container cannot use
the card by default, and scanning fails with
`Depth engine create and initialize failed`. To give the container access to the card:

1. Install [NVIDIA Container Toolkit](https://docs.nvidia.com/datacenter/cloud-native/container-toolkit/latest/install-guide.html)
   on the host.
2. Register its runtime with Docker:

   ```
   sudo nvidia-ctk runtime configure --runtime=docker
   sudo systemctl restart docker
   ```

3. Add `TL_DOCKER_RUNTIME=nvidia` to `.env` and run the script again.

### Paths inside the container

| what | path |
|---|---|
| GRASS projects (host directory) | `/home/tangible/grassdata` |
| Activities (host directory) | `/workspace/activities` |
| GRASS settings, including `g.gui.tangible` settings (volume `grassconfig`) | `/home/tangible/.grass8` |
| Blender coupling directory and export folder for `g.gui.tangible` | `/tmp/tangible-landscape-install/blender-tangible-landscape/Watch` |
| Blender add-on source | `/tmp/tangible-landscape-install/blender-tangible-landscape` |

GRASS settings in the container are separate from the settings on the host. They
are stored in a Docker volume shared by both services, so they survive rebuilding
the image and recreating the container. Anything else written outside the host
directories, such as Blender preferences, is lost when the container is recreated.
To delete the volume together with the container:

```
sudo docker compose down -v
```

The `xbox-one` image also includes `Protonect` for testing the sensor outside GRASS.
