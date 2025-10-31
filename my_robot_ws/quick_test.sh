#!/bin/bash

# Hızlı Test Scripti - Temel kontrolleri yapar
# Bu script test_project.sh çalışırken yeni terminallerde kullanılır

echo "=========================================="
echo "My Robot Project - Hızlı Test Scripti"
echo "=========================================="

# Renk kodları
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Workspace'i source et
echo -e "${BLUE}📦 Workspace kaynak gösteriliyor...${NC}"
cd /home/mustafaemrebiyik/Desktop/odev2/my_robot_ws
source install/setup.bash
echo -e "${GREEN}✅ Workspace kaynak gösterildi${NC}"

# TF Ağacı oluştur
echo -e "${BLUE}🔍 TF ağacı oluşturuluyor...${NC}"
ros2 run tf2_tools view_frames
if [ -f "frames.pdf" ]; then
    echo -e "${GREEN}✅ frames.pdf oluşturuldu${NC}"
else
    echo -e "${RED}❌ frames.pdf oluşturulamadı${NC}"
fi

# Topic listesini kontrol et
echo -e "${BLUE}📡 Topic listesi kontrol ediliyor...${NC}"
echo "Mevcut topic'ler:"
ros2 topic list | grep -E "(camera|cmd_vel|odom|robot_description)"

# Düğüm listesini kontrol et
echo -e "${BLUE}🔧 Düğüm listesi kontrol ediliyor...${NC}"
echo "Çalışan düğümler:"
ros2 node list | grep -E "(chaser|publisher|gazebo|rviz)"

# Ball chaser düğümünü kontrol et
echo -e "${BLUE}⚽ Ball chaser düğümü kontrol ediliyor...${NC}"
if ros2 node list | grep -q "chaser"; then
    echo -e "${GREEN}✅ Ball chaser düğümü çalışıyor${NC}"
else
    echo -e "${RED}❌ Ball chaser düğümü çalışmıyor${NC}"
fi

# Kamera görüntüsünü kontrol et
echo -e "${BLUE}📷 Kamera görüntüsü kontrol ediliyor...${NC}"
if ros2 topic info /camera/image_raw &> /dev/null; then
    echo -e "${GREEN}✅ Kamera topic'i mevcut${NC}"
    echo "Kamera bilgileri:"
    ros2 topic info /camera/image_raw
else
    echo -e "${RED}❌ Kamera topic'i bulunamadı${NC}"
fi

# Manuel test komutlarını göster
echo -e "${YELLOW}🎮 Manuel test komutları:${NC}"
echo ""
echo -e "${BLUE}İleri hareket testi:${NC}"
echo "ros2 topic pub --once /cmd_vel geometry_msgs/msg/Twist '{linear: {x: 0.2, y: 0.0, z: 0.0}, angular: {x: 0.0, y: 0.0, z: 0.0}}'"
echo ""
echo -e "${BLUE}Dönüş testi:${NC}"
echo "ros2 topic pub --once /cmd_vel geometry_msgs/msg/Twist '{linear: {x: 0.0, y: 0.0, z: 0.0}, angular: {x: 0.0, y: 0.0, z: 0.5}}'"
echo ""
echo -e "${BLUE}Robot durdurma:${NC}"
echo "ros2 topic pub --once /cmd_vel geometry_msgs/msg/Twist '{linear: {x: 0.0, y: 0.0, z: 0.0}, angular: {x: 0.0, y: 0.0, z: 0.0}}'"
echo ""

echo -e "${GREEN}🎉 Hızlı test tamamlandı!${NC}"
echo -e "${YELLOW}💡 Detaylı test için TEST_CHECKLIST.md dosyasını kullanın${NC}"
