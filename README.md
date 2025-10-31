# My Robot - Ball Chasing Robot Projesi

Bu proje, Gazebo Harmonic ortamında çalışan diferansiyel tahrikli bir robot ve beyaz top takip sistemi içerir. Robot, kamera sensörü kullanarak beyaz topları algılar ve onları takip eder.

## Proje Yapısı

```
odev2/
├── my_robot_ws/                    # ROS 2 workspace
│   ├── src/
│   │   ├── my_robot_description/   # Robot URDF modeli
│   │   ├── my_robot_gazebo/       # Gazebo simülasyonu
│   │   ├── my_robot_chaser/       # Ball chasing düğümü
│   │   └── my_robot_bringup/      # Ana launch dosyaları
│   ├── build_and_run.sh           # Build scripti
│   └── README.md                  # Detaylı kullanım kılavuzu
├── README.md                       # Bu dosya
└── RAPOR_TASLAGI.md               # Ödev raporu taslağı
```

## Bağımlılıklar

- **ROS 2 Humble** (Ubuntu 22.04)
- **Gazebo Harmonic**
- **Python 3.8+**
- **OpenCV 4.x**
- **cv_bridge**

### Gerekli Paketler

```bash
sudo apt update
sudo apt install ros-humble-desktop \
                 ros-humble-gazebo-ros-pkgs \
                 ros-humble-ros-gz-bridge \
                 ros-humble-cv-bridge \
                 python3-opencv \
                 python3-cv-bridge \
                 ros-humble-robot-state-publisher \
                 ros-humble-joint-state-publisher \
                 ros-humble-rviz2
```

## Derleme Adımları

1. **Workspace'e git:**
   ```bash
   cd my_robot_ws
   ```

2. **ROS 2'yi source et:**
   ```bash
   source /opt/ros/humble/setup.bash
   ```

3. **Workspace'i derle:**
   ```bash
   colcon build --symlink-install
   ```

4. **Workspace'i source et:**
   ```bash
   source install/setup.bash
   ```

## Çalıştırma

### Tüm Sistemi Başlatma

```bash
ros2 launch my_robot_bringup bringup.launch.py
```

Bu komut şunları başlatır:
- Gazebo simülasyonu (beyaz toplar içeren dünya)
- Robot spawn (diferansiyel tahrikli robot)
- RViz görselleştirme (TF ağacı + kamera görüntüsü)
- Ball chaser düğümü (beyaz top takip algoritması)
- Gerekli bridge'ler (Gazebo-ROS 2 iletişimi)

### Alternatif Çalıştırma Yöntemleri

```bash
# Sadece Gazebo simülasyonu
ros2 launch my_robot_gazebo spawn_robot.launch.py

# Sadece Ball Chaser düğümü
ros2 launch my_robot_chaser ball_chaser.launch.py

# Robot modelini RViz'de görüntüleme
ros2 launch my_robot_description view_robot.launch.py
```

## Robot Özellikleri

- **Şasi**: Mavi renkli dikdörtgen gövde (30cm x 20cm x 10cm)
- **Tekerlekler**: 2 adet siyah tekerlek (10cm çap, diferansiyel tahrik)
- **Caster**: 1 adet gri caster tekerlek (6cm çap)
- **Kamera**: Kırmızı renkli kamera sensörü (800x600 çözünürlük)

## Ball Chaser Algoritması

1. **Görüntü Yakalama**: `/camera/image_raw` topic'inden görüntü alır
2. **Renk Algılama**: HSV renk uzayında beyaz renk algılar
3. **Merkez Bulma**: Görüntü momentlerini kullanarak topun merkezini bulur
4. **Kontrol Mantığı**:
   - Top yoksa: Robot durur (`linear.x = 0, angular.z = 0`)
   - Top sağda: Robot sağa döner (`angular.z = -0.5`)
   - Top solda: Robot sola döner (`angular.z = 0.5`)
   - Top merkezde: Robot ileri gider (`linear.x = 0.2`)

## Topic'ler

- `/cmd_vel` (geometry_msgs/Twist): Robot kontrol komutları
- `/camera/image_raw` (sensor_msgs/Image): Kamera görüntüsü
- `/odom` (nav_msgs/Odometry): Odometri bilgisi
- `/robot_description` (std_msgs/String): Robot URDF modeli

## TF Ağacı

```
world
└── odom
    └── base_link
        ├── left_wheel_link
        ├── right_wheel_link
        ├── caster_link
        └── camera_link
```

## Sorun Giderme

1. **Gazebo açılmıyor**: Gazebo Harmonic'in kurulu olduğundan emin olun
2. **Kamera görüntüsü gelmiyor**: `ros_gz_bridge` paketinin çalıştığını kontrol edin
3. **Robot hareket etmiyor**: `/cmd_vel` topic'inin yayınlandığını kontrol edin
4. **Ball chaser çalışmıyor**: OpenCV ve cv_bridge kurulumunu kontrol edin

## Hızlı Başlangıç

```bash
# 1. Projeyi klonla/indir
cd /home/mustafaemrebiyik/Desktop/odev2

# 2. Build scriptini çalıştır
cd my_robot_ws
./build_and_run.sh

# 3. Sistemi başlat
source install/setup.bash
ros2 launch my_robot_bringup bringup.launch.py
```

## Lisans

Bu proje Apache-2.0 lisansı altında lisanslanmıştır.
