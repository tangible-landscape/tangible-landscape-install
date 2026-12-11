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
BlenderGIS add-ons installed and enabled. Activities are not part of the image,
they are mounted from a directory on the host.

This section only covers what is specific to the containers. For calibration and
general use of Tangible Landscape, see the
[Tangible Landscape wiki](https://github.com/tangible-landscape/grass-tangible-landscape/wiki).

| service  | Dockerfile          | Kinect              |
|---|---|---|
| femto    | Dockerfile.femto    | Orbbec Femto Bolt   |
| xbox-one | Dockerfile.xbox-one | Kinect for Xbox One |

### Build and run

Requires Docker with the Compose plugin and an X11 display on the host
(XWayland works).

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

To build with different versions or more cores, set any of `BLENDER_VERSION`,
`GRASS_RELEASE`, `PCL_RELEASE`, `ORBBEC_SDK_VERSION` and `NCORES` in a `.env` file
in this directory, for example `NCORES=8`. Variables set in the shell do not reach
Docker Compose, because the script runs it with `sudo`.

### Activities

Activity files (configuration JSON and Python analyses) stay on the host, so they
can be edited there and are not affected by rebuilding the image. By default the
`activities` directory next to `docker-compose.yaml` is mounted in the container
as `/workspace/activities`. Its content is ignored by git. Activities to start
from are in
[tangible-landscape-applications](https://github.com/tangible-landscape/tangible-landscape-applications).

To use a different directory, set `TL_ACTIVITIES_DIR` in the `.env` file, for example
`TL_ACTIVITIES_DIR=/home/user/tangible-landscape-applications/blender5`. The directory
must exist. Files written there from the container are owned by root.

### Paths inside the container

| what | path |
|---|---|
| GRASS projects (volume `grassdata`) | `/root/grassdata` |
| GRASS settings, including `g.gui.tangible` settings (volume `grassconfig`) | `/root/.grass8` |
| Activities (host directory, see above) | `/workspace/activities` |
| Blender coupling directory and export folder for `g.gui.tangible` | `/tmp/tangible-landscape-install/blender-tangible-landscape/Watch` |
| Blender add-on source | `/tmp/tangible-landscape-install/blender-tangible-landscape` |

GRASS projects and settings are stored in Docker volumes shared by both services,
so they survive rebuilding the image and recreating the container. Anything written
elsewhere in the container, except the activities directory, is lost when the
container is recreated. To delete the volumes together with the container:

```
sudo docker compose down -v
```

The `xbox-one` image also includes `Protonect` for testing the sensor outside GRASS.
