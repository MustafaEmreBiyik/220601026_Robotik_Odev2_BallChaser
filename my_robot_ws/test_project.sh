#!/bin/bash

# My Robot Project Test Script
# Bu betik projeyi derler, kaynak gösterir ve ana launch dosyasını çalıştırır

echo "=========================================="
echo "My Robot Project - Test Script"
echo "=========================================="

# Renk kodları
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Hata kontrolü fonksiyonu
check_error() {
    if [ $? -ne 0 ]; then
        echo -e "${RED}❌ HATA: $1${NC}"
        exit 1
    else
        echo -e "${GREEN}✅ $1${NC}"
    fi
}

# ROS 2 Humble'ı source et
echo -e "${BLUE}📦 ROS 2 Humble kaynak gösteriliyor...${NC}"
source /opt/ros/humble/setup.bash
check_error "ROS 2 Humble kaynak gösterildi"

# Workspace'e git
echo -e "${BLUE}📁 Workspace dizinine geçiliyor...${NC}"
cd /home/mustafaemrebiyik/Desktop/odev2/my_robot_ws
check_error "Workspace dizinine geçildi"

# Önceki build dosyalarını temizle (isteğe bağlı)
echo -e "${YELLOW}🧹 Önceki build dosyaları temizleniyor...${NC}"
rm -rf build/ install/ log/
echo -e "${GREEN}✅ Temizlik tamamlandı${NC}"

# Projeyi derle
echo -e "${BLUE}🔨 Proje derleniyor (colcon build)...${NC}"
colcon build --symlink-install
check_error "Proje derlendi"

# Workspace'i source et
echo -e "${BLUE}📦 Workspace kaynak gösteriliyor...${NC}"
source install/setup.bash
check_error "Workspace kaynak gösterildi"

# Gerekli paketlerin kurulu olup olmadığını kontrol et
echo -e "${BLUE}🔍 Gerekli paketler kontrol ediliyor...${NC}"

# Gazebo kontrolü
if ! command -v gazebo &> /dev/null; then
    echo -e "${RED}❌ Gazebo bulunamadı! Lütfen kurun: sudo apt install gazebo${NC}"
    exit 1
fi

# RViz kontrolü
if ! command -v rviz2 &> /dev/null; then
    echo -e "${RED}❌ RViz2 bulunamadı! Lütfen kurun: sudo apt install ros-humble-rviz2${NC}"
    exit 1
fi

echo -e "${GREEN}✅ Tüm gerekli paketler mevcut${NC}"

# Test komutlarını göster
echo -e "${YELLOW}📋 Test komutları için yeni terminal açın ve şu komutları kullanın:${NC}"
echo ""
echo -e "${BLUE}TF Ağacı Doğrulama:${NC}"
echo "source install/setup.bash && ros2 run tf2_tools view_frames"
echo ""
echo -e "${BLUE}Manuel İleri Hareket Testi:${NC}"
echo "source install/setup.bash && ros2 topic pub --once /cmd_vel geometry_msgs/msg/Twist '{linear: {x: 0.2, y: 0.0, z: 0.0}, angular: {x: 0.0, y: 0.0, z: 0.0}}'"
echo ""
echo -e "${BLUE}Manuel Dönüş Testi:${NC}"
echo "source install/setup.bash && ros2 topic pub --once /cmd_vel geometry_msgs/msg/Twist '{linear: {x: 0.0, y: 0.0, z: 0.0}, angular: {x: 0.0, y: 0.0, z: 0.5}}'"
echo ""
echo -e "${BLUE}Topic Listesi:${NC}"
echo "source install/setup.bash && ros2 topic list"
echo ""
echo -e "${BLUE}Ball Chaser Düğümünü Kontrol Et:${NC}"
echo "source install/setup.bash && ros2 node list | grep chaser"
echo ""

# Ana launch dosyasını çalıştır
echo -e "${GREEN}🚀 Ana launch dosyası başlatılıyor...${NC}"
echo -e "${YELLOW}⚠️  Gazebo ve RViz açılması biraz zaman alabilir...${NC}"
echo -e "${YELLOW}⚠️  Çıkmak için Ctrl+C kullanın${NC}"
echo ""

# Launch dosyasını çalıştır
ros2 launch my_robot_bringup bringup.launch.py
