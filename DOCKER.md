# Docker Setup (Migration Friendly)

This guide containerizes the ROS2 workspace and keeps the CARLA simulator binary **out of Git**.
You will download CARLA on each machine (recommended) or provide a local path.

## 1) Prerequisites
- Linux host (Ubuntu 22.04/24.04 recommended).
- Docker + Docker Compose plugin installed.
- NVIDIA GPU + `nvidia-container-toolkit` **if** you want GPU acceleration for RViz/CARLA.
- For GUI apps (RViz), allow X11 access from Docker:

```bash
xhost +si:localuser:root
```

## 2) Expected Folder Layout
The project expects this structure (same as the current README instructions):

```
$HOME/CARLA/CARLA_PROJECT_MIGRATE/
  CARLA_0.9.16/                # downloaded binary (not committed)
  ros2_bridge_ws/               # CARLA ROS2 bridge workspace
  carla_ros2_ws/                # this repository root (ROS packages are in ./src)
```

If you use a different root, export it:

```bash
export CARLA_PROJECT_ROOT=$HOME/CARLA/CARLA_PROJECT_MIGRATE
```

## 3) Download CARLA (Recommended)
Do **not** push CARLA binaries to GitHub. Download on each machine instead.

```bash
cd $CARLA_PROJECT_ROOT/carla_ros2_ws
./scripts/fetch_carla.sh
```

This creates `$CARLA_PROJECT_ROOT/CARLA_0.9.16`.

## 4) Clone CARLA ROS2 Bridge
If you don't already have it:

```bash
mkdir -p $CARLA_PROJECT_ROOT/ros2_bridge_ws/src
cd $CARLA_PROJECT_ROOT/ros2_bridge_ws/src
git clone --recurse-submodules https://github.com/ika-rwth-aachen/carla-ros-bridge.git
```

## 5) Build the Docker Image (GPU default, CPU fallback)
From the repo root:

```bash
cd $CARLA_PROJECT_ROOT/carla_ros2_ws

./scripts/docker_compose.sh build
```

If the machine has no NVIDIA GPU/runtime, this script automatically falls back to `docker/docker_compose_cpu.yaml`.

## 6) Build the Workspaces (Inside Container)
Build the ROS2 bridge workspace first, then this workspace.

```bash
# Terminal 1
cd $CARLA_PROJECT_ROOT/carla_ros2_ws

./scripts/docker_compose.sh run --rm ros bash -lc \
  "apt-get update && cd /workspaces/CARLA_PROJECT_MIGRATE/ros2_bridge_ws && rosdep install --from-paths src --ignore-src -r -y && colcon build --symlink-install"

# Terminal 2
cd $CARLA_PROJECT_ROOT/carla_ros2_ws

./scripts/docker_compose.sh run --rm ros bash -lc \
  "cd /workspaces/CARLA_PROJECT_MIGRATE/carla_ros2_ws && colcon build"
```

## 7) Run CARLA (Host)
For best performance and fewer graphics issues, run CARLA on the host:

```bash
bash $CARLA_PROJECT_ROOT/CARLA_0.9.16/CarlaUE4.sh -prefernvidia
```

## 8) Run ROS2 Nodes (Container)
Open a container shell:

```bash
./scripts/docker_compose.sh run --rm ros
```

Then inside the container, run your nodes as usual. For example:

```bash
# Phase-1 example
ros2 launch carla_ros_bridge carla_ros_bridge_with_example_ego_vehicle.launch.py

# Phase-2 example (all nodes)
ros2 launch task_launch master_launch.py enable_collision_monitor:=true
```

## 9) CARLA PythonAPI Examples
Inside the same container shell (or on host), you can run:

```bash
python3 $CARLA_PROJECT_ROOT/CARLA_0.9.16/PythonAPI/examples/manual_control.py --rolename vehicle
```

`PYTHONPATH` is already set by the container entrypoint.

---

## Best Practice for GitHub
- **Do not** commit `CARLA_0.9.16` (too large, binary).
- Use `scripts/fetch_carla.sh` on each machine.
- Keep CARLA outside the repo (in `CARLA_PROJECT_MIGRATE/` as shown above).
