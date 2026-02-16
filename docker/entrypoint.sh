#!/usr/bin/env bash
set -e

: "${ROS_DISTRO:=humble}"

if [ -f "/opt/ros/${ROS_DISTRO}/setup.bash" ]; then
  # shellcheck disable=SC1090
  source "/opt/ros/${ROS_DISTRO}/setup.bash"
fi

export CARLA_PROJECT_ROOT="${CARLA_PROJECT_ROOT:-/workspaces/CARLA_PROJECT_MIGRATE}"
export CARLA_ROOT="${CARLA_ROOT:-${CARLA_PROJECT_ROOT}/CARLA_0.9.16}"
export PYTHONPATH="${PYTHONPATH}:${CARLA_ROOT}/PythonAPI/carla"

if [ -f "${CARLA_PROJECT_ROOT}/ros2_bridge_ws/install/local_setup.bash" ]; then
  # shellcheck disable=SC1090
  source "${CARLA_PROJECT_ROOT}/ros2_bridge_ws/install/local_setup.bash"
fi

if [ -f "${CARLA_PROJECT_ROOT}/carla_ros2_ws/install/local_setup.bash" ]; then
  # shellcheck disable=SC1090
  source "${CARLA_PROJECT_ROOT}/carla_ros2_ws/install/local_setup.bash"
fi

exec "$@"
