#!/bin/bash

# Build and run script for my_robot project

echo "Building ROS 2 workspace..."

# Source ROS 2 Humble
source /opt/ros/humble/setup.bash

# Build the workspace
cd /home/mustafaemrebiyik/Desktop/odev2/my_robot_ws
colcon build --symlink-install

# Source the workspace
source install/setup.bash

echo "Build completed successfully!"
echo ""
echo "To run the project, use one of the following commands:"
echo ""
echo "1. Run everything (Gazebo + RViz + Ball Chaser):"
echo "   ros2 launch my_robot_bringup bringup.launch.py"
echo ""
echo "2. Run only Gazebo simulation:"
echo "   ros2 launch my_robot_gazebo spawn_robot.launch.py"
echo ""
echo "3. Run only Ball Chaser (requires camera topic):"
echo "   ros2 launch my_robot_chaser ball_chaser.launch.py"
echo ""
echo "4. View robot model in RViz:"
echo "   ros2 launch my_robot_description view_robot.launch.py"
echo ""
echo "Note: Make sure you have installed the required dependencies:"
echo "sudo apt install ros-humble-gazebo-ros-pkgs ros-humble-ros-gz-bridge ros-humble-cv-bridge python3-opencv"
