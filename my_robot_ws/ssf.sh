#!/bin/bash

# Proje sunum betiği

echo "============================================="
echo "           ROBOT PROJESİ SUNUMU              "
echo "============================================="
echo ""
echo "Adım 1: ROS 2 Workspace derleniyor..."
echo ""

# ROS 2 Humble ve workspace'i kaynak göster
source /opt/ros/humble/setup.bash
cd "$(dirname "$0")" # Betiğin bulunduğu dizine git
colcon build --symlink-install

echo ""
echo "Derleme tamamlandı."
echo ""
echo "============================================="
echo "Adım 2: Simülasyon başlatılıyor..."
echo "Gazebo, RViz ve Ball Chaser düğümü çalıştırılacak."
echo "============================================="
echo ""

# Ana launch dosyasını çalıştır
source install/setup.bash
ros2 launch my_robot_bringup bringup.launch.py

echo "Simülasyon kapatıldı. Sunum tamamlandı."
