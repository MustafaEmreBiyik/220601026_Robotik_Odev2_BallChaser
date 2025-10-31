# My Robot - Ball Chasing Robot

Bu proje, Gazebo Harmonic ortamında çalışan diferansiyel tahrikli bir robot ve beyaz top takip sistemi içerir.

## Proje Yapısı

```
my_robot_ws/
├── src/
│   ├── my_robot_description/     # Robot URDF modeli ve konfigürasyonu
│   ├── my_robot_gazebo/         # Gazebo simülasyonu ve dünya dosyaları
│   ├── my_robot_chaser/         # Ball chasing Python düğümü
│   └── my_robot_bringup/        # Ana launch dosyaları
├── build_and_run.sh             # Build ve çalıştırma scripti
└── README.md
```

## Gereksinimler

- ROS 2 Humble
- Gazebo Harmonic
- Python 3
- OpenCV
- cv_bridge

### Kurulum

```bash
# ROS 2 Humble kurulumu (Ubuntu 22.04)
sudo apt update
sudo apt install ros-humble-desktop

# Gerekli paketler
sudo apt install ros-humble-gazebo-ros-pkgs \
                 ros-humble-ros-gz-bridge \
                 ros-humble-cv-bridge \
                 python3-opencv \
                 python3-cv-bridge

# Workspace'i build et
cd my_robot_ws
./build_and_run.sh
```

## Kullanım

### 1. Tüm Sistemi Çalıştırma

```bash
source /opt/ros/humble/setup.bash
source install/setup.bash
ros2 launch my_robot_bringup bringup.launch.py
```

Bu komut şunları başlatır:
- Gazebo simülasyonu (ball_world.world)
- Robot spawn
- RViz görselleştirme
- Ball chaser düğümü
- Gerekli bridge'ler

### 2. Sadece Gazebo Simülasyonu

```bash
ros2 launch my_robot_gazebo spawn_robot.launch.py
```

### 3. Sadece Ball Chaser

```bash
ros2 launch my_robot_chaser ball_chaser.launch.py
```

### 4. Robot Modelini RViz'de Görüntüleme

```bash
ros2 launch my_robot_description view_robot.launch.py
```

## Robot Özellikleri

- **Şasi**: Mavi renkli dikdörtgen gövde
- **Tekerlekler**: 2 adet siyah tekerlek (diferansiyel tahrik)
- **Caster**: 1 adet gri caster tekerlek
- **Kamera**: Kırmızı renkli kamera sensörü

## Ball Chaser Algoritması

1. **Görüntü Yakalama**: `/camera/image_raw` topic'inden görüntü alır
2. **Renk Algılama**: HSV renk uzayında beyaz renk algılar
3. **Merkez Bulma**: Görüntü momentlerini kullanarak topun merkezini bulur
4. **Kontrol**: 
   - Top yoksa: Robot durur
   - Top sağda: Robot sağa döner
   - Top solda: Robot sola döner
   - Top merkezde: Robot ileri gider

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
2. **Kamera görüntüsü gelmiyor**: `ros_gz_bridge` paketinin çalıştığından emin olun
3. **Robot hareket etmiyor**: `/cmd_vel` topic'inin yayınlandığını kontrol edin
4. **Ball chaser çalışmıyor**: OpenCV ve cv_bridge kurulumunu kontrol edin

## Geliştirme

- Ball chaser algoritmasını `my_robot_chaser/src/ball_chaser_node.py` dosyasında düzenleyebilirsiniz
- Robot modelini `my_robot_description/urdf/my_robot.urdf.xacro` dosyasında değiştirebilirsiniz
- Gazebo dünyasını `my_robot_gazebo/worlds/ball_world.world` dosyasında özelleştirebilirsiniz
